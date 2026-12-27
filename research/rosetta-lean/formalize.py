"""Rewrite free Chinese into controlled Chinese with Claude, then check it.

Claude proposes; it is never trusted. The compiled Lean program decides whether
a proposal is a well-formed sentence and what formula it stands for. Whether
that formula is what the writer meant cannot be proved, so a person decides:
each reading is shown with an independent back-translation, made by a second
request that does not see the original text.

    ROSETTA_MODEL=<model id> python formalize.py "所有人都会死"

Needs `pip install "anthropic>=1.8"`, Claude API credentials, and a prior
`lake build rosetta`.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
from dataclasses import asdict, dataclass, field
from pathlib import Path

BINARY = Path(__file__).parent / ".lake/build/bin/rosetta"
ATTEMPTS = 3  # one proposal and up to two corrections

SYSTEM = """你把日常中文改写成“受控中文”。受控中文是带一元谓词的一阶算术，由程序逐词读取。

词与词之间必须有一个空格，括号和逗号也算词。只能使用下列词语：

项：
- 变量 x0 x1 x2 …；自然数 0 1 2 …
- ( 项 加 项 )    ( 项 乘 项 )

句子：
- ( 项 等于 项 )    ( 项 不大于 项 )    ( 项 满足 P0 )，谓词写作 P0 P1 P2 …
- 真    假
- 并非 句子
- 既有 句子 又有 句子
- 或者 句子 或 句子
- 如果 句子 那么 句子
- 命题 句子 等价于 句子
- 对任意 x0 ， 句子
- 存在某个 x0 ， 句子

加、乘、等于、不大于、满足 必须带括号，其余句式不带括号。逗号是全角“，”。

例子：
<example>
所有人都会死。（P0：是人；P1：会死）
对任意 x0 ， 如果 ( x0 满足 P0 ) 那么 ( x0 满足 P1 )
</example>
<example>
有的鸟不会飞。（P0：是鸟；P1：会飞）
存在某个 x0 ， 既有 ( x0 满足 P0 ) 又有 并非 ( x0 满足 P1 )
</example>
<example>
苏格拉底是人。（x0：苏格拉底；P0：是人）
( x0 满足 P0 )
</example>
<example>
没有最大的自然数。
对任意 x0 ， 存在某个 x1 ， ( ( x0 加 1 ) 不大于 x1 )
</example>

改写规则：
- 整段话改写成一个句子。推理（“因为……所以……”）写成“如果 前提 那么 结论”。
- 忠实于原文说的内容，不管它是真是假。不要补充原文没有的条件，也不要改正原文。
- 专名用不受量词约束的变量表示，在 names 里说明；约束变量不要写进 names。每个用到的谓词都在 names 里说明。
- 同一句里，约束变量不要与专名变量重名。
- 原文有几种合理的、逻辑上不同的读法时，每种读法给一条，最可能的放在前面。没有歧义就只给一条，不要为了凑数而编造。各条读法共用同一份 names。
- 二元关系（如“爱”“大于某人”）、程度、时间、可能性、“大多数”等无法用上面的词语表达。这时 readings 留空，在 problem 里说明缺少什么。不要用近似的说法代替。二元关系的一方是固定的个体时可以合成一个谓词，例如“爱苏格拉底”。
- 能够改写时，problem 为空字符串。"""

BACK_SYSTEM = """你把受控中文读成通顺的日常中文。受控中文是带一元谓词的一阶算术，量词的范围是所有对象。
准确说出句子的内容，不多说也不少说。即使内容不合常理，也照实说出，不要猜测作者的本意。"""


def _object(**properties) -> dict:
    return {"type": "object", "properties": properties, "required": list(properties),
            "additionalProperties": False}


_TEXT = {"type": "string"}
SCHEMA = _object(
    names={"type": "array", "items": _object(symbol=_TEXT, meaning=_TEXT)},
    readings={"type": "array", "items": _object(controlled=_TEXT, explanation=_TEXT)},
    problem=_TEXT,
)
BACK_SCHEMA = _object(sentences={"type": "array", "items": _TEXT})


class FormalizeError(Exception):
    """No usable answer; the message says why."""


@dataclass
class Reading:
    controlled: str  # canonical form, as written by the Lean program
    explanation: str
    back: str = ""
    forms: dict[str, str] = field(default_factory=dict)


@dataclass
class Result:
    text: str
    names: dict[str, str]
    readings: list[Reading]
    problem: str
    attempts: int


def read_controlled(sentence: str, binary: Path = BINARY) -> dict[str, str] | None:
    """Every notation of `sentence`, or None if the Lean program rejects it."""
    if not Path(binary).exists():
        raise FormalizeError(f"{binary} not found: run `lake build rosetta` first")
    done = subprocess.run([str(binary), "zh", "all", sentence], capture_output=True, text=True)
    if done.returncode == 1:
        return None
    if done.returncode != 0:
        raise FormalizeError(f"rosetta failed: {done.stderr.strip()}")
    return dict(line.split("\t", 1) for line in done.stdout.splitlines())


def unexplained(sentence: str, names: dict[str, str]) -> list[str]:
    """Symbols a reader could not interpret: predicates and free variables without a name.

    A variable counts as bound if any quantifier in the sentence binds it.
    """
    words = sentence.split()
    bound = {b for a, b in zip(words, words[1:]) if a in ("对任意", "存在某个")}
    symbols = {w for w in words if re.fullmatch(r"[xP]\d+", w)} - bound
    return sorted(s for s in symbols if not names.get(s, "").strip())


def review(data: dict, binary: Path = BINARY) -> tuple[list[Reading], list[str]]:
    """Checked readings, and what is wrong with the rest."""
    names = {n["symbol"]: n["meaning"] for n in data["names"]}
    readings: list[Reading] = []
    faults: list[str] = []
    if not data["readings"] and not data["problem"].strip():
        faults.append("readings 和 problem 不能同时为空。")
    for item in data["readings"]:
        forms = read_controlled(item["controlled"], binary)
        if forms is None:
            faults.append(f"程序读不懂这一句：{item['controlled']}")
        elif missing := unexplained(forms["zh"], names):
            faults.append(f"names 没有说明 {'、'.join(missing)}：{item['controlled']}")
        elif all(r.controlled != forms["zh"] for r in readings):
            readings.append(Reading(forms["zh"], item["explanation"], forms=forms))
    return readings, faults


def ask(client, model: str, system: str, messages: list, schema: dict) -> tuple[dict, list]:
    """One request with structured output. Returns the data and the raw content."""
    response = client.beta.messages.create(
        model=model,
        max_tokens=16000,
        system=system,
        output_config={"effort": "medium", "format": {"type": "json_schema", "schema": schema}},
        # A declined request is re-run on the fallback model Anthropic recommends.
        betas=["server-side-fallback-2026-07-01"],
        fallbacks="default",
        messages=messages,
    )
    if response.stop_reason != "end_turn":
        raise FormalizeError(f"no usable answer from the model: {response.stop_reason}")
    text = [b.text for b in response.content if b.type == "text"]
    try:
        return json.loads(text[-1]), response.content
    except (IndexError, json.JSONDecodeError) as exc:
        raise FormalizeError(f"unreadable answer from the model: {exc}") from exc


def formalize(text: str, client, model: str, binary: Path = BINARY) -> Result:
    """Propose, check, and send faults back until everything checks."""
    messages = [{"role": "user", "content": f"改写下面这段话：\n\n<text>\n{text}\n</text>"}]
    for attempt in range(1, ATTEMPTS + 1):
        data, content = ask(client, model, SYSTEM, messages, SCHEMA)
        readings, faults = review(data, binary)
        if not faults:
            break
        messages += [
            {"role": "assistant", "content": content},
            {"role": "user", "content": "检查没有通过：\n" + "\n".join(faults)
                + "\n请改正后重新给出完整答案。"},
        ]
    else:
        raise FormalizeError(f"still rejected after {ATTEMPTS} attempts: " + " ".join(faults))
    names = {n["symbol"]: n["meaning"] for n in data["names"]}
    if readings:
        shown = json.dumps({"names": names, "sentences": [r.controlled for r in readings]},
                           ensure_ascii=False)
        back, _ = ask(client, model, BACK_SYSTEM,
                      [{"role": "user", "content": f"逐句读出，顺序不变：\n{shown}"}], BACK_SCHEMA)
        if len(back["sentences"]) != len(readings):
            raise FormalizeError("the back-translation does not match the readings")
        for reading, sentence in zip(readings, back["sentences"]):
            reading.back = sentence
    return Result(text, names, readings, data["problem"].strip(), attempt)


def show(result: Result) -> str:
    lines = [f"原文：{result.text}"]
    if result.names:
        lines.append("符号：" + "；".join(f"{s} = {m}" for s, m in result.names.items()))
    if result.problem:
        lines.append(f"无法表达：{result.problem}")
    for i, r in enumerate(result.readings, 1):
        lines += [f"[{i}] {r.controlled}", f"    回译：{r.back}", f"    说明：{r.explanation}"]
    return "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="把自由中文改写成受控中文")
    parser.add_argument("text")
    parser.add_argument("--json", action="store_true", help="输出 JSON，不询问（结果未经人确认）")
    args = parser.parse_args(argv)
    model = os.environ.get("ROSETTA_MODEL")
    if not model:
        print("请设置 ROSETTA_MODEL 为要使用的 Claude 模型", file=sys.stderr)
        return 2

    import anthropic

    try:
        result = formalize(args.text, anthropic.Anthropic(), model)
    except FormalizeError as exc:
        print(f"失败：{exc}", file=sys.stderr)
        return 1
    except anthropic.APIStatusError as exc:
        print(f"API 错误 {exc.status_code}：{exc.message}", file=sys.stderr)
        return 1
    except anthropic.APIConnectionError as exc:
        print(f"连接错误：{exc}", file=sys.stderr)
        return 1
    except TypeError as exc:  # the SDK raises this when it finds no credentials
        if "authentication method" not in str(exc):
            raise
        print(f"没有找到 API 凭据：{exc}", file=sys.stderr)
        return 1

    if args.json:
        print(json.dumps({**asdict(result), "confirmed": False}, ensure_ascii=False, indent=2))
        return 0 if result.readings else 1
    print(show(result))
    if not result.readings:
        return 1
    try:
        answer = input("哪一条符合原意？输入编号，都不符合就直接回车：").strip()
    except EOFError:
        answer = ""
    if not (answer.isdecimal() and 1 <= int(answer) <= len(result.readings)):
        print("没有确认任何读法。")
        return 1
    for name, form in result.readings[int(answer) - 1].forms.items():
        print(f"{name}\t{form}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

"""路线 2：把训练好的网络里学到的算法还原成代码。

这是 MIPS（Michaud, Liao, Lad, Liu, Mani, Tegmark 等，*Entropy* 2024,
arXiv:2402.05110）那条路线的最小可跑版本：训练一个循环网络解一个序列任务，
把它的隐藏状态离散化成有限状态机，再把状态机直接打印成 Python 代码。

流水线四步，每一步都可能失败，而失败本身是结论：

1. **训练**：隐藏维度很小的 tanh 循环网络，无导数爬山法。
2. **离散化**：对所有前缀收集隐藏状态，用 k 均值聚成 k 个离散状态，k 从 2 开始
   往上试。
3. **判定**：检查转移是否确定——同一个(状态, 输入)是否总是去同一个状态。
   不确定就说明这个 k 不够，或者网络根本没学成状态机。
4. **输出与验证**：把转移表打印成 Python 代码，并在**比训练长得多的序列**上
   验证。长序列泛化是关键检验：网络本身常常在更长的输入上垮掉，而还原出来的
   状态机如果真是那个算法，就应该一直对下去。

脚本最后刻意跑会失败的配置，并对 20 个随机种子做一次扫描：**提取能不能成功，
不只取决于任务有多复杂，还取决于网络落到了哪一个解**。同样达到 100% 训练准确率
的两个网络，一个的隐藏状态干净地落在几个簇上，另一个不落——后者读不出状态机。
这是这条路线最硬的限制，也是扫描要量化的东西。
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Callable

import numpy as np

TRAIN_LENGTH = 8  # 训练序列长度
CHECK_LENGTH = 24  # 验证序列长度，远长于训练
DETERMINISM_FLOOR = 0.99  # 转移确定性的门槛，低于它就拒绝输出代码
RESULTS = Path(__file__).resolve().parent.parent / "results"


def parity_labels(bits: np.ndarray) -> np.ndarray:
    """逐位输出到目前为止 1 的个数的奇偶性。"""
    return np.cumsum(bits, axis=1) % 2


def mod3_labels(bits: np.ndarray) -> np.ndarray:
    """逐位输出到目前为止 1 的个数除以 3 的余数是否为 0。"""
    return (np.cumsum(bits, axis=1) % 3 == 0).astype(int)


TASKS: dict[str, Callable[[np.ndarray], np.ndarray]] = {
    "parity": parity_labels,
    "mod3": mod3_labels,
}


def _unpack(theta: np.ndarray, hidden: int) -> tuple[np.ndarray, ...]:
    i = hidden * hidden
    W = theta[:i].reshape(hidden, hidden)
    U = theta[i : i + hidden]
    i += hidden
    b = theta[i : i + hidden]
    i += hidden
    v = theta[i : i + hidden]
    return W, U, b, v, theta[i + hidden]


def run_rnn(theta: np.ndarray, hidden: int, bits: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """推进循环网络，返回每一步的隐藏状态与输出 logit。"""
    W, U, b, v, c = _unpack(theta, hidden)
    h = np.zeros((len(bits), hidden))
    states, logits = [], []
    for t in range(bits.shape[1]):
        h = np.tanh(h @ W + np.outer(bits[:, t], U) + b)
        states.append(h.copy())
        logits.append(h @ v + c)
    return np.stack(states, axis=1), np.stack(logits, axis=1)


def train_rnn(
    task: str, hidden: int, rng: np.random.Generator, restarts: int = 12, iterations: int = 4000
) -> tuple[np.ndarray, float]:
    """爬山法训练，返回参数与训练准确率。

    用无导数搜索而不是反向传播，是因为参数只有十几个，而且这一步不是研究对象：
    研究对象是“训练出来之后能不能把算法读出来”。
    """
    bits = rng.integers(0, 2, (256, TRAIN_LENGTH))
    target = TASKS[task](bits)
    dim = hidden * hidden + 3 * hidden + 1
    best_theta, best_loss = None, np.inf
    for _ in range(restarts):
        theta = rng.normal(0.0, 1.0, dim)
        loss = _logistic_loss(theta, hidden, bits, target)
        for step in range(iterations):
            scale = 0.5 * (1.0 - step / iterations) + 0.02
            cand = theta + rng.normal(0.0, scale, dim)
            value = _logistic_loss(cand, hidden, bits, target)
            if value < loss:
                theta, loss = cand, value
        if loss < best_loss:
            best_theta, best_loss = theta, loss
    _, logits = run_rnn(best_theta, hidden, bits)
    accuracy = float(np.mean((logits > 0).astype(int) == target))
    return best_theta, accuracy


def _logistic_loss(theta: np.ndarray, hidden: int, bits: np.ndarray, target: np.ndarray) -> float:
    _, logits = run_rnn(theta, hidden, bits)
    z = np.clip(logits, -30.0, 30.0)
    return float(np.mean(np.log1p(np.exp(-z * (2 * target - 1)))))


def _kmeans(points: np.ndarray, k: int, rng: np.random.Generator, iterations: int = 50) -> np.ndarray:
    """最朴素的 k 均值，返回聚类中心。"""
    centres = points[rng.choice(len(points), k, replace=False)]
    for _ in range(iterations):
        d = ((points[:, None, :] - centres[None, :, :]) ** 2).sum(axis=2)
        labels = np.argmin(d, axis=1)
        for j in range(k):
            if np.any(labels == j):
                centres[j] = points[labels == j].mean(axis=0)
    return centres


def extract_fsm(
    theta: np.ndarray, hidden: int, rng: np.random.Generator, max_states: int = 6
) -> dict[str, object]:
    """把隐藏状态离散化成有限状态机。

    Returns:
        ``states``：选中的状态数，提取不出来时为 ``None``。
        ``determinism``：该状态数下转移的确定性比例。
        ``transition``/``emission``：转移表与输出表。
        ``attempts``：每个候选状态数的确定性，便于看它是“差一点”还是“完全不行”。
    """
    bits = rng.integers(0, 2, (400, TRAIN_LENGTH))
    states, logits = run_rnn(theta, hidden, bits)
    flat = states.reshape(-1, hidden)
    attempts: dict[int, float] = {}
    for k in range(2, max_states + 1):
        centres = _kmeans(flat.copy(), k, np.random.default_rng(0))
        labels = _assign(states, centres)
        prev = np.concatenate([_assign(np.zeros((len(bits), 1, hidden)), centres), labels[:, :-1]], axis=1)
        table: dict[tuple[int, int], list[int]] = {}
        emit: dict[int, list[int]] = {}
        for s, b, nxt, out in zip(
            prev.ravel(), bits.ravel(), labels.ravel(), (logits > 0).astype(int).ravel()
        ):
            table.setdefault((int(s), int(b)), []).append(int(nxt))
            emit.setdefault(int(nxt), []).append(int(out))
        determinism = float(
            np.mean([max(np.bincount(v)) / len(v) for v in table.values()])
        ) * float(np.mean([max(np.bincount(v)) / len(v) for v in emit.values()]))
        attempts[k] = determinism
        if determinism >= DETERMINISM_FLOOR:
            return {
                "states": k,
                "determinism": determinism,
                "transition": {f"{s},{b}": int(np.bincount(v).argmax()) for (s, b), v in table.items()},
                "emission": {str(s): int(np.bincount(v).argmax()) for s, v in emit.items()},
                "start": int(_assign(np.zeros((1, 1, hidden)), centres)[0, 0]),
                "attempts": attempts,
            }
    return {"states": None, "determinism": max(attempts.values()), "attempts": attempts}


def _assign(states: np.ndarray, centres: np.ndarray) -> np.ndarray:
    d = ((states[:, :, None, :] - centres[None, None, :, :]) ** 2).sum(axis=3)
    return np.argmin(d, axis=2)


def emit_python(fsm: dict[str, object], name: str) -> str:
    """把转移表打印成一段独立的 Python 代码。"""
    transition = {tuple(int(x) for x in key.split(",")): value for key, value in fsm["transition"].items()}
    lines = [
        f"def {name}(bits):",
        f"    state = {fsm['start']}",
        f"    transition = {transition!r}",
        f"    emission = {{{', '.join(f'{k}: {v}' for k, v in fsm['emission'].items())}}}",
        "    out = []",
        "    for bit in bits:",
        "        state = transition[(state, bit)]",
        "        out.append(emission[state])",
        "    return out",
    ]
    return "\n".join(lines)


def verify(code: str, name: str, task: str, rng: np.random.Generator) -> dict[str, float]:
    """在远长于训练的序列上验证还原出来的程序，并与网络自己比。"""
    namespace: dict[str, object] = {}
    exec(code, namespace)  # noqa: S102 - 执行的是本函数上一步刚生成的代码
    program = namespace[name]
    bits = rng.integers(0, 2, (200, CHECK_LENGTH))
    target = TASKS[task](bits)
    predicted = np.array([program(list(row)) for row in bits])
    return {"program_long_accuracy": float(np.mean(predicted == target))}


SWEEP_SEEDS = 20  # 扫描用的随机种子数
SWEEP_RESTARTS = 6
SWEEP_ITERATIONS = 2500


def sweep(task: str, hidden: int) -> dict[str, object]:
    """同一配置换 20 个种子重训，统计每一步的成活率。

    三个条件概率：网络学不学得会、学会了能不能读出确定的状态机、读出来的程序
    在三倍长的序列上还对不对。
    """
    solved = extracted = generalised = 0
    state_counts: list[int] = []
    for seed in range(SWEEP_SEEDS):
        rng = np.random.default_rng(seed)
        theta, accuracy = train_rnn(
            task, hidden, rng, restarts=SWEEP_RESTARTS, iterations=SWEEP_ITERATIONS
        )
        if accuracy < 1.0:
            continue
        solved += 1
        fsm = extract_fsm(theta, hidden, rng)
        if fsm["states"] is None:
            continue
        extracted += 1
        state_counts.append(int(fsm["states"]))
        checked = verify(
            emit_python(fsm, "fsm"), "fsm", task, np.random.default_rng(7)
        )
        if checked["program_long_accuracy"] == 1.0:
            generalised += 1
    return {
        "task": task,
        "hidden": hidden,
        "seeds": SWEEP_SEEDS,
        "rnn_solved": solved,
        "fsm_extracted": extracted,
        "program_generalised": generalised,
        "state_counts": state_counts,
    }


def main() -> None:
    """跑三个配置加一次种子扫描。"""
    report: list[dict[str, object]] = []
    configs = [
        ("parity", 2, "隐藏维度 2 的网络解奇偶校验——应当正好是一个两状态机"),
        ("parity", 16, "隐藏维度 16：容量远超任务所需，看离散化还撑不撑得住"),
        ("mod3", 2, "三状态的任务只给两维隐藏状态：预期提取失败"),
    ]
    for task, hidden, note in configs:
        rng = np.random.default_rng(12345)
        theta, accuracy = train_rnn(task, hidden, rng)
        fsm = extract_fsm(theta, hidden, rng)
        entry: dict[str, object] = {
            "task": task,
            "hidden": hidden,
            "note": note,
            "rnn_train_accuracy": accuracy,
            "extracted_states": fsm["states"],
            "determinism": fsm["determinism"],
            "attempts": {str(k): v for k, v in fsm["attempts"].items()},
        }
        bits = rng.integers(0, 2, (200, CHECK_LENGTH))
        _, logits = run_rnn(theta, hidden, bits)
        entry["rnn_long_accuracy"] = float(
            np.mean((logits > 0).astype(int) == TASKS[task](bits))
        )
        if fsm["states"] is not None:
            code = emit_python(fsm, f"{task}_fsm")
            entry["code"] = code
            entry.update(verify(code, f"{task}_fsm", task, np.random.default_rng(7)))
        report.append(entry)
        print(
            f"{task} hidden={hidden}: 训练准确率 {accuracy:.3f}, "
            f"长序列网络准确率 {entry['rnn_long_accuracy']:.3f}, "
            f"提取状态数 {fsm['states']}, 确定性 {fsm['determinism']:.3f}, "
            f"还原程序长序列准确率 {entry.get('program_long_accuracy', float('nan')):.3f}"
        )
    scan = sweep("parity", 2)
    print(
        f"种子扫描（parity, hidden=2, {scan['seeds']} 个种子）："
        f"网络学会 {scan['rnn_solved']}，其中读出状态机 {scan['fsm_extracted']}，"
        f"其中长序列仍全对 {scan['program_generalised']}"
    )
    RESULTS.mkdir(parents=True, exist_ok=True)
    (RESULTS / "extract.json").write_text(
        json.dumps({"configs": report, "sweep": scan}, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()

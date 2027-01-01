"""Lean expressions <-> LaTeX, token by token.

The translation is deliberately shallow.  A Lean expression, exactly as Lean
pretty-prints it, is split into tokens and each token is replaced by its LaTeX
spelling; nothing is reordered and nothing is dropped.  That buys two
properties the rest of the tool depends on:

* **It cannot misstate a formula.**  There is no parser that could
  misunderstand precedence; ``to_latex`` always succeeds.
* **It is invertible.**  ``from_latex(to_latex(e))`` is ``e`` up to spacing,
  so a formula read out of a paper can be handed straight back to Lean, and
  compared with what Lean reports (``canonical``).

The price is typography: ``2 * sumTo n`` becomes ``2 \\cdot \\mathrm{sumTo}\\,n``
rather than something a typesetter would choose.
"""

from __future__ import annotations

import re

SYMBOLS = {
    "∀": r"\forall", "∃": r"\exists", "→": r"\to", "↔": r"\leftrightarrow",
    "∧": r"\land", "∨": r"\lor", "¬": r"\neg", "≤": r"\le", "≥": r"\ge", "≠": r"\ne",
    "*": r"\cdot", "%": r"\bmod", "∣": r"\mid", "∈": r"\in", "∉": r"\notin",
    "⊆": r"\subseteq", "⊂": r"\subset", "∪": r"\cup", "∩": r"\cap", "∘": r"\circ",
    "×": r"\times", "⟨": r"\langle", "⟩": r"\rangle", "↦": r"\mapsto", "⊢": r"\vdash",
    "∑": r"\sum", "∏": r"\prod", "{": r"\{", "}": r"\}", "_": r"\_", "=>": r"\Rightarrow",
    ":=": r"\coloneqq", "←": r"\leftarrow", "∅": r"\emptyset", "⊤": r"\top", "⊥": r"\bot",
    "↑": r"\uparrow", "∞": r"\infty", "&": r"\&", "#": r"\#", "≡": r"\equiv", "≈": r"\approx",
    "⁻¹": r"^{-1}", "\\": r"\setminus", "~": r"\sim", "∖": r"\smallsetminus", "≃": r"\simeq",
    "<=": r"\le", ">=": r"\ge", "!=": r"\ne", "->": r"\to", "<->": r"\leftrightarrow",
    "ℕ": r"\mathbb{N}", "ℤ": r"\mathbb{Z}", "ℚ": r"\mathbb{Q}", "ℝ": r"\mathbb{R}",
    "ℂ": r"\mathbb{C}", "√": r"\surd", "∂": r"\partial", "∫": r"\int", "⊕": r"\oplus",
    "⊗": r"\otimes", "⦃": r"\lBrace", "⦄": r"\rBrace", "•": r"\bullet", "∙": r"\bullet", "⬝": r"\cdot", "≪": r"\ll", "≫": r"\gg",
}
NAMES = {"Nat": r"\mathbb{N}", "Int": r"\mathbb{Z}", "Rat": r"\mathbb{Q}",
         "Real": r"\mathbb{R}", "Complex": r"\mathbb{C}",
         # Mathlib prints the blackboard letters themselves; they tokenize as identifiers.
         "ℕ": r"\mathbb{N}", "ℤ": r"\mathbb{Z}", "ℚ": r"\mathbb{Q}", "ℝ": r"\mathbb{R}",
         "ℂ": r"\mathbb{C}"}
_BB = {"ℕ": r"\mathbb{N}", "ℤ": r"\mathbb{Z}", "ℚ": r"\mathbb{Q}", "ℝ": r"\mathbb{R}",
       "ℂ": r"\mathbb{C}"}
GREEK = dict(zip("αβγδεζηθικμνξπρστυφχψωΓΔΘΛΞΠΣΦΨΩ", [
    "alpha", "beta", "gamma", "delta", "varepsilon", "zeta", "eta", "theta", "iota", "kappa",
    "mu", "nu", "xi", "pi", "rho", "sigma", "tau", "upsilon", "varphi", "chi", "psi", "omega",
    "Gamma", "Delta", "Theta", "Lambda", "Xi", "Pi", "Sigma", "Phi", "Psi", "Omega"]))
KEYWORDS = {"fun", "if", "then", "else", "let", "match", "with", "at", "in", "do", "have",
            "show", "from", "by", "λ"}
SUB = dict(zip("₀₁₂₃₄₅₆₇₈₉", "0123456789"))
UNSUB = {v: k for k, v in SUB.items()}

# What a person writes for the same symbol; only used when reading LaTeX.
ALIASES = {r"\leq": "≤", r"\geq": "≥", r"\neq": "≠", r"\wedge": "∧", r"\vee": "∨",
           r"\lnot": "¬", r"\rightarrow": "→", r"\implies": "→", r"\Rightarrow": "=>",
           r"\iff": "↔", r"\Leftrightarrow": "↔", r"\times": "×", r"\colon": ":",
           r"\lambda": "fun", r"\ast": "*", r"\varnothing": "∅", r"\lt": "<", r"\gt": ">",
           r"\land": "∧", r"\lor": "∨", r"\mod": "%", r"\dagger": "✝", r"\longrightarrow": "→",
           r"\Longrightarrow": "→", r"\epsilon": "ε", r"\phi": "φ", r"\lambda ": "fun"}

_IDENT = r"[^\W\d][\w'!?₀-₉✝]*(?:\.[^\W\d][\w'!?₀-₉✝]*|\.\d+)*"
_TOKEN = re.compile(
    r'(?P<ws>\s+)|(?P<str>"(?:[^"\\]|\\.)*")|(?P<num>\d+(?:\.\d+)?)|(?P<id>' + _IDENT + r")"
    r"|(?P<sym><->|:=|=>|->|<=|>=|!=|⁻¹|.)", re.S)
_OPEN, _CLOSE = set("([⟨{"), set(")]⟩}")
_PAIR = {"(": ")", "[": "]", "⟨": "⟩", "{": "}"}


def tokenize(expr: str) -> list[tuple[str, str, bool]]:
    """``(kind, text, preceded_by_space)`` for each token of a Lean expression."""
    out, spaced = [], False
    for m in _TOKEN.finditer(expr):
        kind = m.lastgroup
        if kind == "ws":
            spaced = True
            continue
        out.append((kind, m.group(), spaced))
        spaced = False
    return out


def _ident(name: str) -> str:
    if name in NAMES:
        return NAMES[name]
    if name in KEYWORDS:
        return r"\mathbf{" + name + "}"
    dagger = ""
    if name.endswith("✝"):
        name, dagger = name[:-1], r"^{\dagger}"
    m = re.fullmatch(r"(.+?)([₀-₉]+)", name)
    sub = ""
    if m:
        name, sub = m.group(1), "_{" + "".join(SUB[c] for c in m.group(2)) + "}"
    core = name.rstrip("'")
    primes = name[len(core):]
    if len(core) == 1:
        base = "\\" + GREEK[core] if core in GREEK else core
    else:
        inner = core.replace("_", r"\_")
        for ch, bb in _BB.items():  # e.g. `Gammaℝ`: keep the blackboard letter
            inner = inner.replace(ch, bb)
        base = r"\mathrm{" + inner + "}"
    return base + primes + sub + dagger


def _tok(kind: str, text: str) -> str:
    if kind == "id":
        return _ident(text)
    if kind == "str":
        return r"\text{" + text.replace("\\", r"\textbackslash ").replace("_", r"\_") + "}"
    if kind == "sym":
        return SYMBOLS.get(text, text)
    return text


def to_latex(expr: str) -> str:
    """LaTeX for a Lean expression as Lean prints it.  Never fails."""
    toks = tokenize(expr)
    out: list[str] = []
    i = 0
    prev_kind = prev_text = None
    while i < len(toks):
        kind, text, spaced = toks[i]
        if kind == "sym" and text == "^" and i + 1 < len(toks):
            # Brace the exponent so TeX raises all of it, not just its first token.
            j = i + 1
            if toks[j][1] in _PAIR:
                depth, close = 0, _PAIR[toks[j][1]]
                opener = toks[j][1]
                while j < len(toks):
                    depth += toks[j][1] == opener
                    depth -= toks[j][1] == close
                    if depth == 0:
                        break
                    j += 1
            j = min(j, len(toks) - 1)
            inner = _join(toks[i + 1:j + 1])
            out.append("^{" + inner + "}")
            prev_kind, prev_text = "sym", ")"
            i = j + 1
            continue
        piece = _tok(kind, text)
        out.append(_sep(prev_kind, prev_text, kind, text, spaced, out[-1] if out else "", piece))
        out.append(piece)
        prev_kind, prev_text = kind, text
        i += 1
    return "".join(out).strip()


def _join(toks: list[tuple[str, str, bool]]) -> str:
    expr = "".join((" " if sp and k else "") + t for k, (_, t, sp) in enumerate(toks))
    return to_latex(expr)


def _atom_end(kind, text) -> bool:
    return (kind in ("id", "num", "str") and text not in KEYWORDS) or text in _CLOSE


def _atom_start(kind, text) -> bool:
    return (kind in ("id", "num", "str") and text not in KEYWORDS) or text in _OPEN


def _sep(pk, pt, kind, text, spaced, prev_out, piece) -> str:
    if pk is None:
        return ""
    if spaced:
        return r"\," if _atom_end(pk, pt) and _atom_start(kind, text) else " "
    # Adjacent in Lean: keep adjacent, but stop "\cdot" + "n" reading as "\cdotn".
    if re.search(r"\\[A-Za-z]+$", prev_out) and piece[:1].isalpha():
        return "{}"
    return ""


_REVERSE = {v: k for k, v in SYMBOLS.items() if k not in ("<=", ">=", "!=", "->", "<->", "⬝", "∙")}
_REVERSE.update({r"\cdot": "*", r"\le": "≤", r"\ge": "≥", r"\ne": "≠", r"\to": "→",
                 r"\leftrightarrow": "↔", r"\bullet": "•"})
_REVERSE.update(ALIASES)
_REV_NAMES = {r"\mathbb{N}": "Nat", r"\mathbb{Z}": "Int", r"\mathbb{Q}": "Rat",
              r"\mathbb{R}": "Real", r"\mathbb{C}": "Complex"}
_REV_GREEK = {"\\" + v: k for k, v in GREEK.items()}


def _braced(s: str, i: int) -> tuple[str, int]:
    """Contents of the ``{...}`` group opening at ``s[i]`` and the index after it."""
    depth, j = 0, i
    while j < len(s):
        if s[j] == "\\":
            j += 2
            continue
        depth += s[j] == "{"
        depth -= s[j] == "}"
        if depth == 0:
            return s[i + 1:j], j + 1
        j += 1
    return s[i + 1:], len(s)


def from_latex(tex: str) -> str:
    """The Lean expression a LaTeX formula stands for.

    Exact for anything ``to_latex`` produced; best effort for hand-written
    LaTeX (common aliases such as ``\\leq`` and ``\\frac`` are understood).
    Whatever it cannot read is passed through, and Lean then rejects it.
    """
    s = tex.strip()
    out: list[str] = []
    i, space = 0, False

    def emit(text: str, glue: bool = False):
        nonlocal space
        if out and not glue and space and out[-1] not in ("(", "[", "{", "⦃", "⟨") \
                and text not in (")", "]", "}", "⦄", "⟩"):
            out.append(" ")
        out.append(text)
        space = False

    while i < len(s):
        c = s[i]
        if c.isspace():
            space, i = True, i + 1
        elif s.startswith(r"\,", i) or s.startswith(r"\;", i) or s.startswith(r"\ ", i) \
                or s.startswith(r"\!", i) or s.startswith(r"\quad", i):
            space, i = True, i + (5 if s.startswith(r"\quad", i) else 2)
        elif s.startswith("{}", i):
            i += 2
        elif s.startswith(r"\left", i) and not s[i + 5:i + 6].isalpha():
            i += 5
        elif s.startswith(r"\right", i) and not s[i + 6:i + 7].isalpha():
            i += 6
        elif s.startswith("^{", i):
            inner, i = _braced(s, i + 1)
            if inner == r"\dagger":
                emit("✝", glue=True)
            elif inner == "-1":
                emit("⁻¹", glue=True)
            else:
                space = True
                emit("^")
                space = True
                emit(from_latex(inner))
        elif s.startswith("_{", i):
            inner, j = _braced(s, i + 1)
            if inner.isdigit():
                emit("".join(UNSUB[d] for d in inner), glue=True)
                i = j
            else:
                emit("_")
                i += 1
        elif c == "\\":
            m = re.match(r"\\(mathrm|mathbb|mathbf|mathit|text|operatorname|texttt|frac)\s*\{", s[i:])
            if m:
                name = m.group(1)
                inner, j = _braced(s, i + m.end() - 1)
                if name == "frac":
                    den, j = _braced(s, j)
                    emit("(" + from_latex(inner) + ") / (" + from_latex(den) + ")")
                elif name == "mathbb":
                    emit(_REV_NAMES.get(r"\mathbb{" + inner + "}", inner))
                else:
                    for ch, bb in _BB.items():
                        inner = inner.replace(bb, ch)
                    emit(inner.replace(r"\_", "_").replace(r"\textbackslash ", "\\"))
                i = j
                continue
            m = re.match(r"\\[A-Za-z]+", s[i:])
            if m:
                word = m.group()
                emit(_REVERSE.get(word) or _REV_GREEK.get(word) or word)
                i += len(word)
            else:
                two = s[i:i + 2]
                emit(_REVERSE.get(two, two[1:] if len(two) > 1 else two))
                i += 2
        elif c in "{}":
            i += 1  # bare TeX grouping carries no meaning for Lean
        else:
            m = re.match(r"[^\W\d_](?:[^\W_]|['!?₀-₉✝])*(?:\.(?:[^\W\d_](?:[^\W_]|['!?₀-₉✝])*|\d+))*"
                         r"|\d+(?:\.\d+)?|.", s[i:], re.S)
            emit(m.group())
            i += m.end()
    return "".join(out).strip()


def canonical(expr: str) -> str:
    """A spacing-independent spelling used to compare two Lean expressions."""
    out: list[str] = []
    prev_word = False
    for kind, text, _ in tokenize(expr):
        word = kind in ("id", "num", "str")
        if word and text in NAMES:
            text = {"Nat": "ℕ", "Int": "ℤ", "Rat": "ℚ", "Real": "ℝ", "Complex": "ℂ"}.get(text, text)
            word = True
        if text in ("<=", ">=", "!=", "->", "<->"):
            text = {"<=": "≤", ">=": "≥", "!=": "≠", "->": "→", "<->": "↔"}[text]
        if text == "λ":
            text = "fun"
        if out and prev_word and (word or kind == "sym" and text in "ℕℤℚℝℂ"):
            out.append(" ")
        out.append(text)
        prev_word = word or text in "ℕℤℚℝℂ"
    return "".join(out)

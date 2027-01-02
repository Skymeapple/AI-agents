"""Check chemical equations written as text, e.g. ``MnO4^- + 8 H^+ + 5 Fe^2+ -> ...``."""

import re
from collections import Counter

CHARGE = "charge"


def parse_species(text):
    """``Fe^2+`` -> atoms and charge. Groups may nest: ``Ca3(PO4)2``."""
    formula, _, charge = text.partition("^")
    stack = [Counter()]
    for elem, count, open_, close, mult in re.findall(r"([A-Z][a-z]?)(\d*)|(\()|(\))(\d*)", formula):
        if elem:
            stack[-1][elem] += int(count or 1)
        elif open_:
            stack.append(Counter())
        elif close:
            group = stack.pop()
            for e, n in group.items():
                stack[-1][e] += n * int(mult or 1)
    if charge:
        stack[0][CHARGE] = int(charge[-1] + (charge[:-1] or "1"))
    return stack[0]


def parse_equation(text):
    """Species compositions and net coefficients (consumed < 0 < produced)."""
    species, net = [], []
    for side, sign in zip(text.split("->"), (-1, 1)):
        for term in re.split(r"\s\+\s", side.strip()):
            m = re.fullmatch(r"(?:(\d+)\s+)?(\S+)", term.strip())
            species.append(parse_species(m.group(2)))
            net.append(sign * int(m.group(1) or 1))
    return species, net


def imbalance(species, net):
    """Net change of every element and of charge; all zero means balanced."""
    out = Counter()
    for s, k in zip(species, net):
        for e, n in s.items():
            out[e] += k * n
    return out


def conform(xs):
    n, m = xs[:2]
    species = [dict(enumerate(xs[2 + s * m:2 + (s + 1) * m])) for s in range(n)]
    change = imbalance(species, xs[2 + n * m:2 + n * m + n])
    nets = [change[e] for e in range(m)]
    return [int(not any(nets)), *nets]


EQUATIONS = [  # text, balanced?
    ("2 H2 + O2 -> 2 H2O", True),
    ("C3H8 + 5 O2 -> 3 CO2 + 4 H2O", True),
    ("C3H8 + 4 O2 -> 3 CO2 + 4 H2O", False),
    ("MnO4^- + 8 H^+ + 5 Fe^2+ -> Mn^2+ + 4 H2O + 5 Fe^3+", True),
    ("Fe^2+ -> Fe^3+", False),  # atoms balance, charge does not
    ("Ca3(PO4)2 + 3 H2SO4 -> 3 CaSO4 + 2 H3PO4", True),
]


def encode(text):
    species, net = parse_equation(text)
    elements = sorted({e for s in species for e in s})
    return [len(species), len(elements), *(s[e] for s in species for e in elements), *net]


def cases(rng):
    for text, _ in EQUATIONS:
        yield encode(text)
    for _ in range(200):
        n, m = rng.randint(1, 5), rng.randint(1, 4)
        yield [n, m, *(rng.randint(-1, 3) for _ in range(n * m)), *(rng.randint(-2, 2) for _ in range(n))]

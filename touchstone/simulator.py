"""Verifying a simulator, when there is no reference program to compare with.

A damped oscillator x'' = -k x - c x' has a closed form, so here too the truth
is known. The checks are the ones available when it is not: conservation,
convergence order and step halving. The snapshot check is ordinary regression
testing against an old run.
"""

from __future__ import annotations

import math

K, C, T_END, DT = 4.0, 0.3, 5.0, 0.01


def simulate(k=K, c=C, dt=DT, t_end=T_END, fault: str | None = None):
    """Return (x, v) at ``t_end`` from x=1, v=0, by RK4 unless a fault says otherwise."""
    if fault == "stiffness_2pct":
        k *= 1.02
    if fault == "damping_sign":
        c = -c
    if fault == "no_damping":
        c = 0.0
    if fault == "step_coupled_damping":
        c += dt * 2
    x, v = 1.0, 0.0
    steps = round(t_end / dt) + (1 if fault == "extra_step" else 0)

    def acc(x, v):
        return -k * x - c * (abs(v) * v if fault == "quadratic_damping" else v)

    for _ in range(steps):
        if fault == "euler":
            x, v = x + dt * v, v + dt * acc(x, v)
            continue
        h = dt / 2
        a1 = acc(x, v)
        x2, v2 = x + h * v, v + h * a1
        a2 = acc(x2, v2)
        x3, v3 = x + h * v2, v + h * a2
        a3 = acc(x3, v3)
        x4, v4 = x + dt * v3, v + dt * a3
        a4 = acc(x4, v4)
        w = 2.1 if fault == "rk4_weight" else 2.0
        x += dt / 6 * (v + w * v2 + 2 * v3 + v4)
        v += dt / 6 * (a1 + w * a2 + 2 * a3 + a4)
    return x, v


def exact(k=K, c=C, t=T_END) -> float:
    w = math.sqrt(k - c * c / 4)
    return math.exp(-c * t / 2) * (math.cos(w * t) + c / (2 * w) * math.sin(w * t))


def energy(state, k=K) -> float:
    return 0.5 * state[1] ** 2 + 0.5 * k * state[0] ** 2


FAULTS = ("euler", "stiffness_2pct", "damping_sign", "no_damping", "step_coupled_damping",
          "extra_step", "quadratic_damping", "rk4_weight")


def check_conservation(fault) -> bool:
    """With c=0 energy must not drift."""
    e0 = energy((1.0, 0.0))
    return abs(energy(simulate(c=0.0, fault=fault)) / e0 - 1) < 1e-6


def check_order(fault) -> bool:
    """Successive differences under halving must shrink at fourth order."""
    a, b, c = (simulate(dt=d, fault=fault)[0] for d in (0.1, 0.05, 0.025))
    return abs(b - c) > 0 and abs(math.log2(abs((a - b) / (b - c))) - 4) < 0.3


def check_closed_form(fault) -> bool:
    return abs(simulate(fault=fault)[0] - exact()) < 1e-6


def check_snapshot(fault, snapshot_from: str | None = None) -> bool:
    """Within 1e-6 of a stored run. Inherits whatever the stored run got wrong."""
    return abs(simulate(fault=fault)[0] - simulate(fault=snapshot_from)[0]) < 1e-6


CHECKS = {
    "conservation": check_conservation,
    "order": check_order,
    "closed_form": check_closed_form,
    "snapshot_of_good": check_snapshot,
    "snapshot_of_bad": lambda f: check_snapshot(f, "stiffness_2pct"),
}


def fault_table() -> dict:
    """True where the check accepts the simulator; None is the correct one."""
    return {name: {check: fn(None if name == "correct" else name) for check, fn in CHECKS.items()}
            for name in ("correct", *FAULTS)}


def design_search(dt: float = 0.1) -> dict:
    """Let an optimiser pick the spring that 'gains' most energy, with no input.

    No spring can: the true ratio of final to initial energy is at most 1. An
    explicit Euler step adds energy, so the search finds the integrator's error.
    """
    def gain(k, step, fault):
        return energy(simulate(k=k, dt=step, fault=fault), k) / energy((1.0, 0.0), k)

    grid = [0.5 * i for i in range(1, 81)]
    best = max(grid, key=lambda k: gain(k, dt, "euler"))

    def survivors(fault, step):
        return sum(abs(gain(k, step, fault) / gain(k, step / 2, fault) - 1) < 0.05 for k in grid)

    return {"designs": len(grid), "chosen_k": best, "claimed_gain": gain(best, dt, "euler"),
            "true_gain": gain(best, 0.001, None),
            "step_halving_accepts_euler": survivors("euler", dt),
            "step_halving_accepts_rk4": survivors(None, dt),
            "step_halving_accepts_rk4_fine": survivors(None, dt / 4),
            "max_true_gain": max(gain(k, 0.001, None) for k in grid[::8])}

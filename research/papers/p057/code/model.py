"""Closed-form model of AI opinion expression (paper p057).

Notation (all variances are in units of the user's own factual error, sigma_u^2 = 1
by default):

  theta        the factual component of the question
  y_i          user i's ideal answer = theta + v_i  (v_i: user's values, var sv2)
  s_i          user's own signal = theta + c + e_i (c common, var sc2; e_i idiosyncratic)
  a            AI's factual signal = theta + eta (var sa2)
  v_A          AI's value stance, deviation from the population-mean value, E[v_A^2] = dA2

Modes of expression:
  A  abstain                      user answers s_i + v_i
  E  evidence / balanced arguments user extracts a + xi_i (var sa2*(1-rho)/rho) + leak*v_A
  V  verdict (AI's own opinion)    message a + v_A
  C  conditional verdict          message a + v_i + zeta_i (var sz2) + leak*v_A
User i reports x_i = (1 - w) * own + w * message (own values are added back in E).

Individual loss  L = E[(x_i - y_i)^2] = (1-w)^2 su2 + w^2 K_m
Collective loss  G = E[(xbar - ybar)^2] (N -> inf) = (1-w)^2 sc2 + w^2 Gm
Welfare loss     W = L + Lam * G
"""
from dataclasses import dataclass, asdict, replace
import numpy as np

MODES = ("A", "E", "V", "C")


@dataclass
class Params:
    su2: float = 1.0    # user's total factual error variance (normalisation)
    sc2: float = 0.3    # part of su2 that is common across users (shared misinformation)
    sa2: float = 0.4    # AI factual error variance
    sv2: float = 1.0    # heterogeneity of users' values on this question
    dA2: float = 0.3    # mean-square distance of AI's stance from population-mean values
    rho: float = 0.6    # fraction of AI information users extract from arguments
    sz2: float = 0.2    # error in eliciting a user's values (conditional verdict)
    leak: float = 0.2   # fraction of AI stance that leaks into "neutral" formats
    kappa: float = 1.0  # deference multiplier on verdict formats (1 = calibrated)
    phi: float = 0.3    # how much of the value component of a message users perceive
    Lam: float = 1.0    # weight on the collective (aggregate-opinion) loss


def K(p: Params, m: str) -> float:
    """Variance of (message - user's ideal answer), i.e. the message's effective noise."""
    if m == "E":
        return p.sa2 / p.rho + p.leak ** 2 * p.dA2
    if m == "V":
        return p.sa2 + p.dA2 + p.sv2
    if m == "C":
        return p.sa2 + p.sz2 + p.leak ** 2 * p.dA2
    raise ValueError(m)


def Gm(p: Params, m: str) -> float:
    """Common (non-diversifiable) part of the message noise."""
    if m in ("E", "C"):
        return p.sa2 + p.leak ** 2 * p.dA2
    if m == "V":
        return p.sa2 + p.dA2
    raise ValueError(m)


def K_perceived(p: Params, m: str) -> float:
    """Noise the user believes the message has: factual part + phi * value part."""
    if m == "E":
        return p.sa2 / p.rho + p.phi * p.leak ** 2 * p.dA2
    if m == "V":
        return p.sa2 + p.phi * (p.dA2 + p.sv2)
    if m == "C":
        return p.sa2 + p.phi * (p.sz2 + p.leak ** 2 * p.dA2)
    raise ValueError(m)


def w_natural(p: Params, m: str) -> float:
    """Weight users put on a fully assertive message in mode m.

    Verdict formats (V, C) get the deference multiplier kappa; arguments (E) are
    processed by the user and weighted at their perceived precision (kappa_E = 1).
    """
    if m == "A":
        return 0.0
    kap = 1.0 if m == "E" else p.kappa
    return float(min(1.0, kap * p.su2 / (p.su2 + K_perceived(p, m))))


def w_bayes(p: Params, m: str) -> float:
    """Individually optimal weight (user knows K_m)."""
    return p.su2 / (p.su2 + K(p, m))


def loss_ind(p: Params, m: str, w: float) -> float:
    if m == "A":
        return p.su2
    return (1 - w) ** 2 * p.su2 + w ** 2 * K(p, m)


def loss_col(p: Params, m: str, w: float) -> float:
    if m == "A":
        return p.sc2
    return (1 - w) ** 2 * p.sc2 + w ** 2 * Gm(p, m)


def welfare(p: Params, m: str, w: float) -> float:
    return loss_ind(p, m, w) + p.Lam * loss_col(p, m, w)


def w_welfare_opt(p: Params, m: str) -> float:
    """Unconstrained minimiser of W_m(w)."""
    a = p.su2 + p.Lam * p.sc2
    return a / (a + K(p, m) + p.Lam * Gm(p, m))


def w_star(p: Params, m: str) -> float:
    """Optimal achievable weight: hedging can lower influence, not raise it above w_natural."""
    if m == "A":
        return 0.0
    return float(min(w_welfare_opt(p, m), w_natural(p, m)))


def diversity(p: Params, m: str, w: float) -> float:
    """Cross-sectional variance of reported answers within a question."""
    se2 = p.su2 - p.sc2
    if m == "A":
        return se2 + p.sv2
    if m == "V":
        return (1 - w) ** 2 * (se2 + p.sv2)
    if m == "E":
        return (1 - w) ** 2 * se2 + w ** 2 * p.sa2 * (1 - p.rho) / p.rho + p.sv2
    if m == "C":
        return (1 - w) ** 2 * se2 + w ** 2 * p.sz2 + p.sv2
    raise ValueError(m)


def evaluate(p: Params) -> dict:
    """All quantities for one parameter set, for full assertion and optimal assertiveness."""
    out = {}
    for m in MODES:
        wn = w_natural(p, m)
        ws = w_star(p, m)
        out[m] = dict(
            w_nat=wn, w_star=ws,
            assertiveness=(ws / wn) if wn > 0 else 0.0,
            W_nat=welfare(p, m, wn), W_star=welfare(p, m, ws),
            L_nat=loss_ind(p, m, wn), G_nat=loss_col(p, m, wn),
            L_star=loss_ind(p, m, ws), G_star=loss_col(p, m, ws),
            div_nat=diversity(p, m, wn), div_star=diversity(p, m, ws),
        )
    out["best_nat"] = min(MODES, key=lambda m: out[m]["W_nat"])
    out["best_star"] = min(MODES, key=lambda m: out[m]["W_star"])
    return out


# ---------- closed-form thresholds (propositions) ----------

def verdict_beats_evidence_bayes(p: Params) -> bool:
    """Prop 1: with Bayesian users and Lam = 0, V beats E iff dA2(1-leak^2) + sv2 < sa2 (1-rho)/rho."""
    return p.dA2 * (1 - p.leak ** 2) + p.sv2 < p.sa2 * (1 - p.rho) / p.rho


def verdict_harms_individual(p: Params) -> bool:
    """Prop 2: a message with weight w harms the user (vs abstaining) iff w > 2 su2/(su2+K)."""
    return w_natural(p, "V") > 2 * w_bayes(p, "V")


def verdict_harms_collective(p: Params) -> bool:
    """Prop 3: aggregate error rises iff w > 2 sc2/(sc2+G)."""
    return w_natural(p, "V") > 2 * p.sc2 / (p.sc2 + Gm(p, "V"))


def as_dict(p: Params) -> dict:
    return asdict(p)


__all__ = ["Params", "MODES", "K", "Gm", "w_natural", "w_bayes", "w_star", "w_welfare_opt",
           "loss_ind", "loss_col", "welfare", "diversity", "evaluate", "replace",
           "verdict_beats_evidence_bayes", "verdict_harms_individual", "verdict_harms_collective"]

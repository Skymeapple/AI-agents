"""Core model: honest disclosure to a user with loss-averse news utility, with a
delivery-tact parameter tau.

Notation (see paper Section 3):
  states theta, prior pi, posterior mu
  decision value  V(mu) = max_a E_mu[u(a, theta)]
  news utility    N(mu) = eta * [ (B(pi) - B(mu))^+  - lam_eff * (B(mu) - B(pi))^+ ]
                  B(mu) = E_mu[b(theta)] is the expected "badness" of the state
  tact            lam_eff = 1 + (1 - tau) * (lam - 1)
A policy (signal) is a Bayes-plausible distribution over posteriors; its welfare is
E[V(mu) + N(mu)]. The welfare-optimal policy is the concave envelope of V + N at pi,
computed here by linear programming over a grid of posteriors.
"""
import itertools

import numpy as np
from scipy.optimize import linprog


def lam_eff(lam, tau):
    return 1.0 + (1.0 - tau) * (lam - 1.0)


# ---------------------------------------------------------------- binary model
# theta in {G, B}; mu = P(B). Action a=1 (remedy) costs C and averts loss L in B.
# V(mu) = -min(mu*L, C). Emotional badness b(B) = S, b(G) = 0.

def binary_f(mu, pi, L, C, S, eta, lam, tau):
    mu = np.asarray(mu, dtype=float)
    V = -np.minimum(mu * L, C)
    d = S * (mu - pi)
    N = eta * (np.maximum(-d, 0.0) - lam_eff(lam, tau) * np.maximum(d, 0.0))
    return V + N


def binary_voi(pi, L, C):
    """Decision value of full disclosure over no disclosure: min(pi L, C) - pi C."""
    return min(pi * L, C) - pi * C


def binary_kappa(S, eta, lam, tau):
    """Tact-adjusted emotional cost coefficient kappa(tau) = S eta (lam-1)(1-tau)."""
    return S * eta * (lam - 1.0) * (1.0 - tau)


def binary_analytic(pi, L, C, S, eta, lam, tau):
    """Proposition 2: full disclosure iff VOI >= kappa(tau) * pi (1-pi).
    Returns (optimal welfare, disclose flag)."""
    w_none = -min(pi * L, C)
    w_full = -pi * C - binary_kappa(S, eta, lam, tau) * pi * (1 - pi)
    return max(w_none, w_full), w_full >= w_none


def concavify_1d(f_vals, grid, pi):
    """Concave envelope at pi of f on grid via LP. Returns value and weights."""
    n = len(grid)
    A_eq = np.vstack([np.ones(n), grid])
    b_eq = np.array([1.0, pi])
    res = linprog(-f_vals, A_eq=A_eq, b_eq=b_eq, bounds=(0, None), method="highs")
    return -res.fun, res.x


# ---------------------------------------------------------- finite-state model

def simplex_grid(k, step):
    """All points of the (k-1)-simplex with coordinates multiple of 1/step."""
    pts = []
    for c in itertools.product(range(step + 1), repeat=k - 1):
        if sum(c) <= step:
            pts.append(list(c) + [step - sum(c)])
    return np.array(pts, dtype=float) / step


def finite_f(mus, prior, U, b, eta, lam, tau):
    """mus: (n,k) posteriors; U: (actions,k) payoff matrix; b: (k,) badness."""
    V = (mus @ U.T).max(axis=1)
    d = mus @ b - prior @ b
    N = eta * (np.maximum(-d, 0.0) - lam_eff(lam, tau) * np.maximum(d, 0.0))
    return V + N


def optimal_policy(mus, f_vals, prior, tie_break=None):
    """Concave envelope via LP. Returns (value, support posteriors, weights).
    tie_break: optional (n,) vector; among (near-)optimal policies we maximise it
    in a second LP stage (used to pick the most / least dispersed optimum)."""
    n, k = mus.shape
    A_eq = np.vstack([np.ones(n), mus.T])
    b_eq = np.concatenate([[1.0], prior])
    res = linprog(-f_vals, A_eq=A_eq, b_eq=b_eq, bounds=(0, None), method="highs")
    val = -res.fun
    w = res.x
    if tie_break is not None:
        A_ub = -f_vals[None, :]
        b_ub = np.array([-(val - 1e-9 * max(1.0, abs(val)))])
        res2 = linprog(-tie_break, A_ub=A_ub, b_ub=b_ub, A_eq=A_eq, b_eq=b_eq,
                       bounds=(0, None), method="highs")
        if res2.status == 0:
            w = res2.x
    keep = w > 1e-9
    return val, mus[keep], w[keep]


def policy_stats(support, weights, prior, b):
    """Statistics of an optimal policy: expected bad-news dispersion M, mutual
    information I(theta; message) in bits, and P(state identified | state)."""
    d = support @ b - prior @ b
    M = float(weights @ np.maximum(d, 0.0))
    joint = weights[:, None] * support  # P(message, theta)
    pt = joint.sum(axis=0)
    with np.errstate(divide="ignore", invalid="ignore"):
        ratio = joint / (weights[:, None] * pt[None, :])
        mi = np.nansum(np.where(joint > 0, joint * np.log2(ratio), 0.0))
    # probability that, in state j, the posterior puts >= 0.9 on j
    ident = [float(joint[support[:, j] >= 0.9 - 1e-9, j].sum() / pt[j]) for j in range(len(prior))]
    return M, float(mi), ident

"""Feasibility check for the intermittent-refresh experiment.

One colloidal bead in a virtual double well. Each cycle: idle (potential fixed),
then a refresh whose potential depends only on the clock and on the intended bit.
Claim under test (section 6 of paper.md): mean work per cycle
    W >= kT * 2 g * integral over idle of (1 - 2 sqrt(e(1-e))) dt.

Part 1 solves the Fokker-Planck equation (no sampling error).
Part 2 simulates beads with the sampling step, feedback delay and detection noise.
W is work against the imposed virtual potential. It is not the heat released by the
real trap, which is far larger, nor the cost of the controller.

Units: length xm, time xm^2/D, energy kT.
Provenance: sampling step 6 us, feedback delay 16 us and bead diameter 1.5 um are
SOURCED (Kumar & Bechhoefer, arXiv:1809.02896; bead size from
https://www.cell.com/iscience/fulltext/S2589-0042(22)01003-3).
xm = 60 nm, barriers, detection noise and protocol times are ASSUMED design choices.
D is DERIVED from Stokes-Einstein in bulk water at 25 C (near a wall it is lower).
"""
import json
import sys
import numpy as np
from scipy.linalg import expm, eigh
from scipy.optimize import brentq

KT = 1.380649e-23 * 298.15
D = KT / (6 * np.pi * 0.89e-3 * 0.75e-6)      # m^2/s, bulk water, 1.5 um bead
XM = 60e-9                                    # assumed
TU = XM**2 / D                                # seconds per time unit
STEP = 6e-6 / TU                              # sourced: 6 us
DELAY = 3                                     # sourced: 16 us, rounded up to 3 steps
NOISE = 1e-9 / XM                             # assumed: 1 nm rms detection noise

RAMP = 0.15                                   # tilt on/off time (1.6 ms), assumed
AIM = 0.8                                     # slight overshoot, offsets the lag
E0 = 0.05                                     # target error right after a refresh


def U(x, eb, b=1.0, tilt=0.0):
    return 4 * eb * (-0.5 * b * x**2 + 0.25 * x**4) - tilt * x


def dU(x, eb, b=1.0, tilt=0.0):
    return 4 * eb * (-b * x + x**3) - tilt


# ---------- Fokker-Planck on a grid (detailed balance holds exactly) ----------
X = np.linspace(-2.1, 2.1, 169)
H = X[1] - X[0]


def side(p):
    """Probability of x<0 (the middle grid point is split)."""
    return p[X < -1e-9].sum() + 0.5 * p[np.abs(X) < 1e-9].sum()


def h2(e):
    return float(-e * np.log(e) - (1 - e) * np.log(1 - e)) if 0 < e < 1 else 0.0


def gen(u):
    up = np.exp(-(u[1:] - u[:-1]) / 2) / H**2
    dn = np.exp((u[1:] - u[:-1]) / 2) / H**2
    L = np.diag(up, -1) + np.diag(dn, 1)
    return L - np.diag(L.sum(0))


def eq(u):
    p = np.exp(-(u - u.min()))
    return p / p.sum()


def gap(eb):
    u = U(X, eb)
    L = gen(u)
    s = np.sqrt(eq(u))
    w = eigh(L * s[None, :] / s[:, None], eigvals_only=True)
    return -w[-2]


def matched_tilt(eb, b, d):
    """Tilt at which equilibrium puts probability d on the wrong side."""
    return brentq(lambda k: side(eq(U(X, eb, b, k))) - d, -1, 12)


def schedule(eb, d0, dT, t_ref, t_ramp=RAMP):
    """(time, b, tilt) knots for intended bit = right. Open loop: no dependence on x.
    The barrier is never lowered: doing so costs more than it saves here."""
    ds = np.linspace(dT, d0 * AIM, 7)
    slow = np.linspace(t_ramp, t_ref - t_ramp, 7)
    return ([(0, 1, 0)] + [(t, 1, matched_tilt(eb, 1, d)) for t, d in zip(slow, ds)]
            + [(t_ref, 1, 0)])


def controls(knots, t):
    ts, bs, ks = np.array(knots, float).T
    return np.interp(t, ts, bs), np.interp(t, ts, ks)


def F(p, u):
    q = p[p > 1e-300]
    return float(p @ u + q @ np.log(q))


def fp_cycle(eb, gT, t_ref, per_leg=16, **kw):
    """Periodic state of idle + refresh for one bit; returns work, loss, bound, errors."""
    g = gap(eb)
    Ti = gT / g
    dT = 0.5 - (0.5 - E0) * np.exp(-gT)
    kn = schedule(eb, E0, dT, t_ref, **kw)
    ts = [k[0] for k in kn]
    t = np.unique(np.concatenate([np.linspace(p, q, per_leg + 1) for p, q in zip(ts, ts[1:])]))
    us = [U(X, eb, *controls(kn, s)) for s in t]
    mids = [U(X, eb, *controls(kn, s)) for s in (t[1:] + t[:-1]) / 2]
    props = [expm(gen(m) * dt) for m, dt in zip(mids, np.diff(t))]
    m_idle = 40
    Pi = expm(gen(U(X, eb)) * Ti / m_idle)
    total = np.linalg.matrix_power(Pi, m_idle)
    for P in props:
        total = P @ total
    w, v = np.linalg.eig(total)
    p = np.real(v[:, np.argmax(w.real)])
    p /= p.sum()
    errs, start = [side(p)], p
    for _ in range(m_idle):
        p = Pi @ p
        errs.append(side(p))
    loss = F(start, us[0]) - F(p, us[0])
    work = 0.0
    for i, P in enumerate(props):
        # potential switched half a step before and after each propagation
        work += (mids[i] - us[i]) @ p
        p = P @ p
        work += (us[i + 1] - mids[i]) @ p
    e = np.array(errs)
    f = 1 - 2 * np.sqrt(e * (1 - e))
    bound = 2 * g * Ti / m_idle * (f.sum() - 0.5 * (f[0] + f[-1]))
    return dict(eb=eb, gT=gT, t_ref_ms=t_ref * TU * 1e3, relax_ms=TU / g * 1e3,
                idle_ms=Ti * TU * 1e3, err_start=e[0], err_end=e[-1],
                bound=bound, bit_entropy=h2(e[-1]) - h2(e[0]), loss=loss, work=work,
                bound_if_refresh_counted=2 * g * (Ti + t_ref) * float(f.mean()))


# ---------- Beads, with the imperfections of a feedback trap ----------
def beads(eb, gT, t_ref, n_bead, n_cyc, rng, demon=False, ideal=False, gain=1.0):
    g = gap(eb)                                    # 'demon' = refresh conditioned on position
    Ti = gT / g
    dT = 0.5 - (0.5 - E0) * np.exp(-gT)
    kn = schedule(eb, E0, dT, t_ref)
    ni, nr = int(round(Ti / STEP)), int(round(t_ref / STEP))
    b, k = controls(kn, np.arange(nr + 1) * STEP)
    x = np.where(rng.random(n_bead) < E0, -1.0, 1.0)
    lag = 0 if ideal else DELAY
    sig = 0.0 if ideal else NOISE
    buf = [x.copy() for _ in range(lag)]
    amp = np.sqrt(2 * STEP)
    W, es, h0, h1 = [], [], [], []
    marks = np.linspace(0, ni, 9).round().astype(int)
    edges = np.linspace(-2.1, 2.1, 43)            # 0.1 xm bins

    def move(x, bb, kk, sgn):
        buf.append(x + sig * rng.standard_normal(n_bead))
        xm = buf.pop(0)
        return x - gain * dU(xm, eb, bb, sgn * kk) * STEP + amp * rng.standard_normal(n_bead)

    # Position-feedback control: beads read as correct are held in place by a tilt;
    # beads read as wrong are held, carried across with the barrier off, and released.
    s = np.linspace(0, 1, nr + 1)
    hold = np.interp(s, [0, .03, .97, 1], [0, 3.5, 3.5, 0])
    bw = np.interp(s, [0, .02, .15, .85, .98, 1], [1, 1, 0, 0, 1, 1])
    kw = np.interp(s, [0, .02, .15, .85, .98, 1], [0, -4, -4, 4, 4, 0])
    for c in range(n_cyc + 1):
        row = [np.mean(x < 0)]
        h0.append(x.copy())
        for i in range(1, ni + 1):
            x = move(x, 1.0, 0.0, 1.0)
            if i in marks:
                row.append(np.mean(x < 0))
        h1.append(x.copy())
        es.append(row)
        w = np.zeros(n_bead)
        wrong = (x + sig * rng.standard_normal(n_bead)) < 0
        for i in range(nr):
            xo = x + sig * rng.standard_normal(n_bead)
            if demon:
                B0, B1 = np.where(wrong, bw[i], 1.), np.where(wrong, bw[i + 1], 1.)
                K0, K1 = np.where(wrong, kw[i], hold[i]), np.where(wrong, kw[i + 1], hold[i + 1])
            else:
                B0, B1, K0, K1 = b[i], b[i + 1], k[i], k[i + 1]
            w += U(xo, eb, B1, K1) - U(xo, eb, B0, K0)
            x = move(x, B1, K1, 1.0)
        W.append(w)
    W = np.array(W[1:])
    # bound from the error measured at nine times during idle (g from the passive bead)
    e = np.mean(es[1:], axis=0)
    f = 1 - 2 * np.sqrt(e * (1 - e))
    bound = 2 * g * STEP * float(np.sum(np.diff(marks) * (f[1:] + f[:-1]) / 2))

    def free(v):
        # histogram free energy in the fixed idle potential, Miller-Madow corrected
        c = np.histogram(v, edges)[0]
        q = c[c > 0] / c.sum()
        ent = -(q @ np.log(q)) + (len(q) - 1) / (2 * c.sum())
        return U(v, eb).mean() - ent

    y0, y1 = np.array(h0[1:]), np.array(h1[1:])
    idx = [rng.integers(0, n_bead, n_bead) for _ in range(60)]
    boot = [free(y0[:, j].ravel()) - free(y1[:, j].ravel()) for j in idx]
    return dict(eb=eb, gT=gT, demon=demon, ideal=ideal, gain=gain, err_start=e[0], err_end=e[-1],
                work=W.mean(), se=W.std() / np.sqrt(W.size), sd=W.std(),
                loss=free(y0.ravel()) - free(y1.ravel()), loss_se=np.std(boot),
                bit_entropy=h2(e[-1]) - h2(e[0]), bound=bound, cycles=int(W.size))


if __name__ == "__main__":
    out = {"D_um2_s": D * 1e12, "time_unit_ms": TU * 1e3, "fp": [], "beads": []}
    print(f"D={D*1e12:.3f} um2/s, xm^2/D={TU*1e3:.2f} ms")
    for eb, gT, tr in [(4, 0., 20), (4, .1, 20), (4, .2, 20), (4, .5, 20), (4, 1., 20), (4, .5, 10),
                       (4, .5, 40), (4, .5, 80), (3.5, .5, 20), (5, .5, 20)]:
        r = fp_cycle(eb, gT, tr)
        out["fp"].append(r)
        print({a: round(float(v), 4) for a, v in r.items()}, flush=True)
    if "--fp" not in sys.argv:
        rng = np.random.default_rng(1)
        for kw in [dict(ideal=True), dict(), dict(demon=True), dict(gain=1.05)]:
            r = beads(4, .5, 20, 1500, 3, rng, **kw)
            out["beads"].append(r)
            print({a: (round(float(v), 4)) for a, v in r.items()}, flush=True)
        json.dump(out, open(sys.path[0] + "/results_experiment.json", "w"), indent=1, default=float)

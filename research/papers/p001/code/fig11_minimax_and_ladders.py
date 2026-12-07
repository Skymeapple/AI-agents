"""Fig. 11 (revision 3): left, the test-free (Le Cam) undetectable penalty P_any(C) for the public Chinchilla
design under several noise models, with Theorem 1 at s = s_CR (dashed); right, size of the three-rung
(borrowed-gamma) and four-rung (gamma-free) ladder tests under an exponent mismatch.  Reads Exps. 22, 23."""
import json
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from common import RES

a = json.load(open(f"{RES}/exp22_lecam.json"))["a_chinchilla"]
b = json.load(open(f"{RES}/exp23_ladder_gamma_transfer.json"))
fig, ax = plt.subplots(1, 2, figsize=(11, 4))
for i, (name, v) in enumerate(a.items()):
    Cs = np.array([float(c) for c in v["rows"]]); o = np.argsort(Cs); Cs = Cs[o]
    rows = [v["rows"][k] for k in np.array(list(v["rows"].keys()))[o]]
    ax[0].loglog(Cs, [r["P_any_50"] for r in rows], "-o", color=f"C{i}", ms=3, label=f"{name} (any test)")
    ax[0].loglog(Cs, [r["P_thm1_CR_50"] for r in rows], "--", color=f"C{i}", lw=.8)
for x in [5e26, 9.4e26]:
    ax[0].axvline(x, color="grey", lw=.6, ls=":")
ax[0].set_xlabel("compute C of a run landing exactly on the forecast (FLOP)")
ax[0].set_ylabel("largest penalty no level-5% test detects\nwith power > 50%")
ax[0].set_title("Theorem 2 on the 240 public Chinchilla runs\n(dashed: Theorem 1 with Cramer-Rao s)", fontsize=9)
ax[0].legend(fontsize=7)
for sig, mk in [(1e-4, "o"), (3e-4, "s")]:
    rs = [r for r in b["a_size_gamma_mismatch"] if r["C_top"] == 5e26 and r["sigma"] == sig]
    ax[1].plot([r["Dg"] for r in rs], [r["size3_mc"] for r in rs], "-" + mk, color="C3", label=f"3-rung, borrowed gamma, sigma={sig:g}")
    ax[1].plot([r["Dg"] for r in rs], [r["size4_mc"] for r in rs], "-" + mk, color="C0", label=f"4-rung, gamma-free, sigma={sig:g}")
ax[1].axhline(0.05, color="k", lw=.6, ls=":")
ax[1].set_xlabel("frontier exponent minus sweep exponent (no break)")
ax[1].set_ylabel("rejection rate (nominal 0.05)")
ax[1].set_title("ladder tests at C_top = 5e26: size under exponent mismatch", fontsize=9)
ax[1].legend(fontsize=7)
plt.tight_layout(); plt.savefig(f"{RES}/fig11_minimax_ladders.png", dpi=150)
print("saved")

"""T2 -- What prevents collapse in a JEPA? Ablate EMA / stop-gradient / SIGReg / VICReg on a
tiny I-JEPA (MNIST). See jt/ssl.py for the variants."""
from __future__ import annotations

import sys

from .common import load_json, load_mnist, save_json
from .ssl import evaluate, pretrain, run_or_load

VARIANTS = ("ijepa", "ijepa_noema", "ijepa_nosg", "ijepa_sigreg", "ijepa_vicreg")


def main(seeds=(0, 1, 2)):
    data = load_mnist()
    out = [run_or_load(v, s, data) for s in seeds for v in VARIANTS]
    save_json("t2_collapse", out)


def main_lejepa_ref(seeds=(0, 1, 2)):
    """PROTOCOL amendment 3: variant (F), LeJEPA as the reference builds it, and the random
    encoder re-evaluated under the same library versions."""
    data = load_mnist()
    out = []
    for s in seeds:
        try:
            r = load_json(f"ssl_random_rerun_s{s}")
        except FileNotFoundError:
            enc, info = pretrain("random", s, data[0])
            r = {"method": "random_rerun", "seed": s, "steps": 0, **info, **evaluate(enc, data, s)}
            save_json(f"ssl_random_rerun_s{s}", r)
        print(f"random_rerun seed={s}: " + ", ".join(
            f"{k}={r[k]:.3f}" for k in ("eff_rank", "feat_std", "linear", "linear_1pct", "mlp", "pixel_r2")), flush=True)
        out.append(r)
    out += [run_or_load("lejepa_ref", s, data) for s in seeds]
    save_json("t2_lejepa_ref", out)


if __name__ == "__main__":
    if "--lejepa-ref" in sys.argv:
        main_lejepa_ref(seeds=tuple(int(a) for a in sys.argv[1:] if a.isdigit()) or (0, 1, 2))
        sys.exit()
    main(seeds=tuple(int(a) for a in sys.argv[1:]) or (0, 1, 2))

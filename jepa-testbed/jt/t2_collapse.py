"""T2 -- What prevents collapse in a JEPA? Ablate EMA / stop-gradient / SIGReg / VICReg on a
tiny I-JEPA (MNIST). See jt/ssl.py for the variants."""
from __future__ import annotations

import sys

from .common import load_mnist, save_json
from .ssl import run_or_load

VARIANTS = ("ijepa", "ijepa_noema", "ijepa_nosg", "ijepa_sigreg", "ijepa_vicreg")


def main(seeds=(0, 1, 2)):
    data = load_mnist()
    out = [run_or_load(v, s, data) for s in seeds for v in VARIANTS]
    save_json("t2_collapse", out)


if __name__ == "__main__":
    main(seeds=tuple(int(a) for a in sys.argv[1:]) or (0, 1, 2))

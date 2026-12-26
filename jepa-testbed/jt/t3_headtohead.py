"""T3 -- I-JEPA vs MAE vs augmentation-based joint embedding (VICReg) vs LeJEPA vs a random
encoder, same encoder / batch / steps (MNIST). Shares cached I-JEPA runs with T2."""
from __future__ import annotations

import sys

from .common import load_mnist, save_json
from .ssl import run_or_load

METHODS = ("mae", "vicreg", "lejepa", "random", "ijepa")   # ijepa last: reuses T2 cache


def main(seeds=(0, 1, 2)):
    data = load_mnist()
    out = [run_or_load(m, s, data) for m in METHODS for s in seeds]
    save_json("t3_headtohead", out)


if __name__ == "__main__":
    main(seeds=tuple(int(a) for a in sys.argv[1:]) or (0, 1, 2))

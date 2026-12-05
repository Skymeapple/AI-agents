"""Download the public datasets that prep_tokens.py reads into ../data_cache.

The paper uses these datasets without redistributing them, and ../data_cache is
excluded by the repository's .gitignore, so they are fetched here instead of
being committed. Every file is checked against the SHA-256 of the copy the
published results were computed from; a mismatch stops the script.

  MNIST          train-images-idx3-ubyte.gz, t10k-images-idx3-ubyte.gz
  Fashion-MNIST  fashion-train-images-idx3-ubyte.gz (renamed on download)
  FSDD           fsdd/*.wav, 3000 recordings, pinned to commit 26eb9aa
  Tiny Shakespeare  shakespeare.txt

Run: python3 fetch_data.py      (then python3 prep_tokens.py)
Files already present with the right checksum are skipped.
"""
import hashlib
import os
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor

DC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "data_cache")

FILES = {
    "train-images-idx3-ubyte.gz": (
        "https://ossci-datasets.s3.amazonaws.com/mnist/train-images-idx3-ubyte.gz",
        "440fcabf73cc546fa21475e81ea370265605f56be210a4024d2ca8f203523609",
    ),
    "t10k-images-idx3-ubyte.gz": (
        "https://ossci-datasets.s3.amazonaws.com/mnist/t10k-images-idx3-ubyte.gz",
        "8d422c7b0a1c1c79245a5bcf07fe86e33eeafee792b84584aec276f5a2dbc4e6",
    ),
    "fashion-train-images-idx3-ubyte.gz": (
        "http://fashion-mnist.s3-website.eu-central-1.amazonaws.com/train-images-idx3-ubyte.gz",
        "3aede38d61863908ad78613f6a32ed271626dd12800ba2636569512369268a84",
    ),
    "shakespeare.txt": (
        "https://raw.githubusercontent.com/karpathy/char-rnn/master/data/tinyshakespeare/input.txt",
        "86c4e6aa9db7c042ec79f339dcb96d42b0075e16b8fc2e86bf0ca57e2dc565ed",
    ),
}

FSDD_COMMIT = "26eb9aaf76e81b692f806f9140c2d2777410d7a1"
FSDD_URL = ("https://raw.githubusercontent.com/Jakobovski/free-spoken-digit-dataset/"
            + FSDD_COMMIT + "/recordings/{}")
FSDD_SPEAKERS = ["george", "jackson", "lucas", "nicolas", "theo", "yweweler"]
# SHA-256 of `md5sum` output over the 3000 recordings in sorted name order.
FSDD_DIGEST = "8dd4cec632507842ba5923cf478bf1c132e7fea112a3b9bb34fcfd6a4da80b4d"


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def download(url, path):
    tmp = path + ".part"
    with urllib.request.urlopen(url, timeout=60) as r, open(tmp, "wb") as f:
        while block := r.read(1 << 20):
            f.write(block)
    os.replace(tmp, path)


def fetch_file(name, url, digest):
    path = os.path.join(DC, name)
    if os.path.exists(path) and sha256(path) == digest:
        print(f"ok        {name}")
        return
    print(f"download  {name}")
    download(url, path)
    got = sha256(path)
    if got != digest:
        sys.exit(f"checksum mismatch for {name}: expected {digest}, got {got}")


def fsdd_digest(names, d):
    lines = []
    for n in names:
        with open(os.path.join(d, n), "rb") as f:
            lines.append(f"{hashlib.md5(f.read()).hexdigest()}  {n}\n")
    return hashlib.sha256("".join(lines).encode()).hexdigest()


def fetch_fsdd():
    d = os.path.join(DC, "fsdd")
    os.makedirs(d, exist_ok=True)
    names = sorted(f"{digit}_{spk}_{i}.wav"
                   for digit in range(10) for spk in FSDD_SPEAKERS for i in range(50))
    missing = [n for n in names if not os.path.exists(os.path.join(d, n))]
    if missing:
        print(f"download  fsdd/ ({len(missing)} recordings)")
        with ThreadPoolExecutor(16) as pool:
            list(pool.map(lambda n: download(FSDD_URL.format(n), os.path.join(d, n)), missing))
    got = fsdd_digest(names, d)
    if got != FSDD_DIGEST:
        sys.exit(f"checksum mismatch for fsdd/: expected {FSDD_DIGEST}, got {got}")
    print(f"ok        fsdd/ ({len(names)} recordings)")


def main():
    os.makedirs(DC, exist_ok=True)
    for name, (url, digest) in FILES.items():
        fetch_file(name, url, digest)
    fetch_fsdd()


if __name__ == "__main__":
    main()

#!/usr/bin/env bash
# Install the Lean 4 toolchain leanpaper is pinned to (leanpaper/lean/lean-toolchain).
#
# Uses GitHub release downloads only, so it also works where elan's own
# download host (release.lean-lang.org) is not reachable: elan is fetched from
# its GitHub release, the Lean tarball from Lean's, and the two are linked.
#
#   scripts/install_lean.sh            # version from lean-toolchain
#   scripts/install_lean.sh 4.36.0     # an explicit version
set -euo pipefail

here="$(cd "$(dirname "$0")/.." && pwd)"
pinned="$(sed 's/.*:v//' "$here/leanpaper/lean/lean-toolchain")"
version="${1:-$pinned}"
dest="$HOME/.lean-toolchains"
name="lean-$version"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

if ! command -v elan >/dev/null 2>&1 && [ ! -x "$HOME/.elan/bin/elan" ]; then
  curl -sSfL -o "$work/elan.tar.gz" \
    https://github.com/leanprover/elan/releases/latest/download/elan-x86_64-unknown-linux-gnu.tar.gz
  tar xzf "$work/elan.tar.gz" -C "$work"
  "$work/elan-init" -y --default-toolchain none >/dev/null
fi
export PATH="$HOME/.elan/bin:$PATH"

if [ ! -x "$dest/$name-linux/bin/lean" ]; then
  mkdir -p "$dest"
  curl -sSfL -o "$work/lean.tar.zst" \
    "https://github.com/leanprover/lean4/releases/download/v$version/$name-linux.tar.zst"
  if command -v zstd >/dev/null 2>&1; then
    tar --zstd -xf "$work/lean.tar.zst" -C "$dest"
  else
    python3 -c "import zstandard" 2>/dev/null || python3 -m pip install -q zstandard
    python3 - "$work/lean.tar.zst" "$dest" <<'PY'
import sys, tarfile, zstandard
with open(sys.argv[1], "rb") as f, zstandard.ZstdDecompressor().stream_reader(f) as r:
    with tarfile.open(fileobj=r, mode="r|") as t:
        t.extractall(sys.argv[2], filter="fully_trusted")
PY
  fi
fi

elan toolchain link "$name" "$dest/$name-linux"
elan default "$name" >/dev/null
lean --version
echo "Add \$HOME/.elan/bin to PATH if it is not there already."

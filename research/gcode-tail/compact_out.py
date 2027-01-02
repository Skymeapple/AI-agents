"""Rewrite out/*.json one record per line: small diffs, still readable, lossless.

The analysis scripts dump with indent=1, which on a 1096-record file costs
~21k lines of archive for ~1k records. This reformats them idempotently; the
parsed object is asserted identical before the file is replaced, so it cannot
lose data. Run it after any rerun that rewrites out/.

    python3 -I compact_out.py
"""
import json, os, sys

def render(obj, depth=0):
    pad = " " * depth
    if isinstance(obj, list) and obj and isinstance(obj[0], (dict, list)):
        inner = ",\n".join(pad + " " + json.dumps(r, separators=(",", ":"), sort_keys=True)
                           for r in obj)
        return f"[\n{inner}\n{pad}]"
    if isinstance(obj, dict) and any(isinstance(v, (dict, list)) for v in obj.values()):
        inner = ",\n".join(f'{pad} {json.dumps(k)}: {render(v, depth + 1)}'
                           for k, v in obj.items())
        return f"{{\n{inner}\n{pad}}}"
    return json.dumps(obj, separators=(",", ":"), sort_keys=True)


if __name__ == "__main__":
    before = after = 0
    for fn in sorted(os.listdir("out")):
        if not fn.endswith(".json"):
            continue
        p = os.path.join("out", fn)
        b = sum(1 for _ in open(p))
        obj = json.load(open(p))
        text = render(obj) + "\n"
        if json.loads(text) != obj:
            sys.exit(f"round-trip mismatch for {fn}; nothing written")
        open(p, "w").write(text)
        a = sum(1 for _ in open(p))
        before += b; after += a
        if b != a:
            print(f"  {fn}: {b} -> {a} lines")
    print(f"total archived-JSON lines: {before} -> {after}")

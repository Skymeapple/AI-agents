"""Fetch one freely licensed illustration per work from Wikimedia Commons.

For each work the lead image of its English Wikipedia article is used, but only
when that image is hosted on Wikimedia Commons (which accepts free content
only). Non-free "fair use" images live under /wikipedia/en/ and are skipped;
those decks get a generated cover graphic instead.

Resumable: results are cached in data/image_credits.json and images/.
Usage: python tools/fetch_images.py [W001 W002 ...] [1/3]
With a shard such as 1/3 the worker writes data/image_credits.part1.json; merge
the parts into image_credits.json with tools/merge_credits.py.
"""
import html, io, json, re, sys, time, urllib.parse, urllib.request, urllib.error
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
UA = "Mozilla/5.0 (X11; Linux x86_64) GreatWorksDecks/1.0 (educational slide generator)"
CREDITS = ROOT / "data/image_credits.json"
IMG = ROOT / "images"
MAX_SIDE = 900


def get(url, tries=15):
    for i in range(tries):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=40) as r:
                return r.read()
        except urllib.error.HTTPError as e:
            if e.code in (400, 404):
                return None
            wait = float(e.headers.get("retry-after") or 1) + 0.5 + 0.3 * i
        except Exception as e:
            print("   retry:", repr(e)[:120], url[-60:], flush=True)
            wait = 3
        time.sleep(min(wait, 4))
    return None


def strip(s):
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", s))).strip()


def lookup(wiki):
    page = get("https://en.wikipedia.org/wiki/" + urllib.parse.quote(wiki.replace(" ", "_"), safe="()_,'!:"))
    if page is None:
        return {"status": "no_article"}
    m = re.search(r'<meta property="og:image" content="([^"]+)"', page.decode("utf8", "replace"))
    if not m:
        return {"status": "no_lead_image"}
    url = html.unescape(m.group(1)).split("?")[0]
    path = urllib.parse.urlparse(url).path
    if not path.startswith("/wikipedia/commons/"):
        return {"status": "non_free"}
    parts = path.split("/")
    name = parts[6] if parts[3] == "thumb" else parts[5]
    h = parts[4:6] if parts[3] == "thumb" else parts[3:5]
    return {"status": "ok", "file": urllib.parse.unquote(name), "name": name, "hash": "/".join(h),
            "original": "https://upload.wikimedia.org/wikipedia/commons/%s/%s" % ("/".join(h), name)}


def download(rec):
    """Fetch the image and its credit. Wikimedia serves scripts only its standard
    thumbnail widths, and refuses upscaled ones, so pick by the original's width."""
    name = rec.pop("name"); h = rec.pop("hash"); orig = rec.pop("original")
    info = {"author": "", "license": ""}
    width = 0
    page = get("https://en.wikipedia.org/wiki/File:" + name)
    if page:
        t = page.decode("utf8", "replace")
        m = re.search(r'class="licensetpl_short"[^>]*>(.*?)</span>', t, re.S)
        if m:
            info["license"] = strip(m.group(1))
        m = re.search(r'id="fileinfotpl_aut".*?</td>\s*<td[^>]*>(.*?)</td>', t, re.S)
        if m:
            a = strip(re.sub(r"<style.*?</style>", "", m.group(1), flags=re.S))
            info["author"] = a[:117] + "..." if len(a) > 120 else a
        m = re.search(r'class="fileInfo">\(([\d,]+) × ([\d,]+) pixels', t)
        if m:
            width = int(m.group(1).replace(",", ""))
    rec.update(info)
    ext = name.rsplit(".", 1)[-1].lower()
    vector = ext == "svg"
    suffix = ".png" if vector else ".jpg" if ext in ("tif", "tiff", "pdf", "djvu", "webp", "xcf") else ""
    thumb = lambda w: f"https://upload.wikimedia.org/wikipedia/commons/thumb/{h}/{name}/{w}px-{name}{suffix}"
    if vector or width > 960:
        order = [thumb(960), thumb(500)] + ([] if vector else [orig])
    elif width > 500:
        order = [orig, thumb(500)]
    else:
        order = [orig, thumb(330), thumb(500), thumb(960)]
    for url in order:
        time.sleep(0.4)
        blob = get(url, tries=4)
        if blob:
            rec["url"] = url
            return blob
    return None


def main(args):
    shard = next((a for a in args if "/" in a), None)  # e.g. 1/3: this is worker 1 of 3
    ids = {a for a in args if "/" not in a}
    works = json.load(open(ROOT / "data/works.json", encoding="utf8"))
    out = ROOT / f"data/image_credits.part{shard[0]}.json" if shard else CREDITS
    done = {}
    for f in sorted((ROOT / "data").glob("image_credits*.json")):
        done.update(json.load(open(f, encoding="utf8")))
    db = json.load(open(out, encoding="utf8")) if out.exists() else {}
    IMG.mkdir(exist_ok=True)
    for n, w in enumerate(works):
        wid = w["id"]
        if ids and wid not in ids:
            continue
        if shard and n % int(shard[2]) != int(shard[0]) - 1:
            continue
        if wid in done and done[wid].get("wiki") == w["wiki"] and done[wid]["status"] != "error":
            continue
        rec = lookup(w["wiki"]); rec["wiki"] = w["wiki"]
        time.sleep(0.4)
        if rec["status"] == "ok":
            blob = download(rec)
            time.sleep(0.4)
            try:
                im = Image.open(io.BytesIO(blob)).convert("RGBA")
                bg = Image.new("RGB", im.size, "white"); bg.paste(im, mask=im.split()[3])
                bg.thumbnail((MAX_SIDE, MAX_SIDE), Image.LANCZOS)
                bg.save(IMG / f"{wid}.jpg", quality=80, optimize=True)
                rec["size"] = list(bg.size)
            except Exception as e:
                rec = {"status": "error", "wiki": w["wiki"], "error": str(e)[:100]}
        db[wid] = rec
        print(wid, rec["status"], rec.get("file", ""), "|", rec.get("license", ""), flush=True)
        json.dump(db, open(out, "w", encoding="utf8"), ensure_ascii=False, indent=1, sort_keys=True)


if __name__ == "__main__":
    main(sys.argv[1:])

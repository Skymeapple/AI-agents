"""Build the Great Works decks: one 5-slide .pptx per work, in English and Chinese.

Inputs : data/works.json (bilingual content), data/image_credits.json + images/
Outputs: decks/en/*.pptx, decks/zh/*.pptx, SUMMARIES.en.md, SUMMARIES.zh.md

Usage: python build_decks.py [W001 W002 ...]   (no ids = build everything)
"""
import hashlib, json, math, random, re, sys
from pathlib import Path

from PIL import Image, ImageDraw
from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.oxml.ns import qn
from pptx.util import Emu, Inches, Pt

ROOT = Path(__file__).resolve().parent
W, H = 13.333, 7.5  # inches, 16:9

# category -> (English name, Chinese name, accent, deep background, cover motif)
CATS = {
    "LIT1": ("Literature · Antiquity to 1800", "文学 · 上古至1800年", "B5532A", "2B1A12", "lines"),
    "LIT2": ("Literature · 1800 to Today", "文学 · 1800年至今", "A23B4E", "2A1218", "lines"),
    "PHIL": ("Religion & Philosophy", "宗教与哲学", "8A6A1F", "241C0C", "rings"),
    "SOC": ("Politics, Society & History", "政治、社会与历史", "2F6F6A", "0F2422", "columns"),
    "SCI1": ("Mathematics, Physics & Astronomy", "数学、物理与天文", "2B5FA8", "0E1B30", "orbits"),
    "SCI2": ("Life Sciences, Medicine & Computing", "生命科学、医学与计算", "3B7D3A", "12240F", "cells"),
    "ART": ("Painting, Sculpture & Visual Art", "绘画、雕塑与视觉艺术", "B03A6B", "2A0F1B", "blocks"),
    "ARCH": ("Architecture & Monuments", "建筑与古迹", "9A5B2A", "26170B", "arches"),
    "MUS": ("Music", "音乐", "6A4BA3", "1A1230", "waves"),
    "STAGE": ("Theatre, Dance, Photography & Film", "戏剧、舞蹈、摄影与电影", "3A6E8F", "0F1F2A", "frames"),
}
L = {
    "en": dict(series="Great Works of Humanity", overview="Overview", context="Origins & Context",
               highlights="What It Contains", legacy="Legacy & Influence", creator="Creator", date="Date",
               origin="Origin", form="Form", dyk="Did you know?", timeline="Place in history",
               image="Image", via="via Wikimedia Commons", art="Cover graphic generated for this series",
               serif="Georgia", sans="Calibri", ea="Microsoft YaHei", earlier="earlier"),
    "zh": dict(series="人类最重要的500部作品", overview="作品概览", context="诞生与背景",
               highlights="内容要点", legacy="影响与传承", creator="作者", date="年代",
               origin="地域", form="体裁", dyk="你知道吗？", timeline="历史坐标",
               image="图片", via="来自维基共享资源", art="封面图形为本系列生成",
               serif="Microsoft YaHei", sans="Microsoft YaHei", ea="Microsoft YaHei", earlier="更早"),
}
INK, PAPER, MUTED, CARD = "1F1F1F", "FAF6EF", "6B655C", "FFFFFF"
TICKS = [(-3000, "3000 BCE", "前3000"), (-1000, "1000 BCE", "前1000"), (1, "1 CE", "公元1"),
         (1000, "1000", "1000"), (1500, "1500", "1500"), (1800, "1800", "1800"),
         (1900, "1900", "1900"), (2025, "today", "今")]


def rgb(h):
    return RGBColor.from_string(h)


def mix(h1, h2, t):
    a, b = [int(h1[i:i + 2], 16) for i in (0, 2, 4)], [int(h2[i:i + 2], 16) for i in (0, 2, 4)]
    return "%02X%02X%02X" % tuple(round(x + (y - x) * t) for x, y in zip(a, b))


# ---------- date parsing for the timeline ------------------------------------
def year_of(date):
    """Approximate year (negative = BCE) from a master-list date string, or None."""
    s = date.replace(",", "")
    bce = "BCE" in s  # every range in the list that mentions BCE starts in BCE
    m = re.search(r"(\d+)(st|nd|rd|th)?", s)
    if not m:
        return None
    n = int(m.group(1))
    if m.group(2):  # an ordinal century
        return -(n * 100 - 50) if bce else (n - 1) * 100 + 50
    return -n if bce else n


def axis_pos(y):
    """Map a year to 0..1 on the piecewise timeline."""
    ys = [t[0] for t in TICKS]
    if y <= ys[0]:
        return 0.0
    for i in range(len(ys) - 1):
        if y <= ys[i + 1]:
            return (i + (y - ys[i]) / (ys[i + 1] - ys[i])) / (len(ys) - 1)
    return 1.0


# ---------- generated cover graphics ----------------------------------------
def cover_art(wid, cat, path, size=(900, 1125)):
    _, _, accent, deep, motif = CATS[cat]
    rnd = random.Random(int(hashlib.sha1(wid.encode()).hexdigest(), 16))
    w, h = size
    S = 2
    im = Image.new("RGB", (w * S, h * S))
    d = ImageDraw.Draw(im, "RGBA")
    for y in range(h * S):
        d.line([(0, y), (w * S, y)], fill="#" + mix(deep, mix(deep, accent, 0.55), y / (h * S)))
    def col(a, t=None):
        c = mix(accent, "FFFFFF", rnd.uniform(0.0, 0.7) if t is None else t)
        return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (a,)
    W2, H2 = w * S, h * S
    if motif == "lines":
        y = 140
        while y < H2 - 120:
            x = 120
            while x < W2 - 160:
                ln = rnd.randint(60, 420)
                d.rounded_rectangle([x, y, min(x + ln, W2 - 120), y + 14], 7, fill=col(rnd.randint(50, 150)))
                x += ln + 40
            y += rnd.choice([52, 52, 52, 110])
    elif motif == "rings":
        cx, cy = W2 * rnd.uniform(0.4, 0.6), H2 * rnd.uniform(0.4, 0.55)
        for i in range(rnd.randint(9, 14), 0, -1):
            r = i * 82 + rnd.randint(-10, 10)
            d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=col(rnd.randint(70, 190)), width=rnd.randint(3, 12))
        d.ellipse([cx - 44, cy - 44, cx + 44, cy + 44], fill=col(230, 0.6))
    elif motif == "columns":
        n = rnd.randint(7, 11)
        cw = (W2 - 240) / n
        for i in range(n):
            hh = rnd.uniform(0.25, 0.8) * H2
            x = 120 + i * cw
            d.rectangle([x + 12, H2 - 160 - hh, x + cw - 12, H2 - 160], fill=col(rnd.randint(70, 170)))
            d.rectangle([x, H2 - 190 - hh, x + cw, H2 - 160 - hh], fill=col(200, 0.5))
        d.rectangle([90, H2 - 160, W2 - 90, H2 - 130], fill=col(220, 0.6))
    elif motif == "orbits":
        cx, cy = W2 / 2, H2 * 0.48
        for i in range(rnd.randint(5, 8)):
            a, b = rnd.uniform(200, 800), rnd.uniform(90, 560)
            layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
            ImageDraw.Draw(layer).ellipse([cx - a, cy - b, cx + a, cy + b], outline=col(rnd.randint(90, 200)), width=5)
            layer = layer.rotate(rnd.uniform(0, 180), center=(cx, cy))
            im.paste(layer, (0, 0), layer)
        d = ImageDraw.Draw(im, "RGBA")
        d.ellipse([cx - 60, cy - 60, cx + 60, cy + 60], fill=col(240, 0.7))
        for _ in range(60):
            x, y, r = rnd.uniform(0, W2), rnd.uniform(0, H2), rnd.uniform(2, 7)
            d.ellipse([x - r, y - r, x + r, y + r], fill=col(rnd.randint(90, 220), 0.85))
    elif motif == "cells":
        for _ in range(rnd.randint(36, 54)):
            x, y, r = rnd.uniform(0, W2), rnd.uniform(0, H2), rnd.uniform(40, 190)
            d.ellipse([x - r, y - r, x + r, y + r], outline=col(rnd.randint(80, 200)), width=6, fill=col(rnd.randint(14, 45)))
            d.ellipse([x - r / 4, y - r / 4, x + r / 4, y + r / 4], fill=col(rnd.randint(90, 190)))
    elif motif == "blocks":
        for _ in range(rnd.randint(16, 26)):
            x, y = rnd.uniform(60, W2 - 400), rnd.uniform(60, H2 - 400)
            d.rectangle([x, y, x + rnd.uniform(140, 640), y + rnd.uniform(140, 640)], fill=col(rnd.randint(40, 130)))
    elif motif == "arches":
        n = rnd.randint(3, 5)
        for row in range(3):
            aw = (W2 - 200) / n
            top = 260 + row * (H2 - 420) / 3
            hh = (H2 - 420) / 3 - 70
            for i in range(n):
                x = 100 + i * aw
                d.pieslice([x + 20, top, x + aw - 20, top + aw - 40], 180, 360, fill=col(rnd.randint(60, 170)))
                d.rectangle([x + 20, top + (aw - 40) / 2, x + aw - 20, top + hh], fill=col(rnd.randint(60, 170)))
            n += 1
    elif motif == "waves":
        for i in range(rnd.randint(14, 20)):
            y0 = 160 + i * (H2 - 320) / 18
            amp, fr, ph = rnd.uniform(18, 110), rnd.uniform(1.0, 4.5), rnd.uniform(0, 6.3)
            pts = [(x, y0 + amp * math.sin(fr * x / W2 * 6.283 + ph)) for x in range(0, W2 + 1, 12)]
            d.line(pts, fill=col(rnd.randint(80, 210)), width=rnd.randint(4, 10))
    else:  # frames
        fw = W2 - 520
        for i in range(-1, 5):
            y = 80 + i * 520 + rnd.randint(0, 30)
            d.rectangle([260, y, 260 + fw, y + 440], fill=col(rnd.randint(50, 130)), outline=col(210, 0.6), width=6)
        for y in range(40, H2, 110):
            for x in (130, W2 - 190):
                d.rounded_rectangle([x, y, x + 60, y + 60], 12, fill=col(170, 0.55))
    im.resize(size, Image.LANCZOS).save(path, quality=82)


# ---------- pptx helpers -----------------------------------------------------
def set_font(run, lang, size, color=INK, bold=False, italic=False, serif=False):
    f = run.font
    f.size, f.bold, f.italic = Pt(size), bold, italic
    f.color.rgb = rgb(color)
    name = L[lang]["serif"] if serif else L[lang]["sans"]
    f.name = name
    rpr = run._r.get_or_add_rPr()
    for tag in ("a:ea", "a:cs"):
        el = rpr.find(qn(tag))
        if el is None:
            el = rpr.makeelement(qn(tag), {})
            rpr.append(el)
        el.set("typeface", L[lang]["ea"] if lang == "zh" else name)


def text(slide, lang, x, y, w, h, s, size, color=INK, bold=False, italic=False, serif=False,
         align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP, spacing=1.0):
    tb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = anchor
    for m in ("margin_left", "margin_right", "margin_top", "margin_bottom"):
        setattr(tf, m, 0)
    paras = s if isinstance(s, list) else [s]
    for i, t in enumerate(paras):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.alignment, p.line_spacing = align, spacing
        set_font(p.add_run(), lang, size, color, bold, italic, serif)
        p.runs[0].text = t
    return tb


def rect(slide, x, y, w, h, fill, shape=MSO_SHAPE.RECTANGLE, line=None):
    s = slide.shapes.add_shape(shape, Inches(x), Inches(y), Inches(w), Inches(h))
    s.fill.solid()
    s.fill.fore_color.rgb = rgb(fill)
    if line:
        s.line.color.rgb = rgb(line)
        s.line.width = Pt(0.75)
    else:
        s.line.fill.background()
    s.shadow.inherit = False
    return s


def picture(slide, path, x, y, w, h, mode="fill"):
    """Place an image in the box; 'fill' crops to cover it, 'fit' letterboxes."""
    iw, ih = Image.open(path).size
    box, img = w / h, iw / ih
    if mode == "fit":
        if img > box:
            nw, nh = w, w / img
        else:
            nw, nh = h * img, h
        return slide.shapes.add_picture(str(path), Inches(x + (w - nw) / 2), Inches(y + (h - nh) / 2), Inches(nw), Inches(nh))
    pic = slide.shapes.add_picture(str(path), Inches(x), Inches(y), Inches(w), Inches(h))
    if img > box:
        c = (1 - box / img) / 2
        pic.crop_left = pic.crop_right = c
    else:
        c = 1 - img / box
        pic.crop_top, pic.crop_bottom = c * 0.35, c * 0.65  # keep the upper part (faces, facades)
    return pic


def bg(slide, color):
    f = slide.background.fill
    f.solid()
    f.fore_color.rgb = rgb(color)


def header(slide, lang, work, title, n):
    cat = CATS[work["category"]]
    bg(slide, PAPER)
    rect(slide, 0, 0, 0.28, H, cat[2])
    text(slide, lang, 0.85, 0.5, 9.5, 0.3, (cat[0] if lang == "en" else cat[1]).upper(), 11, cat[2], bold=True)
    text(slide, lang, 0.85, 0.82, 11.5, 0.8, title, 32, INK, bold=True, serif=True)
    rect(slide, 0.85, 1.6, 0.9, 0.05, cat[2])
    d = work[lang]
    foot = f"{d['title']}  ·  {L[lang]['series']}  ·  {work['id'][1:]} / 500"
    text(slide, lang, 0.85, 6.98, 10.5, 0.3, foot, 10, MUTED)
    text(slide, lang, 11.6, 6.98, 1.1, 0.3, f"{n} / 5", 10, MUTED, align=PP_ALIGN.RIGHT)


def size_for(s, lang, steps):
    n = len(s) * (2.0 if lang == "zh" else 1.0)
    for limit, size in steps:
        if n <= limit:
            return size
    return steps[-1][1]


# ---------- slides -----------------------------------------------------------
def slide_title(prs, lang, work, img, credit):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    cat, d = CATS[work["category"]], work[lang]
    bg(s, cat[3])
    pw = 5.6
    picture(s, img, W - pw, 0, pw, H)
    rect(s, W - pw - 0.08, 0, 0.08, H, cat[2])
    text(s, lang, 0.8, 0.7, 6.3, 0.3, L[lang]["series"].upper() + f"   {work['id'][1:]} / 500", 12, mix(cat[2], "FFFFFF", 0.55), bold=True)
    tsize = size_for(d["title"], lang, [(18, 54), (30, 44), (48, 36), (75, 29), (110, 24), (999, 20)])
    text(s, lang, 0.8, 1.35, 6.3, 3.2, d["title"], tsize, "FFFFFF", bold=True, serif=True, anchor=MSO_ANCHOR.MIDDLE, spacing=0.95)
    rect(s, 0.8, 4.75, 1.2, 0.06, cat[2])
    csize = size_for(d["creator"], lang, [(40, 22), (80, 18), (999, 14)])
    text(s, lang, 0.8, 4.95, 6.3, 0.85, d["creator"], csize, "FFFFFF")
    soft = mix(cat[2], "FFFFFF", 0.7)
    text(s, lang, 0.8, 5.85, 6.3, 0.35, d["date"], size_for(d["date"], lang, [(45, 15), (999, 12)]), soft)
    text(s, lang, 0.8, 6.2, 6.3, 0.35, d["origin"], size_for(d["origin"], lang, [(45, 15), (999, 12)]), soft)
    text(s, lang, 0.8, 6.85, 6.3, 0.3, cat[0] if lang == "en" else cat[1], 11, mix(cat[3], "FFFFFF", 0.6))
    return s


def credit_line(lang, credit):
    if not credit:
        return L[lang]["art"]
    bits = [b for b in (credit.get("author"), credit.get("license")) if b]
    return f"{L[lang]['image']}: " + ", ".join(bits + [L[lang]["via"]]) + f" (File:{credit['file']})"


def slide_overview(prs, lang, work, img, credit):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    cat, d = CATS[work["category"]], work[lang]
    header(s, lang, work, L[lang]["overview"], 2)
    text(s, lang, 0.85, 1.95, 6.5, 2.75, d["summary"], 17 if lang == "en" else 18, INK, spacing=1.25 if lang == "en" else 1.4)
    facts = [("creator", d["creator"]), ("date", d["date"]), ("origin", d["origin"]), ("form", d["form"])]
    for i, (k, v) in enumerate(facts):
        x, y = 0.85 + (i % 2) * 3.3, 4.95 + (i // 2) * 0.95
        rect(s, x, y, 3.15, 0.86, CARD, line=mix(cat[2], "FFFFFF", 0.6))
        rect(s, x, y, 0.07, 0.86, cat[2])
        text(s, lang, x + 0.22, y + 0.1, 2.8, 0.22, L[lang][k].upper(), 10, cat[2], bold=True)
        vs = size_for(v, lang, [(26, 14), (44, 12), (70, 10), (999, 8)])
        text(s, lang, x + 0.22, y + (0.35 if vs > 10 else 0.3), 2.85, 0.5, v, vs, INK, bold=True)
    rect(s, 7.85, 1.95, 4.85, 4.3, mix(PAPER, "000000", 0.06))
    picture(s, img, 7.95, 2.05, 4.65, 4.1, mode="fit" if credit else "fill")
    text(s, lang, 7.85, 6.33, 4.85, 0.5, credit_line(lang, credit), 8, MUTED, italic=(lang == "en"))
    return s


def timeline(s, lang, work, x, y, w):
    cat = CATS[work["category"]]
    yr = year_of(work["sort_date"])
    text(s, lang, x, y, w, 0.25, L[lang]["timeline"].upper(), 10, cat[2], bold=True)
    ay = y + 0.78
    rect(s, x, ay, w, 0.04, mix(MUTED, PAPER, 0.4))
    for i, t in enumerate(TICKS):
        tx = x + w * i / (len(TICKS) - 1)
        rect(s, tx - 0.01, ay - 0.06, 0.02, 0.16, MUTED)
        text(s, lang, tx - 0.6, ay + 0.16, 1.2, 0.25, t[1] if lang == "en" else t[2], 9, MUTED, align=PP_ALIGN.CENTER)
    if yr is None:
        return
    px = x + w * axis_pos(yr)
    rect(s, px - 0.11, ay - 0.09, 0.22, 0.22, cat[2], shape=MSO_SHAPE.OVAL)
    label = work[lang]["date"] + (f"  ({L[lang]['earlier']})" if yr < TICKS[0][0] else "")
    lw = 3.2
    lx = min(max(px - lw / 2, x), x + w - lw)
    al = PP_ALIGN.CENTER if lx == px - lw / 2 else (PP_ALIGN.LEFT if lx == x else PP_ALIGN.RIGHT)
    text(s, lang, lx, ay - 0.42, lw, 0.28, label, 12, cat[2], bold=True, align=al)


def slide_context(prs, lang, work):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    cat, d = CATS[work["category"]], work[lang]
    header(s, lang, work, L[lang]["context"], 3)
    for i, b in enumerate(d["context"]):
        y = 1.95 + i * 1.05
        rect(s, 0.85, y + 0.08, 0.5, 0.5, cat[2], shape=MSO_SHAPE.OVAL)
        text(s, lang, 0.85, y + 0.08, 0.5, 0.5, str(i + 1), 16, "FFFFFF", bold=True, align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
        text(s, lang, 1.6, y, 11.0, 0.95, b, 22, INK, anchor=MSO_ANCHOR.MIDDLE, spacing=1.15)
    timeline(s, lang, work, 1.2, 5.35, 10.9)
    return s


def slide_highlights(prs, lang, work):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    cat, d = CATS[work["category"]], work[lang]
    header(s, lang, work, L[lang]["highlights"], 4)
    cw, ch = 5.8, 2.25
    for i, b in enumerate(d["highlights"]):
        x, y = 0.85 + (i % 2) * (cw + 0.3), 1.95 + (i // 2) * (ch + 0.25)
        rect(s, x, y, cw, ch, CARD, line=mix(cat[2], "FFFFFF", 0.6))
        rect(s, x, y, cw, 0.08, cat[2])
        text(s, lang, x + 0.3, y + 0.25, 1.2, 0.7, f"0{i + 1}", 30, mix(cat[2], "FFFFFF", 0.45), bold=True, serif=True)
        text(s, lang, x + 0.3, y + 0.95, cw - 0.6, ch - 1.05, b, 20, INK, spacing=1.12)
    return s


def slide_legacy(prs, lang, work, img):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    cat, d = CATS[work["category"]], work[lang]
    header(s, lang, work, L[lang]["legacy"], 5)
    for i, b in enumerate(d["legacy"]):
        y = 1.9 + i * 1.0
        rect(s, 0.85, y + 0.12, 0.09, 0.66, cat[2])
        text(s, lang, 1.2, y, 7.2, 0.9, b, 19, INK, anchor=MSO_ANCHOR.MIDDLE, spacing=1.1)
    rect(s, 0.85, 5.05, 7.35, 1.6, cat[3])
    text(s, lang, 1.15, 5.2, 6.8, 0.3, L[lang]["dyk"].upper(), 11, mix(cat[2], "FFFFFF", 0.6), bold=True)
    text(s, lang, 1.15, 5.52, 6.8, 1.05, d["did_you_know"], 15 if lang == "en" else 16, "FFFFFF", spacing=1.15,
         anchor=MSO_ANCHOR.MIDDLE)
    picture(s, img, 8.75, 1.95, 3.95, 4.7)
    rect(s, 8.75, 6.57, 3.95, 0.08, cat[2])
    return s


def slug(s, lang):
    s = re.sub(r"[\\/:;*?\"<>|《》·'’,.()!]+", "", s).strip()
    s = re.sub(r"\s+", "_", s)
    return s[:60] if lang == "en" else s[:30]


def build(work, credits):
    wid = work["id"]
    credit = credits.get(wid) if credits.get(wid, {}).get("status") == "ok" and (ROOT / f"images/{wid}.jpg").exists() else None
    if credit:
        img = ROOT / f"images/{wid}.jpg"
    else:
        img = ROOT / f"images/generated/{wid}.jpg"
        img.parent.mkdir(parents=True, exist_ok=True)
        cover_art(wid, work["category"], img)
    out = []
    for lang in ("en", "zh"):
        prs = Presentation()
        prs.slide_width, prs.slide_height = Inches(W), Inches(H)
        prs.core_properties.title = work[lang]["title"]
        prs.core_properties.author = L[lang]["series"]
        prs.core_properties.language = "en-US" if lang == "en" else "zh-CN"
        slide_title(prs, lang, work, img, credit)
        slide_overview(prs, lang, work, img, credit)
        slide_context(prs, lang, work)
        slide_highlights(prs, lang, work)
        slide_legacy(prs, lang, work, img)
        d = ROOT / "decks" / lang
        d.mkdir(parents=True, exist_ok=True)
        for old in d.glob(f"{wid}_*.pptx"):
            old.unlink()
        p = d / f"{wid}_{slug(work[lang]['title'], lang)}.pptx"
        prs.save(p)
        out.append(p)
    return out


def summaries(works):
    for lang in ("en", "zh"):
        head = "# Great Works of Humanity: 500 summaries\n" if lang == "en" else "# 人类最重要的500部作品：摘要\n"
        lines, cat = [head], None
        for w in works:
            if w["category"] != cat:
                cat = w["category"]
                lines.append(f"\n## {CATS[cat][0] if lang == 'en' else CATS[cat][1]}\n")
            d = w[lang]
            lines.append(f"### {w['id'][1:]}. {d['title']}\n\n*{d['creator']} · {d['date']} · {d['origin']} · {d['form']}*\n\n{d['summary']}\n")
        (ROOT / f"SUMMARIES.{lang}.md").write_text("\n".join(lines), encoding="utf8")


def main(ids):
    works = json.load(open(ROOT / "data/works.json", encoding="utf8"))
    cp = ROOT / "data/image_credits.json"
    credits = json.load(open(cp, encoding="utf8")) if cp.exists() else {}
    n = 0
    for w in works:
        if ids and w["id"] not in ids:
            continue
        build(w, credits)
        n += 1
    summaries(works)
    print(f"built {n} works -> {2 * n} decks")


if __name__ == "__main__":
    main(set(sys.argv[1:]))

"""Collect the series this study measures itself.

Three stages: publication counts from OpenAlex, a cross-check on arXiv, and
official adoption and capability statistics.

Publications.

A work counts as AI-related when its title or abstract contains any phrase in
TERMS["ai"]. Dividing by all works in the field gives a penetration rate, which
controls for changes in how much OpenAlex indexes.

Two things make raw 2026 counts misleading. The year is still filling up, so the
script also counts works published January-September, which have had at least a
quarter to be indexed. And OpenAlex changed what it takes in: works whose
primary location is Zenodo went from 24 thousand to 434 thousand between those
windows in 2025 and 2026. So the main series, ``core_jan_sep``, keeps only
sources OpenAlex lists as core (the CWTS list of international journals), which
did not jump. Earlier years have still had longer to be indexed, so 2026 counts
are a floor and the ratio of AI to all works is the figure to trust.

arXiv, which has no indexing lag, is the cross-check (ARCHIVES below). Counts by
author country come from the same OpenAlex queries.

Grade of evidence: observed. Counts measure attention, not progress.

Usage:  python ai2027/collect.py openalex   (under a minute)
        python ai2027/collect.py arxiv      (several minutes, rate-limited)
        python ai2027/collect.py official   (Eurostat, US Census BTOS, Epoch ECI)
"""
from __future__ import annotations

import csv
import datetime
import io
import json
import re
import sys
import time
import zipfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from xml.etree import ElementTree

import requests

API = "https://api.openalex.org/works"
OUT = Path(__file__).resolve().parent / "data" / "disciplines.json"
YEARS = list(range(2018, 2027))
TYPES = "type:article|preprint|review"

# The vocabulary of the field turned over inside the window: between 2025 and 2026
# "machine learning" and "neural network" lost ground in computer science while
# "LLM" nearly doubled. A list fixed on the older words reads that as decline, so
# the main list carries both generations and the older one is kept as a check.
# Left out on purpose: bare "AI" (avian influenza, aromatase inhibitors) and bare
# "agentic" (stemmed to "agent", which matches chemical agents).
TERMS = {
    "narrow": [
        "artificial intelligence", "machine learning", "deep learning", "neural network",
        "large language model", "generative AI", "foundation model", "ChatGPT",
    ],
    "genai": [
        "language model", "LLM", "LLMs", "generative AI", "generative artificial intelligence",
        "foundation model", "ChatGPT", "AI agent", "agentic AI", "vision-language",
    ],
}
TERMS["ai"] = sorted(set(TERMS["narrow"] + TERMS["genai"] + [
    "reinforcement learning", "AI-based", "AI-driven", "AI-powered", "AI-assisted", "AI-generated",
    "AI tools", "AI systems", "AI models", "AI technologies",
]))

COUNTRIES = {"us": "US", "china": "CN", "eu": "AT|BE|BG|HR|CY|CZ|DK|EE|FI|FR|DE|GR|HU|IE|IT|LV|LT|LU|MT|NL|PL|PT|RO|SK|SI|ES|SE"}

ARXIV = "https://export.arxiv.org/api/query"
ARXIV_YEARS = [2023, 2024, 2025, 2026]
ARCHIVES = ["math", "physics", "cond-mat", "astro-ph", "q-bio", "econ", "stat"]


def get(params: dict) -> dict:
    for attempt in range(6):
        try:
            r = requests.get(API, params=params, timeout=90)
            if r.ok:
                return r.json()
            detail = f"{r.status_code} {r.text[:200]}"
            if r.status_code in (400, 403):
                raise ValueError(detail)
        except requests.RequestException as e:
            detail = str(e)
        time.sleep(3 * (attempt + 1))
    raise RuntimeError(f"OpenAlex query failed: {detail}")


def by_field(window: str, terms: list[str] | None) -> dict[str, int]:
    f = [window, TYPES]
    if terms:
        f.append("title_and_abstract.search:" + "|".join(f'"{t}"' for t in terms))
    data = get({"filter": ",".join(f), "group_by": "primary_topic.field.id"})
    return {g["key_display_name"]: g["count"] for g in data["group_by"]}


def total(filters: list[str]) -> int:
    return get({"filter": ",".join(filters + [TYPES]), "per-page": 1})["meta"]["count"]


def countries() -> dict:
    ai = "title_and_abstract.search:" + "|".join(f'"{t}"' for t in TERMS["ai"])
    out = {}
    for name, code in COUNTRIES.items():
        out[name] = {}
        for y in YEARS:
            base = [f"from_publication_date:{y}-01-02,to_publication_date:{y}-09-30",
                    f"authorships.countries:{code}", "primary_location.source.is_core:true"]
            out[name][str(y)] = {"total": total(base), "ai": total(base + [ai])}
    return out


def arxiv_count(query: str) -> int:
    for attempt in range(6):
        time.sleep(3.1)
        try:
            r = requests.get(ARXIV, params={"search_query": query, "max_results": 1}, timeout=60)
            m = re.search(r"<opensearch:totalResults[^>]*>(\d+)<", r.text)
            if r.ok and m:
                return int(m.group(1))
        except requests.RequestException:
            pass
        time.sleep(5 * (attempt + 1))
    raise RuntimeError(f"arXiv query failed: {query}")


def arxiv() -> dict:
    terms = " OR ".join(f'abs:"{t}"' for t in TERMS["ai"])
    out = {}
    for a in ARCHIVES:
        cat = f"(cat:{a} OR cat:{a}.*)" if a == "astro-ph" else f"cat:{a}.*"
        out[a] = {}
        for y in ARXIV_YEARS:
            span = f"{cat} AND submittedDate:[{y}01010000 TO {y}11302359]"
            out[a][str(y)] = {"total": arxiv_count(span), "ai": arxiv_count(f"({terms}) AND {span}")}
        print("arxiv", a, out[a], flush=True)
    return out


def openalex() -> dict:
    windows = {
        "jan_sep": {
            y: f"from_publication_date:{y}-01-02,to_publication_date:{y}-09-30" for y in YEARS
        },
        "core_jan_sep": {
            y: f"from_publication_date:{y}-01-02,to_publication_date:{y}-09-30,"
               "primary_location.source.is_core:true" for y in YEARS
        },
    }
    out: dict = {"_meta": {
        "source": API, "retrieved": time.strftime("%Y-%m-%d"), "grade": "observed",
        "types": TYPES, "terms": TERMS, "years": YEARS,
        "windows": {
            "jan_sep": "2 January to 30 September; drops works dated only to the year, "
                       "which OpenAlex files under 1 January",
            "core_jan_sep": "as jan_sep, core journals only (main series)",
        },
    }}
    for name, spans in windows.items():
        jobs = {(y, k): (span, t) for y, span in spans.items()
                for k, t in {"total": None, **TERMS}.items()}
        with ThreadPoolExecutor(4) as pool:
            got = dict(zip(jobs, pool.map(lambda a: by_field(*a), jobs.values())))
        out[name] = {str(y): {k: got[y, k] for k in ("total", *TERMS)} for y in spans}
    out["countries_core_jan_sep"] = countries()
    return out


# ------------------------------------------------- official adoption statistics

EUROSTAT = ("https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/isoc_eb_ain2"
            "?format=JSON&geo=EU27_2020&unit=PC_ENT&indic_is=E_AI_TANY")
BTOS = "https://www.census.gov/hfp/btos/downloads/"
ECI = "https://epoch.ai/data/eci_scores.csv"
XL = "{http://schemas.openxmlformats.org/spreadsheetml/2006/main}"
NAICS = {
    "11": "Agriculture", "21": "Mining", "22": "Utilities", "23": "Construction",
    "31": "Manufacturing", "42": "Wholesale", "44": "Retail", "48": "Transport and warehousing",
    "51": "Information", "52": "Finance and insurance", "53": "Real estate",
    "54": "Professional services", "55": "Management of companies", "56": "Administrative support",
    "61": "Education", "62": "Health care", "71": "Arts and recreation",
    "72": "Accommodation and food", "81": "Other services",
}


def eurostat() -> dict:
    d = requests.get(EUROSTAT, timeout=60).json()
    nace, time_ = d["dimension"]["nace_r2"]["category"], d["dimension"]["time"]["category"]["index"]
    out: dict = {}
    for code, i in nace["index"].items():
        vals = {y: d["value"][str(i * len(time_) + j)] for y, j in time_.items()
                if str(i * len(time_) + j) in d["value"]}
        if vals:
            out[code] = {"label": nace["label"][code], "share": vals}
    return out


def sheet_rows(content: bytes, name: str) -> list[dict[str, str]]:
    """Rows of one worksheet as {column letter: text}, without an Excel dependency."""
    z = zipfile.ZipFile(io.BytesIO(content))
    shared = []
    if "xl/sharedStrings.xml" in z.namelist():
        shared = ["".join(t.text or "" for t in si.iter(XL + "t"))
                  for si in ElementTree.fromstring(z.read("xl/sharedStrings.xml"))]
    names = [s.get("name") for s in ElementTree.fromstring(z.read("xl/workbook.xml")).iter(XL + "sheet")]
    rows = []
    for r in ElementTree.fromstring(
            z.read(f"xl/worksheets/sheet{names.index(name) + 1}.xml")).iter(XL + "row"):
        row = {}
        for c in r.iter(XL + "c"):
            v, col = c.find(XL + "v"), re.match("[A-Z]+", c.get("r")).group()
            if v is not None:
                row[col] = shared[int(v.text)] if c.get("t") == "s" else v.text
            else:
                row[col] = "".join(t.text or "" for t in c.iter(XL + "t"))
        rows.append(row)
    return rows


def btos(file: str, question: str = "did this business use") -> dict:
    """Share of firms answering Yes on using AI in any business function, by collection cycle."""
    content = requests.get(BTOS + file, timeout=60).content
    rows = sheet_rows(content, "Response Estimates")
    errors = sheet_rows(content, "Response Standard Errors")
    head = rows[0]
    out: dict = {}
    for row, err in zip(rows, errors):
        text = " ".join(row.values())
        if question not in text or "Intelligence" not in text or "business functions" not in text:
            continue
        if "Yes" not in row.values():
            continue
        key = NAICS.get(row["A"], row["A"]) if "Sector" in head.values() else "All firms"
        cells = {head[c]: (v, err.get(c, "")) for c, v in row.items() if re.fullmatch(r"20\d{4}", head[c])}
        out[key] = {cycle: [float(v[:-1]), float(e[:-1])] for cycle, (v, e) in sorted(cells.items())
                    if v.endswith("%") and e.endswith("%")}
    return out


def official() -> dict:
    content = requests.get(BTOS + "National.xlsx", timeout=60).content
    dates = {}
    for r in sheet_rows(content, "Collection and Reference Dates")[1:]:
        # Excel serial dates count days from 1899-12-30.
        if "D" in r and r.get("E", "").isdigit():
            dates[r["D"]] = str(datetime.date(1899, 12, 30) + datetime.timedelta(int(r["E"])))
    eci = [
        {"date": r["date"], "eci": float(r["eci"]),
         "country": r["Country (of organization)"], "access": r["Model accessibility"]}
        for r in csv.DictReader(io.StringIO(requests.get(ECI, timeout=60).text))
        if r["eci"] and r["date"]]
    return {
        "_meta": {"retrieved": time.strftime("%Y-%m-%d"), "grade": "observed",
                  "eurostat": EUROSTAT, "btos": BTOS, "eci": ECI,
                  "btos_note": "value and standard error, percent. The question was reworded in "
                               "November 2025 and again in October 2026; cycles before the first "
                               "change are not comparable and are not in this question's row."},
        "eurostat": eurostat(),
        "btos_national": btos("National.xlsx"),
        "btos_expected_in_six_months": btos("National.xlsx", "During the next six months"),
        "btos_sector": btos("Sector.xlsx"),
        "btos_collection_start": dates,
        "eci": eci,
    }


def main() -> None:
    stage = sys.argv[1] if len(sys.argv) > 1 else ""
    if stage == "official":
        path, data = OUT.with_name("official.json"), official()
    elif stage == "openalex":
        path, data = OUT, openalex()
    elif stage == "arxiv":
        path, data = OUT.with_name("arxiv.json"), {
        "_meta": {"source": ARXIV, "retrieved": time.strftime("%Y-%m-%d"), "grade": "observed",
                  "terms": TERMS["ai"], "window": "submitted 1 January to 30 November"},
        "counts": arxiv()}
    else:
        sys.exit(__doc__)
    path.write_text(json.dumps(data, indent=1, ensure_ascii=False))


if __name__ == "__main__":
    main()

"""The local viewer: a small HTTP server and a self-contained HTML export.

Standard library only.  The page is static files plus three JSON endpoints:

    GET  /api/files            the files offered in the picker
    GET  /api/file?name=...    one file's text
    POST /api/convert          {"text": ..., "kind": "lean" | "md" | "tex"}
                               -> the linked, verified result (see ``core.payload``)

``export_html`` writes the same page with the result, scripts, styles and
fonts inlined, so the line-by-line view can be opened or shared without a
server (conversion buttons are hidden there, since they need Lean).
"""

from __future__ import annotations

import base64
import json
import re
import threading
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

from . import llm as llm_mod
from .core import Result, lean_to_paper, paper_to_lean, payload
from .lean.runner import LeanRunner, LeanUnavailable, find_project

STATIC = Path(__file__).with_name("static")
TYPES = {".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8",
         ".css": "text/css; charset=utf-8", ".woff2": "font/woff2", ".json": "application/json"}


def kind_of(name: str) -> str:
    suffix = Path(name).suffix.lower()
    return {".lean": "lean", ".tex": "tex", ".latex": "tex"}.get(suffix, "md")


def run_conversion(text: str, kind: str, run, llm=None) -> Result:
    if kind == "lean":
        return lean_to_paper(text, run)
    return paper_to_lean(text, run, kind, llm)


def make_handler(files: dict[str, Path], run, llm, lock):
    class Handler(BaseHTTPRequestHandler):
        def log_message(self, *_):  # keep the terminal quiet
            pass

        def _send(self, code: int, body: bytes, ctype: str) -> None:
            self.send_response(code)
            self.send_header("Content-Type", ctype)
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            self.wfile.write(body)

        def _json(self, obj, code: int = 200) -> None:
            self._send(code, json.dumps(obj, ensure_ascii=False).encode(), TYPES[".json"])

        def do_GET(self):
            url = urlparse(self.path)
            if url.path == "/api/files":
                return self._json({"files": [{"name": n, "kind": kind_of(n)} for n in files],
                                   "llm": llm is not None})
            if url.path == "/api/file":
                name = parse_qs(url.query).get("name", [""])[0]
                if name not in files:
                    return self._json({"error": "unknown file"}, 404)
                return self._json({"name": name, "kind": kind_of(name),
                                   "text": files[name].read_text(encoding="utf-8")})
            rel = "index.html" if url.path in ("/", "") else url.path.lstrip("/")
            target = (STATIC / rel).resolve()
            if STATIC.resolve() not in target.parents or not target.is_file():
                return self._send(404, b"not found", "text/plain")
            self._send(200, target.read_bytes(), TYPES.get(target.suffix, "application/octet-stream"))

        def do_POST(self):
            if urlparse(self.path).path != "/api/convert":
                return self._json({"error": "unknown endpoint"}, 404)
            try:
                length = int(self.headers.get("Content-Length", "0"))
                req = json.loads(self.rfile.read(length) or b"{}")
                kind = req.get("kind", "lean")
                if kind not in ("lean", "md", "tex"):
                    raise ValueError("kind must be lean, md or tex")
                with lock:  # one Lean process at a time keeps the machine responsive
                    result = run_conversion(req.get("text", ""), kind, run, llm)
                self._json(payload(result))
            except LeanUnavailable as e:
                self._json({"error": str(e)}, 503)
            except Exception as e:
                self._json({"error": f"{type(e).__name__}: {e}"}, 400)

    return Handler


def make_server(host: str, port: int, paths: list[Path], run=None, llm=None) -> ThreadingHTTPServer:
    files = {p.name: p for p in paths if p.is_file()}
    if run is None:
        run = LeanRunner(project=find_project(paths[0]) if paths else None)
    return ThreadingHTTPServer((host, port), make_handler(files, run, llm, threading.Lock()))


def serve(host: str, port: int, paths: list[Path], args=None, open_browser: bool = False) -> None:
    if not paths:
        examples = Path(__file__).resolve().parent.parent / "examples" / "leanpaper"
        paths = sorted(examples.glob("*.lean")) + sorted(examples.glob("*.md")) + sorted(examples.glob("*.tex"))
    project = None
    if args is not None and getattr(args, "project", None):
        project = Path(args.project)
    elif paths:
        project = find_project(paths[0])
    run = LeanRunner(project=project, timeout=getattr(args, "timeout", 300.0))
    llm = None if getattr(args, "no_llm", False) else llm_mod.default_backend()
    server = make_server(host, port, paths, run, llm)
    url = f"http://{host}:{server.server_address[1]}/"
    print(f"leanpaper viewer at {url}  (Ctrl-C to stop)")
    if open_browser:
        webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


def export_html(result: Result, name: str) -> str:
    """The viewer as one HTML file with ``result`` baked in."""
    html = (STATIC / "index.html").read_text(encoding="utf-8")
    css = (STATIC / "app.css").read_text(encoding="utf-8")
    js = (STATIC / "app.js").read_text(encoding="utf-8")
    katex_js = (STATIC / "katex" / "katex.min.js").read_text(encoding="utf-8")
    katex_css = (STATIC / "katex" / "katex.min.css").read_text(encoding="utf-8")

    def font(m: re.Match) -> str:
        f = STATIC / "katex" / m.group(1)
        if f.suffix != ".woff2" or not f.exists():
            return 'url("")'
        return f'url(data:font/woff2;base64,{base64.b64encode(f.read_bytes()).decode()})'

    katex_css = re.sub(r"url\(([^)]+)\)", font, katex_css)
    data = json.dumps({"name": name, **payload(result)}, ensure_ascii=False).replace("</", "<\\/")
    html = html.replace('<link rel="stylesheet" href="katex/katex.min.css">', f"<style>{katex_css}</style>")
    html = html.replace('<link rel="stylesheet" href="app.css">', f"<style>{css}</style>")
    html = html.replace('<script src="katex/katex.min.js"></script>',
                        "<script>" + katex_js.replace("</script", "<\\/script") + "</script>")
    html = html.replace('<script src="app.js"></script>',
                        f"<script>window.LEANPAPER_DATA = {data};</script>\n<script>{js}</script>")
    return html

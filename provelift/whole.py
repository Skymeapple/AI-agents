"""A whole program: a proof for every paragraph it can reach, and a Java program
put together from the proved translations.

Every DISPLAY, file operation, CALL and PERFORM is an outside step of some slice.
If each slice is proved, both versions take the same steps in the same order with
the same data, and the steps that perform a paragraph lead to another proved
slice. By induction on the steps taken, the two programs then do the same, as far
as files, CALLs and DISPLAY answer alike. Those are written here by hand, once,
for the few forms in use; that part is tested, not proved.
"""
from __future__ import annotations

import os
import re
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path

from . import cobol, runtime
from .cobol import Unsupported
from .slicer import Source, _blank, expand, free

_ENDS = re.compile(r"(?<![\w-])(GOBACK|STOP\s+RUN|EXIT\s+PROGRAM)(?![\w-])", re.I)
_TOKEN = re.compile(r""""[^"]*"|'[^']*'|[^\s,]+""")


@dataclass
class Slice:
    name: str  # the PERFORM range, e.g. "A" or "A THRU B"
    prog: cobol.Program
    steps: list


def slices(src: Source) -> list[Slice]:
    """The slice of the first paragraph and of each one its steps lead to."""
    entry = src.order[0]
    last = _blank(src.paras[entry])
    ends = list(_ENDS.finditer(last))
    if not ends or last[ends[-1].end():].strip(" \n.") or \
            not re.search(r"\.\s*$", last[:ends[-1].start()]):
        raise Unsupported(f"{entry} does not end with GOBACK as a sentence of its own")
    out, todo = {}, [entry]
    while todo:
        name = todo.pop(0)
        if name in out:
            continue
        first, _, upto = name.partition(" THRU ")
        text = src.slice(first, upto or first)
        # A slice cannot tell "back to the caller" from "end of the run".
        inside = [n for n in src.paras if re.search(rf"(?m)^{re.escape(n)}\.$", text)]
        if any(_ENDS.search(_blank(src.paras[n])) for n in inside if n != entry) or \
                name != entry and entry in inside:
            raise Unsupported(f"the end of the run below {name}")
        out[name] = Slice(name, cobol.parse(text), list(src.steps))
        todo += [s[8:] for s in src.steps if s.startswith("PERFORM ")]
    return list(out.values())


class Storage:
    """Where each data item of the program lies, and what it holds at the start."""

    def __init__(self, src):
        text = "\n".join(runtime.declare(src.roots))
        using = " ".join(r.name for r in src.roots if "REDEFINES" not in r.clauses)
        self.prog = cobol.parse(
            "IDENTIFICATION DIVISION.\nPROGRAM-ID. ALLDATA IS INITIAL.\nDATA DIVISION.\n"
            f"LINKAGE SECTION.\n{text}\nPROCEDURE DIVISION USING {using}.\nP. GOBACK.\n")
        self.start = {}  # area -> its bytes as a string
        items = {}
        for r in src.roots:
            todo = [r]
            while todo:
                it = todo.pop()
                items[tuple(it.path)] = it
                todo += it.children
        for area, cells in self.prog.areas.items():
            self.start[area] = "".join(self._initial(c, items) for c in cells)

    def _initial(self, cell, items):
        f = cell.field
        path = next(p for p, g in self.prog.names[f.name.split(" OF ")[0]] if g is f) \
            if not f.filler else None
        it = items.get(path)
        value = cobol._initial(it, f) if it else cobol.UNSET
        if f.text:
            return " " * f.size if value is cobol.UNSET else \
                "".join(map(chr, value.t))
        n = 0 if value is cobol.UNSET else value.t
        if f.usage == "COMP":
            return n.to_bytes(f.size, "big", signed=f.signed).decode("latin-1")
        if f.usage != "DISPLAY" or n < 0:
            raise Unsupported(f"the initial bytes of {f.name}")
        return f"{n:0{f.size}d}"  # positive, signed or not, is plain digits here

    def find(self, name, of=()):
        """The field a name in the program stands for."""
        found = [f for p, f in self.prog.names.get(name.upper(), ())
                 if _within([x.upper() for x in of], p[1:])]
        if len(found) != 1 or found[0].dims:
            raise Unsupported(f"data item {name}")
        return found[0]

    def same(self, prog, cell):
        """The field here that a cell of a slice stands for."""
        for entries in prog.names.values():
            for path, f in entries:
                if f is cell.field and not f.filler and not f.dims:
                    got = [g for p, g in self.prog.names[path[0]] if tuple(p) == tuple(path)]
                    if len(got) == 1:
                        return got[0]
        raise Unsupported(f"{cell.name} in a whole program")


def _within(names, path):
    path = list(path)
    for n in names:
        if n not in path:
            return False
        path = path[path.index(n) + 1:]
    return True


def files(source, folders=()):
    """{file: {assign, organization, access, key, status, record}}"""
    text, out = free(source), {}
    head = re.split(r"\bPROCEDURE\s+DIVISION\b", text, flags=re.I)[0]
    for m in re.finditer(r"\bSELECT\s+([\w-]+)\s+ASSIGN\s+(?:TO\s+)?([\w-]+)([^.]*)\.", head, re.I):
        def clause(pattern, rest=m[3]):
            c = re.search(pattern + r"\s+(?:IS\s+)?([\w-]+)", rest, re.I)
            return c[1].upper() if c else None
        out[m[1].upper()] = {
            "assign": m[2].upper(), "organization": clause(r"\bORGANIZATION") or "SEQUENTIAL",
            "access": clause(r"\bACCESS(?:\s+MODE)?") or "SEQUENTIAL",
            "key": clause(r"\bRECORD\s+KEY"), "status": clause(r"\bSTATUS")}
    for m in re.finditer(r"\bFD\s+([\w-]+)[^.]*\.(.*?)(?=\bFD\s|\b[\w-]+\s+SECTION\b|\Z)",
                         expand(head, folders), re.I | re.S):
        records = re.findall(r"(?m)^\s*01\s+([\w-]+)", m[2])
        if len(records) != 1:
            raise Unsupported(f"FD {m[1]} with {len(records)} records")
        out[m[1].upper()]["record"] = records[0].upper()
    return out


def _str(s):
    return '"' + "".join(c if " " <= c <= "~" and c not in '"\\' else f"\\{ord(c):03o}"
                         for c in s) + '"'


def _at(f):
    return f"{_str(f.area)}, {f.offset}, {f.size}"


def _operation(step, src_files, store, slice_):
    """Java for one outside step that is not a PERFORM."""
    words = _TOKEN.findall(step.rstrip(" ."))
    verb, rest = words[0].upper(), words[1:]
    up = [w.upper() for w in rest]
    if verb == "DISPLAY":
        out, i = [], 0
        while i < len(rest):
            w, i = rest[i], i + 1
            if w[0] in "\"'":
                out.append(_str(w[1:-1]))
                continue
            of = []
            while i + 1 < len(rest) and up[i] in ("OF", "IN"):
                of, i = [*of, rest[i + 1]], i + 2
            f = store.find(w, of)
            if f.kind == "num" and (f.usage != "DISPLAY" or f.signed or f.scale):
                raise Unsupported(f"DISPLAY of {w}")
            out.append(f"World.get({_at(f)})")
        return f"World.display({' + '.join(out)});"
    if verb == "CALL" and up[0].strip("\"'") == "CEE3ABD" and len(rest) == 4 and up[1] == "USING":
        f = store.find(rest[2])
        return f"World.abend(World.number({_at(f)}));"
    if verb == "STOP":  # ends the slice itself
        return ""
    if verb == "OPEN" and len(up) == 2 and up[0] == "INPUT" and up[1] in src_files:
        return f"{_file(up[1], src_files)}.open();"
    if verb == "CLOSE" and len(up) == 1 and up[0] in src_files:
        return f"{_file(up[0], src_files)}.close();"
    if verb == "READ" and up[0] in src_files:
        f, into, rest = src_files[up[0]], "null", [w for w in up[1:] if w not in ("RECORD", "NEXT")]
        while rest:
            if rest[0] == "INTO" and len(rest) > 1:
                g = store.find(rest[1])
                if g.kind != "group":
                    raise Unsupported(f"READ INTO {g.name}")
                into, rest = f"new Object[] {{{_at(g)}}}", rest[2:]
            elif rest[:2] == ["KEY", "IS"] and rest[2:3] == [f["key"]]:
                rest = rest[3:]
            else:
                raise Unsupported(f"step {step}")
        line = f"{_file(up[0], src_files)}.read({into})"
        if any(c.name == "OUTSIDE-RESULT" for c in slice_.prog.linkage):
            return f"result = {line} ? 0 : 1;"
        return line + ";"
    raise Unsupported(f"step {step}")


def _file(name, src_files):
    return "World.F_" + re.sub(r"\W", "_", name)


def assemble(source, folders, proved) -> dict:
    """{path: Java source} of the whole program.

    proved: {slice name: class T that was proved for it}.
    """
    src = Source(source, folders, display=True)
    cut, store, fs = slices(src), Storage(src), files(source, folders)
    package = {s.name: f"s{i}" for i, s in enumerate(cut)}
    out = {}
    for s in cut:
        load, save = [], []
        for c in s.prog.linkage:
            if c.name == "OUTSIDE-STEP" or c.name == "OUTSIDE-RESULT":
                load.append(f"r.{c.java} = new BigDecimal({'result' if 'RESULT' in c.name else 0});")
                continue
            f = store.same(s.prog, c)
            if c.text:
                load.append(f"r.{c.java} = World.get({_at(f)});")
                save.append(f"World.set({_at(f)}, r.{c.java});")
                continue
            if f.usage != "COMP" and (f.usage != "DISPLAY" or f.signed):
                raise Unsupported(f"{f.usage} item {f.name} in a whole program")
            kind = "true" if f.usage == "COMP" else "false"
            load.append(f"r.{c.java} = World.decimal({_at(f)}, {kind}, {c.scale});")
            save.append(f"World.decimal({_at(f)}, {kind}, {c.scale}, r.{c.java});")
        cases = []
        for i, step in enumerate(s.steps, 1):
            do = f"{package[step[8:]]}.Drv.perform();" if step.startswith("PERFORM ") \
                else _operation(step, fs, store, s)
            cases.append(f"      case {i}: {do} break;")
        nl = "\n    "
        pk = f"package {package[s.name]};\n"
        number = next((c.java for c in s.prog.linkage if c.name == "OUTSIDE-STEP"), None)
        outside = "" if not s.steps else f"""
  static void outside(Rec r) {{
    save(r);
    int result = 0;
    switch (r.{number}.intValueExact()) {{
{chr(10).join(cases)}
      default: throw new IllegalStateException();
    }}
    load(r, result);
  }}"""
        out[f"{package[s.name]}/T.java"] = f"{pk}// {s.name}\n{proved[s.name]}"
        out[f"{package[s.name]}/Rec.java"] = pk + runtime.rec_class(s.prog)
        out[f"{package[s.name]}/Drv.java"] = f"""{pk}import java.math.BigDecimal;
import w.World;
public class Drv {{
  static void load(Rec r, int result) {{
    {nl.join(load)}
  }}
  static void save(Rec r) {{
    {nl.join(save)}
  }}
  public static void perform() {{
    Rec r = new Rec();
    load(r, 0);
    T.run(r);
    save(r);
  }}{outside}
}}
"""
    decl = [f"    put({_str(a)}, {_str(v)});" for a, v in store.start.items()]
    declared = []
    for name, f in fs.items():
        rec, key = store.find(f["record"]), f["key"]
        keyed = f["organization"] == "INDEXED"
        if f["organization"] not in ("INDEXED", "SEQUENTIAL") or f["status"] is None or \
                f["access"] not in ("SEQUENTIAL", "RANDOM"):
            raise Unsupported(f"file {name}")
        k = store.find(key, [f["record"]]) if keyed else None
        declared.append(
            f"  public static final World {_file(name, fs)[6:]} = new World({_str(f['assign'])}, "
            f"{_at(rec)}, {k.offset if k else -1}, {k.size if k else 0}, "
            f"{str(f['access'] == 'RANDOM').lower()}, {_str(store.find(f['status']).area)}, "
            f"{store.find(f['status']).offset});")
    out["w/World.java"] = _WORLD.replace("//START", "\n".join(decl)).replace(
        "//FILES", "\n".join(declared))
    return out


_WORLD = r"""package w;
import java.io.*;
import java.math.*;
import java.nio.file.*;
import java.util.*;
import static java.nio.charset.StandardCharsets.ISO_8859_1;

/** Storage, files and output of the program. Not proved: see whole.py. */
public class World {
  static final Map<String, StringBuilder> mem = new HashMap<>();
  static void put(String area, String v) { mem.put(area, new StringBuilder(v)); }
  static {
//START
  }
  static final PrintStream out = new PrintStream(new BufferedOutputStream(
      new FileOutputStream(FileDescriptor.out)), false, ISO_8859_1);

  public static String get(String area, int at, int n) { return mem.get(area).substring(at, at + n); }
  public static void set(String area, int at, int n, String v) {
    if (v.length() != n) throw new IllegalStateException(area + " gets " + v.length() + " characters");
    mem.get(area).replace(at, at + n, v);
  }
  public static BigDecimal decimal(String area, int at, int n, boolean binary, int scale) {
    String s = get(area, at, n);
    if (binary) return new BigDecimal(new BigInteger(s.getBytes(ISO_8859_1)), scale);
    // The proofs leave such contents out, so the program must not go on.
    if (!s.matches("[0-9]+")) throw new IllegalStateException(area + " holds no digits at " + at);
    return new BigDecimal(new BigInteger(s), scale);
  }
  public static void decimal(String area, int at, int n, boolean binary, int scale, BigDecimal v) {
    BigInteger t = v.setScale(scale, RoundingMode.UNNECESSARY).unscaledValue();
    if (!binary) { set(area, at, n, String.format("%0" + n + "d", t)); return; }
    byte[] b = new byte[n];
    for (int i = n - 1; i >= 0; i--, t = t.shiftRight(8)) b[i] = t.byteValue();
    set(area, at, n, new String(b, ISO_8859_1));
  }
  public static int number(String area, int at, int n) { return decimal(area, at, n, true, 0).intValueExact(); }
  public static void display(String s) { out.print(s); out.print('\n'); }
  public static void abend(int code) { out.flush(); System.exit(code & 255); }

  // One file: fixed-length records in <folder>/<name>, keyed ones in key order.
  static String folder;
  final String name, area, status;
  final int at, size, keyAt, keySize, statusAt;
  final boolean random;
  TreeMap<String, String> rows;
  Iterator<String> next;
  World(String name, String area, int at, int size, int keyAt, int keySize, boolean random,
        String status, int statusAt) {
    this.name = name; this.area = area; this.at = at; this.size = size; this.keyAt = keyAt;
    this.keySize = keySize; this.random = random; this.status = status; this.statusAt = statusAt;
  }
  boolean done(String code) { set(status, statusAt, 2, code); return code.charAt(0) == '0'; }
  public void open() {
    Path p = Path.of(folder, name);
    if (!Files.exists(p)) { done("35"); return; }
    try {
      String all = Files.readString(p, ISO_8859_1);
      rows = new TreeMap<>();
      for (int i = 0; i < all.length(); i += size) {
        String row = all.substring(i, i + size);
        rows.put(keyAt < 0 ? String.format("%09d", i / size)
                           : row.substring(keyAt - at, keyAt - at + keySize), row);
      }
      next = rows.values().iterator();
      done("00");
    } catch (IOException e) { done("30"); }
  }
  /** Whether a record was read. into: area, offset and size of a group. */
  public boolean read(Object[] into) {
    String row = random ? rows.get(get(area, keyAt, keySize)) : next.hasNext() ? next.next() : null;
    if (row == null) return done(random ? "23" : "10");
    set(area, at, size, row);
    if (into != null) {
      int n = (Integer) into[2];
      set((String) into[0], (Integer) into[1], n,
          row.length() >= n ? row.substring(0, n) : row + " ".repeat(n - row.length()));
    }
    return done("00");
  }
  public void close() { rows = null; done("00"); }

//FILES

  public static void main(String[] a) {
    folder = a[0];
    s0.Drv.perform();
    out.flush();
  }
}
"""


_LOAD = """IDENTIFICATION DIVISION.
PROGRAM-ID. LOADER.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
  SELECT FI ASSIGN TO "flat" ORGANIZATION SEQUENTIAL.
  SELECT FO ASSIGN TO "keyed" ORGANIZATION INDEXED ACCESS DYNAMIC RECORD KEY K.
DATA DIVISION.
FILE SECTION.
FD FI.
01 RI PIC X({size}).
FD FO.
01 RO.
{before}  05 K PIC X({key}).
  05 FILLER PIC X({after}).
WORKING-STORAGE SECTION.
01 E PIC 9 VALUE 0.
PROCEDURE DIVISION.
M.
  OPEN INPUT FI OUTPUT FO
  PERFORM UNTIL E = 1
    READ FI AT END MOVE 1 TO E
    NOT AT END MOVE RI TO RO WRITE RO INVALID KEY DISPLAY "DUPLICATE KEY" END-WRITE END-READ
  END-PERFORM
  CLOSE FI FO
  STOP RUN.
"""

_ABEND = """IDENTIFICATION DIVISION.
PROGRAM-ID. CEE3ABD.
DATA DIVISION.
LINKAGE SECTION.
01 CODE-IN PIC S9(9) BINARY.
01 TIMING PIC S9(9) BINARY.
PROCEDURE DIVISION USING CODE-IN TIMING.
M.
  MOVE CODE-IN TO RETURN-CODE
  STOP RUN.
"""


class Bench:
    """The original under cobc and the assembled Java, on the same files."""

    def __init__(self, folder, source_path, folders, java):
        self.dir = Path(folder)
        source = Path(source_path).read_text(errors="replace")
        store = Storage(Source(source, folders, display=True))
        self.files = {}  # name on disk -> (record size, key offset or None, key size)
        for f in files(source, folders).values():
            rec = store.find(f["record"])
            k = store.find(f["key"], [f["record"]]) if f["organization"] == "INDEXED" else None
            self.files[f["assign"]] = (rec.size, k.offset if k else None, k.size if k else 0)
        for path, text in java.items():
            p = self.dir / "java" / path
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(text)
        self._do(["javac", "-d", "classes", *(f"java/{p}" for p in java)])
        (self.dir / "CEE3ABD.cob").write_text(_ABEND)
        self._do(["cobc", "-m", "-free", "CEE3ABD.cob"])
        self._do(["cobc", "-x", "-o", "original", *(f"-I{Path(d).resolve()}" for d in folders),
                  str(Path(source_path).resolve())])
        for name, (size, at, key) in self.files.items():
            if at is not None:
                (self.dir / f"load{name}.cob").write_text(_LOAD.format(
                    size=size, key=key, after=size - at - key,
                    before=f"  05 FILLER PIC X({at}).\n" if at else ""))
                self._do(["cobc", "-x", "-free", f"load{name}.cob"])

    def _do(self, cmd):
        r = runtime._sh(cmd, self.dir)
        if r.returncode:
            raise runtime.CompileError(r.stderr[-1500:])

    def run(self, rows):
        """rows: {file name: [records], or None for a missing file}.
        ((exit code, output) of the COBOL, the same of the Java)"""
        with tempfile.TemporaryDirectory(dir=self.dir) as d:
            flat, env = Path(d, "flat"), {**os.environ, "COB_LIBRARY_PATH": str(self.dir)}
            flat.mkdir()
            for name, records in rows.items():
                env[f"DD_{name}"] = str(Path(d, name))
                if records is None:
                    continue
                size, at, _ = self.files[name]
                data = b"".join(r.encode("latin-1").ljust(size) for r in records)
                Path(flat, name).write_bytes(data)
                if at is None:
                    Path(d, name).write_bytes(data)
                    continue
                r = subprocess.run([self.dir / f"load{name}"], cwd=d, capture_output=True, env={
                    **env, "DD_flat": str(Path(flat, name)), "DD_keyed": str(Path(d, name))})
                if r.returncode or r.stdout:
                    raise runtime.CompileError(f"loading {name}: {r.stdout}{r.stderr}")
            out = []
            for cmd in ([self.dir / "original"], ["java", "-XX:TieredStopAtLevel=1", "-cp",
                                                 self.dir / "classes", "w.World", flat]):
                r = subprocess.run(cmd, cwd=d, env=env, capture_output=True, timeout=60)
                out.append((r.returncode, r.stdout))
                if b"Exception" in r.stderr:
                    out[-1] = (r.returncode, r.stderr)
            return tuple(out)

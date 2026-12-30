"""Typeset every canonical hour and the Mass propers with the Divinum Officium engine, dedupe, store in SQLite.

  git clone --depth 1 https://github.com/DivinumOfficium/divinum-officium
  python3 texts-generate.py 2029-01-01 2030-12-31 /tmp/texts.db ./divinum-officium     # needs perl; about 20 minutes a year, can be resumed
  python3 texts-pack.py /tmp/texts.db ../data/horae.db
"""
import sqlite3, subprocess, sys, zlib, json, re, datetime as dt
from concurrent.futures import ThreadPoolExecutor
from html.parser import HTMLParser
from html import escape
ROOT = sys.argv[4].rstrip("/") + "/web/cgi-bin" if len(sys.argv) > 4 else ""
HOURS = ["Matutinum", "Laudes", "Prima", "Tertia", "Sexta", "Nona", "Vesperae", "Completorium", "Missa"]
class Px(HTMLParser):
    def __init__(s): super().__init__(convert_charrefs=True); s.rows = []; s.cell = None; s.st = []; s.div = 0; s.head = ""; s.col = None; s.inp = False; s.span = ""; s.h2 = False
    def handle_starttag(s, t, a):
        a = dict(a); tag = None
        if t == "p" and not s.rows: s.inp = True
        elif t == "h2": s.inp = False; s.h2 = True
        elif t == "tr": s.rows.append([])
        elif t == "td" and s.rows: s.cell = []; s.st = []
        elif t == "div": s.div += 1
        elif t == "br":
            if s.cell is not None and not s.div: s.cell.append("\n")
            elif s.inp and s.cell is None: s.head += "\n"
        elif t in ("font", "span"):
            red = a.get("color") == "red" or "color:red" in (a.get("style") or "")
            if s.inp and s.cell is None:
                if t == "font" and s.col is None: s.col = a.get("color") or "white"
                return
            z = a.get("size")
            tag = "h" if (z == "+1" and red) else "i" if (z == "+2" and red) else "v" if (z == "1" and red) else "s" if z == "-1" else "r" if red else ""
            s.st.append((t, tag))
            if s.cell is not None and not s.div and tag: s.cell.append(f"<{tag}>")
    def handle_endtag(s, t):
        if t == "div": s.div = max(0, s.div - 1)
        elif t == "h2": s.h2 = False
        elif t == "td" and s.cell is not None:
            x = "".join(s.cell).replace("\xa0", " "); x = re.sub(r"[ \t]+", " ", x); x = re.sub(r" ?\n ?", "\n", x); x = re.sub(r"\n{2,}", "\n", x).strip()
            x = re.sub(r"<(\w)>\s*</\1>", "", x); s.rows[-1].append(x); s.cell = None
        elif t in ("font", "span") and s.st:
            k, tag = s.st.pop()
            if s.cell is not None and not s.div and tag: s.cell.append(f"</{tag}>")
    def handle_data(s, d):
        if s.cell is not None:
            if not s.div: s.cell.append(escape(d.replace("\n", " "), False))
        elif s.inp and not s.h2: s.head += d
def run(d, h, lang):
    pl, wd = ("officium.pl", "horas") if h != "Missa" else ("missa.pl", "missa")
    cmd = ["perl", pl, f"date={d.month}-{d.day}-{d.year}", "command=pray" + (h if h != "Missa" else "SanctaMissa"), "version=Rubrics 1960 - 1960", "lang1=Latin", f"lang2={lang}", "content=1", "Propers=1"]
    r = subprocess.run(cmd, cwd=f"{ROOT}/{wd}", capture_output=True, timeout=60); p = Px(); p.feed(r.stdout.decode("utf-8", "replace").split("\n\n", 1)[1]); return p
def day(d):
    out = []
    for h in HOURS:
        e, p = run(d, h, "English"), run(d, h, "Portugues")
        ro = [r for r in e.rows if len(r) == 2]; rp = [r for r in p.rows if len(r) == 2]
        assert len(ro) == len(rp) and ro, (d, h, len(ro), len(rp))
        head = [x.strip() for x in re.sub(r"[ \u2003]+", " ", e.head.replace("\u2003", "\n")).split("\n") if x.strip()]
        out.append((h, head, e.col, [(a[0], a[1], b[1]) for a, b in zip(ro, rp)]))
    return d, out
if __name__ == "__main__":
    a, b, path = dt.date.fromisoformat(sys.argv[1]), dt.date.fromisoformat(sys.argv[2]), sys.argv[3]
    db = sqlite3.connect(path); db.executescript("CREATE TABLE IF NOT EXISTS txt(id INTEGER PRIMARY KEY, z BLOB); CREATE TABLE IF NOT EXISTS hour(d TEXT, h INTEGER, title TEXT, color TEXT, ids BLOB, PRIMARY KEY(d,h)) WITHOUT ROWID;")
    seen = {zlib.decompress(z).decode(): i for i, z in db.execute("SELECT id,z FROM txt")}
    def tid(t):
        if t not in seen: seen[t] = len(seen) + 1; db.execute("INSERT INTO txt VALUES(?,?)", (seen[t], zlib.compress(t.encode(), 9)))
        return seen[t]
    days = [a + dt.timedelta(i) for i in range((b - a).days + 1)]
    days = [d for d in days if db.execute("SELECT count(*) FROM hour WHERE d=?", (str(d),)).fetchone()[0] < 9]
    with ThreadPoolExecutor(2) as ex:
        for n, (d, out) in enumerate(ex.map(day, days)):
            for h, head, col, rows in out:
                db.execute("INSERT OR REPLACE INTO hour VALUES(?,?,?,?,?)", (str(d), HOURS.index(h), json.dumps(head, ensure_ascii=False), col, zlib.compress(json.dumps([[tid(x) for x in r] for r in rows]).encode(), 9)))
            db.commit()
            if n % 20 == 0: print(d, len(seen), flush=True)
    print("DONE", flush=True)

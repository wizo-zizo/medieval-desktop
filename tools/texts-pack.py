"""Repack the generated texts: every line is stored once, in small compressed blocks."""
import sqlite3, zlib, lzma, json, os, sys
src, final = sys.argv[1], sys.argv[2]; out = final + ".new"; N = 128
if os.path.exists(out): os.remove(out)
a = sqlite3.connect(f"file:{src}?mode=ro", uri=True); a.execute("BEGIN"); a.execute("SELECT count(*) FROM hour").fetchone(); b = sqlite3.connect(out)
b.executescript("PRAGMA page_size=4096; CREATE TABLE L(b INTEGER PRIMARY KEY, z BLOB); CREATE TABLE C(b INTEGER PRIMARY KEY, z BLOB); CREATE TABLE D(d INTEGER PRIMARY KEY, z BLOB); CREATE TABLE M(k TEXT PRIMARY KEY, v TEXT);")
li, lines, ci, cells = {}, [], {}, []
def L(t):
    if t not in li: li[t] = len(lines); lines.append(t)
    return li[t]
txt = {i: zlib.decompress(z).decode() for i, z in a.execute("SELECT id,z FROM txt")}
def Cc(i):
    if i not in ci: ci[i] = len(cells); cells.append([L(x) for x in txt[i].split("\n")])
    return ci[i]
days = [r[0] for r in a.execute("SELECT d FROM hour GROUP BY d HAVING count(*)=9 ORDER BY d")]
z = lambda o: zlib.compress(json.dumps(o, ensure_ascii=False, separators=(",", ":")).encode(), 9)
for d in days:
    o = []
    for h, t, c, ids in a.execute("SELECT h,title,color,ids FROM hour WHERE d=? ORDER BY h", (d,)):
        o.append([L(t), c, [[Cc(x) for x in r] for r in json.loads(zlib.decompress(ids))]])
    b.execute("INSERT INTO D VALUES(?,?)", (int(d.replace("-", "")), z(o)))
F = [{"id": lzma.FILTER_LZMA2, "preset": 9 | lzma.PRESET_EXTREME, "dict_size": 1 << 20}]; NL = 1024
for i in range(0, len(cells), N): b.execute("INSERT INTO C VALUES(?,?)", (i // N, z(cells[i:i + N])))
for i in range(0, len(lines), NL): b.execute("INSERT INTO L VALUES(?,?)", (i // NL, lzma.compress("\n".join(lines[i:i + NL]).encode(), lzma.FORMAT_RAW, filters=F)))
b.executemany("INSERT INTO M VALUES(?,?)", [("cells", str(N)), ("lines", str(NL)), ("first", days[0]), ("last", days[-1]), ("source", "Divinum Officium, MIT licence, https://github.com/DivinumOfficium/divinum-officium"), ("rubrics", "Rubrics 1960")])
b.commit(); b.execute("VACUUM"); b.close(); os.replace(out, final); out = final
print(len(days), "days", len(lines), "lines", len(cells), "cells", os.path.getsize(out) // 1024, "KB")

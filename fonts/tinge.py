"""Makes the title font of each theme: the same letters with other colours and another name. Run by install.sh.
usage: tinge.py FONTS OUTDIR      (FONTS has ScriptoriumTitulus.otf and titulus.json)"""
import json, os, struct, sys
def tables(b):
    n = struct.unpack(">H", b[4:6])[0]; r = [struct.unpack(">4sLLL", b[12 + 16 * i:28 + 16 * i]) for i in range(n)]
    return {t: b[o:o + l] for t, _c, o, l in r}
def checksum(b): b += bytes(-len(b) % 4); return sum(struct.unpack(f">{len(b) // 4}L", b)) & 0xffffffff
def font(kind, t):
    n = len(t); e = n.bit_length() - 1; head, body, at = b"", b"", 12 + 16 * n
    t["head"] = t["head"][:8] + bytes(4) + t["head"][12:]
    for k in sorted(t): head += struct.pack(">4sLLL", k.encode(), checksum(t[k]), at + len(body), len(t[k])); body += t[k] + bytes(-len(t[k]) % 4)
    b = kind + struct.pack(">HHHH", n, 16 << e, e, n * 16 - (16 << e)) + head + body; h = b.index(b"head"); o = struct.unpack(">L", b[h + 8:h + 12])[0]
    return b[:o + 8] + struct.pack(">L", (0xB1B0AFBA - checksum(b)) & 0xffffffff) + b[o + 12:]
def name(b, mode):
    _f, n, o = struct.unpack(">HHH", b[:6]); rec, txt = b"", b""
    for i in range(n):
        p, e, l, k, ln, at = struct.unpack(">6H", b[6 + 12 * i:18 + 12 * i]); c = "mac_roman" if p == 1 else "utf-16-be"; s = b[o + at:o + at + ln].decode(c)
        s = s.replace("Scriptorium Titulus", "Scriptorium Titulus" + mode.replace("-", " ")).replace("ScriptoriumTitulus", "ScriptoriumTitulus" + mode.replace("-", "")).encode(c); rec += struct.pack(">6H", p, e, l, k, len(s), len(txt)); txt += s
    return struct.pack(">HHH", 0, n, 6 + 12 * n) + rec + txt
def main(src, out):
    with open(os.path.join(src, "ScriptoriumTitulus.otf"), "rb") as f: b = f.read()
    with open(os.path.join(src, "titulus.json")) as f: looks = json.load(f)
    for mode, colours in looks.items():
        t = {k.decode(): v for k, v in tables(b).items()}; c = t["CPAL"]; o = struct.unpack(">L", c[8:12])[0]
        t["CPAL"] = c[:o] + b"".join(bytes((int(h[5:7], 16), int(h[3:5], 16), int(h[1:3], 16), 255)) for h in colours) + c[o + 4 * len(colours):]; t["name"] = name(t["name"], mode)
        with open(os.path.join(out, "ScriptoriumTitulus" + mode.replace("-", "") + ".otf"), "wb") as f: f.write(font(b[:4], t))
if __name__ == "__main__": main(*sys.argv[1:3])

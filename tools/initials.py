"""Scriptorium Initials: Goudy's engraved capitals of 1918 as a font, so that a widget can set one. Each letter is the dark ground; the paper shows through.
usage: TYPE1=... python3 initials.py OUT.otf"""
import sys
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.t2CharStringPen import T2CharStringPen
from fontTools.pens.transformPen import TransformPen
from type1 import F1
G = F1("public/initials/GoudyIn.pfb"); U = 1000; names = [c for c in "ABCDEFGHIJKLMNOPQRSTUVWXYZ" if c in G.g]
cs, mt = {}, {}
for n in [".notdef", "space"] + names:
    p = T2CharStringPen(U, None)
    if n in names:
        b = BoundsPen(None); G.g[n].draw(b); x0, y0, x1, y1 = b.bounds; G.g[n].draw(TransformPen(p, (U / (x1 - x0), 0, 0, U / (y1 - y0), -x0 * U / (x1 - x0), -y0 * U / (y1 - y0))))
    cs[n] = p.getCharString(); mt[n] = (U, 0)
f = FontBuilder(U, isTTF=False); f.setupGlyphOrder(list(cs)); f.setupCharacterMap({32: "space", **{ord(n): n for n in names}, **{ord(n.lower()): n for n in names}})
f.setupCFF("ScriptoriumInitials", {"FullName": "Scriptorium Initials", "FamilyName": "Scriptorium Initials"}, cs, {}); f.setupHorizontalMetrics(mt); f.setupHorizontalHeader(ascent=U, descent=0)
f.setupNameTable({"familyName": "Scriptorium Initials", "styleName": "Regular", "uniqueFontIdentifier": "ScriptoriumInitials-1.0", "fullName": "Scriptorium Initials", "psName": "ScriptoriumInitials", "licenseDescription": "LPPL 1.3, from the CTAN package initials"})
f.setupOS2(sTypoAscender=U, sTypoDescender=0, sTypoLineGap=0, usWinAscent=U, usWinDescent=0, fsSelection=0x40 | 0x80); f.setupPost(); f.save(sys.argv[1]); print("".join(names))

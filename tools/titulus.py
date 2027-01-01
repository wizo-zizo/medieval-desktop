"""Scriptorium Titulus: the title-bar lettering, on a sign. Every letter brings its own piece of the plate, and the first and last bring
the dovetailed ends of a Roman tablet (tabula ansata), so the sign is always exactly as long as the title.
A colour font (COLR 0) made from Scriptorium Textura (OFL), and a list of the colours of each theme: fonts/tinge.py makes one font for each
when the theme is installed.
usage: titulus.py fonts/ScriptoriumTextura.otf fonts"""
import json, sys
from fontTools.colorLib.builder import buildCOLR, buildCPAL
from fontTools.feaLib.builder import addOpenTypeFeaturesFromString
from fontTools.pens.t2CharStringPen import T2CharStringPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from borders import INK
from palette import P, rgb
KEY = {"": "vellum", "-Dark": "vellum-dark", "-Marian": "marian", "-Marian-Dark": "marian-dark", "-Lent": "lent", "-Lent-Dark": "lent-dark", "-Requiem": "requiem", "-Requiem-Dark": "requiem-dark"}
TOP, FOOT, RULE, GAP, OVER, AIR = 1000, -420, 60, 50, 45, 30      # AIR: added on both sides of a letter; OVER: how far a piece of the plate reaches under the next one
WING = 330
def colours(mode): ON = INK[mode][0]; p = P[KEY[mode]]; return [p["page"], ON["ink"], p["thin"], ON["title"], ON.get("dye", p["accent"])]
def make(src, mode, out):
    f = TTFont(src); gs = f.getGlyphSet(); order = list(f.getGlyphOrder()); cff = f["CFF "].cff; top = cff.topDictIndex[0]; new = []; hm = f["hmtx"]; layers = {}
    def add(name, adv, draw):
        p = T2CharStringPen(adv, None); draw(p); cs = p.getCharString(top.Private, top.GlobalSubrs); top.CharStrings.charStringsIndex.append(cs); top.CharStrings.charStrings[name] = len(top.CharStrings.charStringsIndex) - 1
        if name not in top.charset: top.charset.append(name)
        hm[name] = (adv, 0); new.append(name); return name
    def poly(*pts): return lambda p: ([p.moveTo(pts[0])] + [p.lineTo(q) for q in pts[1:]] + [p.closePath()])
    def rects(*r): return lambda p: [poly((a, b), (c, b), (c, d), (a, d))(p) for a, b, c, d in r]
    plates, drawn = {}, {}
    for g in order:
        if g == ".notdef": continue
        adv = hm[g][0] + (2 * AIR if hm[g][0] else 0); src_g = gs[g]
        q = T2CharStringPen(adv, None); src_g.draw(TransformPen(q, (1, 0, 0, 1, AIR, 0))); drawn[g] = q.getCharString(top.Private, top.GlobalSubrs)
        if adv not in plates:
            a, b = -OVER, adv + OVER; i = RULE + GAP
            plates[adv] = (add(f"p{adv}", adv, rects((a, FOOT, b, TOP))), add(f"r{adv}", adv, rects((a, FOOT, b, FOOT + RULE), (a, TOP - RULE, b, TOP))), add(f"t{adv}", adv, rects((a, FOOT + i, b, FOOT + i + 34), (a, TOP - i - 34, b, TOP - i))))
        p, r, t = plates[adv]; layers[g] = [(p, 0), (r, 1), (t, 2), (g, 3)] if adv else [(g, 3)]; hm[g] = (adv, hm[g][1])
    for g, c in drawn.items(): top.CharStrings.charStringsIndex[top.CharStrings.charStrings[g]] = c
    # the ends: a little of the plate, its upright rule, and the wing
    mid, half = (TOP + FOOT) / 2, (TOP - FOOT) / 2; body = 270; adv = WING + body
    for name, m in (("cap.start", lambda x: x), ("cap.end", lambda x: adv - x)):
        o = lambda *q: [(m(x), mid + y * half) for x, y in q]; w = WING; e = -OVER
        shell = add(name + ".a", adv, lambda p: (poly(*o((0, -.80), (0, .80), (w, .30), (w, -.30)))(p), poly(*o((w, -1), (w, 1), (adv + OVER, 1), (adv + OVER, -1)))(p)))
        k = 1 - RULE / half; n = 1.7 * RULE
        inner = add(name + ".b", adv, lambda p: (poly(*o((RULE, -.80 + .115), (RULE, .80 - .115), (w, .30 - .09), (w, -.30 + .09)))(p), poly(*o((w + RULE, -k), (w + RULE, k), (adv + OVER, k), (adv + OVER, -k)))(p)))
        q = 1 - (RULE + GAP) / half; q2 = q - 34 / half; x = w + RULE + GAP
        thin = add(name + ".c", adv, lambda p: (poly(*o((x, -q), (x, q), (adv + OVER, q), (adv + OVER, q2), (x + 34, q2), (x + 34, -q2), (adv + OVER, -q2), (adv + OVER, -q)))(p)))
        dot = add(name + ".d", adv, lambda p: poly(*o((w * .30, 0), (w * .46, .15), (w * .62, 0), (w * .46, -.15)))(p))      # the nail
        add(name, adv, lambda p: None); layers[name] = [(shell, 1), (inner, 0), (thin, 2), (dot, 4)]
    f.setGlyphOrder(top.charset); f["maxp"].numGlyphs = len(top.charset)
    for t in ("GPOS", "GDEF"): del f[t]
    c = lambda h: tuple(x / 255 for x in rgb(h)) + (1,)
    rev = {n: i for i, n in enumerate(f.getGlyphOrder())}
    f["COLR"] = buildCOLR(layers, version=0, glyphMap=rev); f["CPAL"] = buildCPAL([[c(h) for h in colours(mode)]])
    text = [g for g in order if g != ".notdef"]; dots = "ellipsis"
    fea = "@ALL = [" + " ".join(text) + " cap.start];\n@FIRST = [" + " ".join(g for g in text if g != dots) + "];\n"
    fea += "lookup OPEN { " + "".join(f"sub {g} by cap.start {g};" for g in text if g != dots) + " } OPEN;\nlookup SHUT { " + "".join(f"sub {g} by {g} cap.end;" for g in text) + " } SHUT;\n"
    fea += "feature ccmp {\n lookup A { ignore sub @ALL @FIRST'; sub @FIRST' lookup OPEN; } A;\n lookup B { ignore sub @ALL' @ALL; sub @ALL' lookup SHUT; } B;\n} ccmp;\n"
    addOpenTypeFeaturesFromString(f, fea); fam = "Scriptorium Titulus" + mode.replace("-", " "); ps = fam.replace(" ", "")
    for r in f["name"].names:
        if r.nameID in (1, 4, 16): r.string = fam
        elif r.nameID == 6: r.string = ps + "-Regular"
        elif r.nameID == 3: r.string = ps + "-1.0"
    top.FamilyName = top.FullName = fam; cff.fontNames[0] = ps + "-Regular"; f.save(f"{out}/{ps}.otf")
if __name__ == "__main__":
    make(sys.argv[1], "", sys.argv[2])
    with open(f"{sys.argv[2]}/titulus.json", "w") as f: json.dump({m: colours(m) for m in INK}, f, indent=1); f.write("\n")

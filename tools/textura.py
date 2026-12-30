"""Scriptorium Textura: Missaali (OFL, Tommi Syrjanen) plus c-cedilla and ellipsis, under a new name as the OFL asks."""
import sys   # usage: textura.py Missaali-Regular.otf EBGaramond12-Regular.otf OUT.otf
from fontTools.ttLib import TTFont
from fontTools.pens.t2CharStringPen import T2CharStringPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.boundsPen import BoundsPen
f=TTFont(sys.argv[1]); gs=f.getGlyphSet(); cm=f.getBestCmap(); cff=f["CFF "].cff; top=cff.topDictIndex[0]
def add(name,cp,parts,adv):
    p=T2CharStringPen(adv,None)
    for g,t in parts: gs[g].draw(TransformPen(p,t))
    cs=p.getCharString(top.Private,top.GlobalSubrs); top.CharStrings.charStringsIndex.append(cs); top.CharStrings.charStrings[name]=len(top.CharStrings.charStringsIndex)-1
    if name not in top.charset: top.charset.append(name)
    f["hmtx"][name]=(adv,0)
    for t in f["cmap"].tables:
        if t.isUnicode(): t.cmap[cp]=name
def bounds(g): b=BoundsPen(gs); gs[g].draw(b); return b.bounds
order=f.getGlyphOrder()
for base,cp,name in ((ord("c"),0xE7,"ccedilla"),(ord("C"),0xC7,"Ccedilla")):
    b=cm[base]; cb=bounds(b); k=bounds(cm[ord(",")]); w=k[2]-k[0]; s=.72
    add(name,cp,[(b,(1,0,0,1,0,0)),(cm[ord(",")],(s,0,0,s,(cb[0]+cb[2])/2-(k[0]+k[2])/2*s,cb[1]-k[3]*s+22))],f["hmtx"][b][0])
d=cm[ord(".")]; a=f["hmtx"][d][0]; add("ellipsis",0x2026,[(d,(1,0,0,1,i*a,0)) for i in range(3)],a*3)
# punctuation the 1480s did not need, borrowed from EB Garamond (also OFL)
g=TTFont(sys.argv[2]); ggs=g.getGlyphSet(); gcm=g.getBestCmap(); k=f["head"].unitsPerEm/g["head"].unitsPerEm*.86
for cp in [c for c in list(range(0x21,0x7f))+list(range(0xa1,0x180))+[0x2013,0x2014,0x2018,0x2019,0x201c,0x201d,0x2022,0x203a,0x2039,0x20ac] if (c not in cm or 0x30<=c<=0x39 or chr(c) in '()[]{}/\\|@#$%&*+<>=_^~`') and c in gcm]:   # its own figures are drawn as Roman numerals
    n="gara%04X"%cp; adv=round(g["hmtx"][gcm[cp]][0]*k); p=T2CharStringPen(adv,None); ggs[gcm[cp]].draw(TransformPen(p,(k,0,0,k,0,0))); cs=p.getCharString(top.Private,top.GlobalSubrs)
    top.CharStrings.charStringsIndex.append(cs); top.CharStrings.charStrings[n]=len(top.CharStrings.charStringsIndex)-1
    if n not in top.charset: top.charset.append(n)
    f["hmtx"][n]=(adv,0)
    for t in f["cmap"].tables:
        if t.isUnicode(): t.cmap[cp]=n
f.setGlyphOrder(top.charset); f["maxp"].numGlyphs=len(top.charset)
for r in f["name"].names:
    s=r.toUnicode()
    if r.nameID in(1,4,16): r.string="Scriptorium Textura"
    elif r.nameID==6: r.string="ScriptoriumTextura-Regular"
    elif r.nameID==3: r.string="ScriptoriumTextura-1.0"
del f["GSUB"]   # long s and joined letters are lovely in a missal, not in a window title
top.FamilyName=top.FullName="Scriptorium Textura"; cff.fontNames[0]="ScriptoriumTextura-Regular"
f.save(sys.argv[3])

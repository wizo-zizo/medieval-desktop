"""Reads ornament glyphs from Type 1 fonts. Needs the TeX packages initials and adforn (Debian: texlive-fonts-extra)."""
import os
from fontTools.t1Lib import T1Font
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.boundsPen import BoundsPen
D=os.environ.get('TYPE1','/usr/share/texlive/texmf-dist/fonts/type1').rstrip('/')+'/'
class F1:
    def __init__(s,p): s.f=T1Font(D+p,encoding='latin-1'); s.g=s.f.getGlyphSet(); s.names=[n for n in s.g.keys() if n not in('.notdef','space')]
    def path(s,n,x,y,w,h):
        g=s.g[n]; b=BoundsPen(None); g.draw(b)
        if not b.bounds: return ''
        x0,y0,x1,y1=b.bounds; k=min(w/(x1-x0),h/(y1-y0)); p=SVGPathPen(None,ntos=lambda v:f"{v:.2f}".rstrip('0').rstrip('.'))
        g.draw(TransformPen(p,(k,0,0,-k,x+(w-(x1-x0)*k)/2-x0*k,y+(h-(y1-y0)*k)/2+y1*k))); return p.getCommands()

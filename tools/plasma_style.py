"""The Plasma style: taskbar, notifications, pop-ups, tooltips. Only ruled lines; the colours come from the colour scheme in use, so one style serves them all."""
import json, os, shutil
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "plasma", "desktoptheme", "Scriptorium")
CSS = '<style id="current-color-scheme" type="text/css">' + "".join(f".ColorScheme-{n}{{color:{c}}}" for n, c in dict(Text="#1d1714", Background="#efe7d4", Highlight="#8e2a1e", ButtonBackground="#e6dbc2", ViewBackground="#f7f1e3").items()) + "</style>"
class Svg:
    def __init__(s): s.o, s.y = [], 0
    def box(s, i, w, h, parts=""):
        """one element, w x h; parts: (x, y, w, h, colour, opacity)"""
        g = f'<rect width="{w}" height="{h}" fill="#000" fill-opacity="0"/>' + "".join(f'<rect x="{a:g}" y="{b:g}" width="{c:g}" height="{d:g}" class="ColorScheme-{k}" fill="currentColor" fill-opacity="{q}"/>' for a, b, c, d, k, q in parts)
        s.o.append(f'<g id="{i}" transform="translate(0 {s.y})">{g}</g>'); s.y += h + 3
    def frame(s, pre, fill, lines, m, size=6, edge=None):
        """nine pieces. fill: (colour, opacity) or None; lines: (inset, thickness, colour, opacity); edge: a thicker line on the lower side"""
        n, L = size, 32
        for i, (cx, cy) in {"topleft": (0, 0), "top": (1, 0), "topright": (2, 0), "left": (0, 1), "center": (1, 1), "right": (2, 1), "bottomleft": (0, 2), "bottom": (1, 2), "bottomright": (2, 2)}.items():
            w, h = L if cx == 1 else n, L if cy == 1 else n; p = [(0, 0, w, h, *fill)] if fill else []
            for d, t, k, q in lines:
                a = 0 if cx != 0 else d; b = w if cx != 2 else w - d; c = 0 if cy != 0 else d; e = h if cy != 2 else h - d
                if cy == 0: p.append((a, d, b - a, t, k, q))
                if cy == 2: p.append((a, h - d - t, b - a, t, k, q))
                if cx == 0: p.append((d, c + (t if cy == 0 else 0), t, e - c - (t if cy != 1 else 0), k, q))
                if cx == 2: p.append((w - d - t, c + (t if cy == 0 else 0), t, e - c - (t if cy != 1 else 0), k, q))
            if edge and cy == 2: p.append((0, h - edge[0], w, edge[0], *edge[1:]))
            s.box(pre + i, w, h, p)
        for side in ("top", "bottom"): s.box(f"{pre}hint-{side}-margin", 4, m, [(0, 0, 4, m, "Text", 0)])
        for side in ("left", "right"): s.box(f"{pre}hint-{side}-margin", m, 4, [(0, 0, m, 4, "Text", 0)])
    def save(s, *paths):
        t = f'<svg xmlns="http://www.w3.org/2000/svg" width="64" height="{s.y}" viewBox="0 0 64 {s.y}">{CSS}{"".join(s.o)}</svg>'
        for p in paths: os.makedirs(os.path.dirname(f"{OUT}/{p}"), exist_ok=True); open(f"{OUT}/{p}.svg", "w").write(t)
shutil.rmtree(OUT, ignore_errors=True); rule = [(0, 1, "Text", .8), (3, 1, "Text", .4)]
every = lambda p: [p] + [f"{v}/{p}" for v in ("solid", "opaque", "translucent")]
s = Svg(); s.frame("", ("Background", 1), rule, 9); s.frame("mask-", ("Background", 1), [], 9); s.save(*every("dialogs/background"))
s = Svg(); s.frame("", ("Background", 1), rule, 8); s.frame("mask-", ("Background", 1), [], 8); s.save(*every("widgets/tooltip"))
s = Svg(); s.frame("", ("Background", 1), rule, 10); s.save(*every("widgets/background"), "widgets/translucentbackground")
s = Svg(); s.frame("", ("Background", 1), rule, 5)
for side in ("top", "bottom", "left", "right"): s.box(f"thick-hint-{side}-margin", 8, 8)
s.box("thick-center", 8, 8, [(0, 0, 8, 8, "Background", 1)]); s.frame("mask-", ("Background", 1), [], 5); s.save(*every("widgets/panel-background"))
s = Svg()
for st, fill, line in (("normal", None, None), ("minimized", None, None), ("hover", ("Text", .08), None), ("focus", ("Text", .1), (2, "Highlight", 1)), ("attention", ("Highlight", .22), (2, "Highlight", 1)), ("progress", ("Highlight", .3), None)): s.frame(st + "-", fill or ("Text", 0), [], 4, 4, line)
for side in ("top", "bottom", "left", "right"): s.box(f"group-expander-{side}", 8, 8, [(1, 3.5, 2, 2, "Text", .8), (5, 3.5, 2, 2, "Text", .8)])
s.save("widgets/tasks")
s = Svg()
for st, f, l in (("normal", ("Text", 0), []), ("hover", ("Text", .08), [(0, 1, "Highlight", .8)]), ("selected", ("Highlight", .16), []), ("selected+hover", ("Highlight", .22), [(0, 1, "Highlight", .9)])): s.frame(st + "-", f, l, 4, 4)
s.save("widgets/viewitem")
s = Svg()
for st, f, l in (("normal", ("ButtonBackground", 1), [(0, 1, "Text", .55)]), ("hover", ("Text", 0), [(0, 1, "Highlight", 1)]), ("pressed", ("Highlight", .22), [(0, 1, "Highlight", 1)]), ("focus", ("Text", 0), [(0, 1, "Highlight", 1)]), ("focus-background", ("ButtonBackground", 1), [(0, 1, "Highlight", 1)]), ("shadow", ("Text", 0), []), ("toolbutton-hover", ("Text", .08), [(0, 1, "Text", .4)]), ("toolbutton-pressed", ("Highlight", .2), [(0, 1, "Highlight", .9)]), ("toolbutton-focus", ("Text", 0), [(0, 1, "Highlight", 1)])): s.frame(st + "-", f, l, 5, 4)
s.save("widgets/button")
s = Svg()
for st, f, l in (("base", ("ViewBackground", 1), [(0, 1, "Text", .55)]), ("hover", ("Text", 0), [(0, 1, "Highlight", .8)]), ("focus", ("Text", 0), [(0, 1, "Highlight", 1)]), ("focusframe", ("Text", 0), [(0, 1, "Highlight", 1)])): s.frame(st + "-", f, l, 5, 4)
s.save("widgets/lineedit")
json.dump({"KPlugin": {"Id": "Scriptorium", "Name": "Scriptorium", "Description": "Ruled paper for the panel, notifications and pop-ups", "Authors": [{"Name": "Scriptorium"}], "License": "MIT", "Version": "1.0"}, "X-Plasma-API": "5.0"}, open(f"{OUT}/metadata.json", "w"), indent=1)
open(f"{OUT}/plasmarc", "w").write("[ContrastEffect]\nenabled=false\n\n[BlurBehindEffect]\nenabled=false\n\n[AdaptiveTransparency]\nenabled=false\n")

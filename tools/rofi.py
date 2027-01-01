"""The launcher (rofi): an open book in engraved frames for each theme, its colours, and for each theme a sight of it to choose from: its wallpaper above a small page.
The small pages are the ones of bin/scriptorium-window, so the fonts must be installed, and GTKPYTHON be a Python with GTK (default: python3)."""
import importlib.machinery, importlib.util, os, subprocess, sys, tempfile
from PIL import Image
from borders import quant
from palette import P
from plates import ROOT, panel
from render import render
CARDS = """import cairo, importlib.machinery, importlib.util, sys
l = importlib.machinery.SourceFileLoader("window", sys.argv[1]); w = importlib.util.module_from_spec(importlib.util.spec_from_loader("window", l)); l.exec_module(w)
class Area: get_allocated_width = staticmethod(lambda: 212); get_allocated_height = staticmethod(lambda: 112)
for n in sys.argv[3:]:
    s = cairo.ImageSurface(cairo.FORMAT_RGB24, 636, 336); c = cairo.Context(s); c.scale(3, 3); hue, _, d = n.partition("-"); w.Window.card(None, Area, c, f"{hue} {d or 'light'}"); s.write_to_png(f"{sys.argv[2]}/card-{n}.png")
"""
T = tempfile.mkdtemp(); W, H = 500, 620      # one page
render([(*panel(n, W, H, b=24), 1.5, f"{T}/{n}.png") for n in P])
os.makedirs(f"{T}/scriptorium"); os.symlink(os.path.abspath(f"{ROOT}/plasma/plates"), f"{T}/scriptorium/plates"); sys.dont_write_bytecode = True
subprocess.run([os.environ.get("GTKPYTHON", "python3"), "-B", "-c", CARDS, f"{ROOT}/bin/scriptorium-window", T, *P], check=True, env={**os.environ, "XDG_DATA_HOME": T})
l = importlib.machinery.SourceFileLoader("scriptorium", f"{ROOT}/bin/scriptorium"); own = importlib.util.module_from_spec(importlib.util.spec_from_loader("scriptorium", l)); l.exec_module(own)
for n, p in P.items():
    a = Image.open(f"{T}/{n}.png").convert("RGB"); b = Image.new("RGB", (a.width * 2, a.height)); b.paste(a, (0, 0)); b.paste(a, (a.width, 0))
    with open(f"{ROOT}/rofi/{n}.png", "wb") as f: f.write(quant(b, 16))
    hue, _, d = n.partition("-"); w = Image.open(f"{ROOT}/wallpapers/small/{own.OWN[hue][bool(d)]}.jpg").convert("RGB"); c = Image.open(f"{T}/card-{n}.png").convert("RGB"); b = Image.new("RGB", (636, 358 + 12 + 336), p["page"])
    b.paste(w.resize((636, 358), Image.LANCZOS), (0, 0)); b.paste(c, (0, 370)); b.save(f"{ROOT}/rofi/card-{n}.jpg", quality=84)
    with open(f"{ROOT}/rofi/{n}.rasi", "w") as f: f.write("* {\n" + "".join(f"    {k}: {p[k]};\n" for k in ("page", "tint", "field", "ink", "dim", "accent", "on", "rule", "thin")) + "}\n")

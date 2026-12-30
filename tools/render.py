"""Draws SVG strings to PNG with headless Chrome or Chromium. Needs: pip install playwright pillow"""
import math, os, shutil
CHROME = os.environ.get("CHROME") or next(filter(None, map(shutil.which, ("google-chrome", "chromium", "chromium-browser", "google-chrome-stable"))), None)
f = lambda v: f"{v:.2f}".rstrip("0").rstrip(".")

def render(jobs):
    """jobs: (svg string, w, h, scale, outfile)"""
    from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
        b = p.chromium.launch(executable_path=CHROME, args=["--no-sandbox", "--force-color-profile=srgb"])
        for s, w, h, sc, out in jobs:
            os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
            c = b.new_context(viewport=dict(width=int(math.ceil(w)), height=int(math.ceil(h))), device_scale_factor=sc)
            pg = c.new_page()
            pg.set_content(f'<html><body style="margin:0;background:transparent">{s.replace("<svg ", "<svg style=display:block ", 1)}</body></html>')
            pg.evaluate("document.fonts.ready")
            pg.screenshot(path=out, omit_background=True, clip=dict(x=0, y=0, width=w, height=h))
            c.close()
        b.close()

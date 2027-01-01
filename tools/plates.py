"""Pages and frames from the same engraved plates as the window borders: for the boot menu, the lock screens and the book at login.
WOODCUT is the picture facing the boot page, sources/seventh-day-1493.jpg on the branch 'pictures'."""
import base64, io, os, re, shutil, subprocess, sys, tempfile
from PIL import Image
from borders import INK, L, R, Goudy, Orn, cut, quant, strip
from palette import P
from render import f, render
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); T = tempfile.mkdtemp()
MODE = {"vellum": "", "vellum-dark": "-Dark", "marian": "-Marian", "marian-dark": "-Marian-Dark", "lent": "-Lent", "lent-dark": "-Lent-Dark", "requiem": "-Requiem", "requiem-dark": "-Requiem-Dark"}
def plate(I, x, y, s, w): return f'<svg x="{x}" y="{y}" width="{s}" height="{s}" viewBox="4.3 4.6 91.4 90.8" preserveAspectRatio="none"><rect width="100" height="100" fill="{I["leaf"]}"/><path d="{Goudy.path(w, 0, 0, 100, 100)}" fill="{I["ground"]}"/></svg>'
def rosette(I, x, y, s): return R(x, y, s, s, I.get("dye", I["ground"])) + f'<path d="{Orn.path("nine", x + s * .1, y + s * .1, s * .8, s * .8)}" fill="{I.get("dyed", I["leaf"])}"/>'
def band(I, x, y, w, h, k):
    """a run of foliage, k times the size it has on a window, w long and h high, cut to end on a joint"""
    n = max(1, round(w / (L * k))); q = w / (n * L); st = strip(I, 20)
    return f'<svg x="{x}" y="{y}" width="{f(w)}" height="{h}" viewBox="0 0 {n * L} 20" preserveAspectRatio="none">' + "".join(f'<g transform="translate({i * L} 20) rotate(-90)">{st}</g>' for i in range(n)) + "</svg>"
def column(I, x, y, w, h, k):
    n = max(1, round(h / (L * k))); st = strip(I, 20)
    return f'<svg x="{x}" y="{y}" width="{w}" height="{f(h)}" viewBox="0 0 20 {n * L}" preserveAspectRatio="none">' + "".join(f'<g transform="translate(0 {i * L})">{st}</g>' for i in range(n)) + "</svg>"
def frame(I, x, y, w, h, b, tight=False):
    """an engraved border b wide round a page, with a rule on both sides of it"""
    k = b / 20; o = R(x, y, w, h, I["ink"]) + R(x + 2, y + 2, w - 4, h - 4, I["leaf"])
    e = 2.5 if tight else 5; a, c, d = x + e, y + e, b
    o += band(I, a + d, c, w - 2 * e - 2 * d, d, k) + band(I, a + d, y + h - e - d, w - 2 * e - 2 * d, d, k) + column(I, a, c + d, d, h - 2 * e - 2 * d, k) + column(I, x + w - e - d, c + d, d, h - 2 * e - 2 * d, k)
    for X in (a, x + w - e - d):
        for Y in (c, y + h - e - d): o += rosette(I, X, Y, d)
    m = d + 5 if tight else 5 + d + 3; o += R(x + m - 1.5, y + m - 1.5, w - 2 * m + 3, h - 2 * m + 3, I["ink"]) + R(x + m + 1, y + m + 1, w - 2 * m - 2, h - 2 * m - 2, I["page"])
    return o, m
GENESIS = "creavit Deus cælum et terram. Terra autem erat inanis et vacua, et tenebræ erant super faciem abyssi: et Spiritus Dei ferebatur super aquas. Dixitque Deus: Fiat lux. Et facta est lux. Et vidit Deus lucem quod esset bona: et divisit lucem a tenebris. Appellavitque lucem Diem, et tenebras Noctem: factumque est vespere et mane, dies unus. Dixit quoque Deus: Fiat firmamentum in medio aquarum: et dividat aquas ab aquis. Et fecit Deus firmamentum, divisitque aquas, quæ erant sub firmamento, ab his, quæ erant super firmamentum. Et factum est ita. Vocavitque Deus firmamentum, Cælum: et factum est vespere et mane, dies secundus. Dixit vero Deus: Congregentur aquæ, quæ sub cælo sunt, in locum unum: et appareat arida. Et factum est ita. Et vocavit Deus aridam Terram, congregationesque aquarum appellavit Maria. Et vidit Deus quod esset bonum."
def grub(n, W, H=1600):
    """the left page of the boot menu; GRUB itself writes the entries into the box, whose place is in boot/theme.txt.in"""
    I, p = INK[MODE[n]][0], P[n]; o, m = frame(I, 0, 0, W, H, 74); g = m + 34; w = W - 2 * g; s = 330
    o += f'<text x="{W / 2}" y="{g + 34}" text-anchor="middle" font-family="Scriptorium Textura" font-size="42" fill="{p["accent"]}">Incipit liber Genesis</text>'
    n_ = [0]      # the rubricator's work: capitals in the second ink and in blue or gold by turns
    def cap(m): n_[0] += 1; return f'{m[1]}<span style="color:{p["accent"] if n_[0] % 2 else p["ansi"][3 if "marian" in n else 1 if "lent" in n else 4]}">{m[2]}</span>'
    gen = re.sub(r"((?:^|[.:] ))([A-Z])", cap, GENESIS)
    y = g + 62; o += R(g, y, s, s, I["ink"]) + plate(I, g + 3, y + 3, s - 6, "I")
    css = f'font-family:Scriptorium Textura;color:{p["ink"]};text-align:justify;hyphens:none'
    o += f'<foreignObject x="{g}" y="{y - 10}" width="{w}" height="536"><div xmlns="http://www.w3.org/1999/xhtml" style="{css};font-size:37px;line-height:48px;height:528px;overflow:hidden"><div style="float:left;width:{s + 22}px;height:{s + 14}px"></div><span style="font-size:84px;line-height:96px">n principio</span> {gen}</div></foreignObject>'
    y = 780; o += band(I, g, y - 58, w, 40, 2) + R(g, y - 62, w, 2, I["ink"]) + R(g, y - 16, w, 2, I["ink"])      # the box for the entries: 48 % to 86 % of the height
    o += R(g, y, w, 604, I["ink"]) + R(g + 2, y + 2, w - 4, 600, p["field"]) + R(g + 8, y + 8, w - 16, 588, p["thin"]) + R(g + 9.5, y + 9.5, w - 19, 585, p["field"])
    o += band(I, g, H - g - 50, w, 40, 2) + R(g, H - g - 54, w, 2, I["ink"]) + R(g, H - g - 8, w, 2, I["ink"])
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}">{o}</svg>', W, H
def panel(n, w=760, h=520, ground=False, b=34):
    I = INK[MODE[n]][0]; o, m = frame(I, 0, 0, w, h, b)
    if ground: o += R(m + 1, m + 1, w - 2 * m - 2, h - 2 * m - 2, I["ground"])
    o += f'<rect x="{m + 9}" y="{m + 9}" width="{w - 2 * m - 18}" height="{h - 2 * m - 18}" fill="none" stroke="{I["leaf"] if ground else P[n]["thin"]}" stroke-width="1.2"/>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}">{o}</svg>', w, h
def main():
    j = []; out = []
    def job(s, w, h, k, path, colours): j.append((s, w, h, k, f"{T}/{len(j)}.png")); out.append((path, colours))
    for n in P:
        I = INK[MODE[n]][0]; S = lambda w, h, b: (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}">{b}</svg>', w, h)
        for a, W in (("16x9", round(1600 * 16 / 9 - 1275)), ("16x10", 2560 - 1275)): job(*grub(n, W), 1, f"!boot/pages/{n}-{a}.png", 0)
        d = "plasma/plates"
        job(*S(20, L, strip(I, 20)), 4, f"{d}/{n}-column.png", 12); job(*S(L, 20, f'<g transform="translate(0 20) rotate(-90)">{strip(I, 20)}</g>'), 4, f"{d}/{n}-band.png", 12); job(*S(20, 20, rosette(I, 0, 0, 20)), 6, f"{d}/{n}-rosette.png", 16)
        job(*panel(n), 2, f"borders/cinnamon-apps/{n}-panel.png", 16); job(*panel(n, 760, 420, True), 2, f"borders/cinnamon-apps/{n}-dial.png", 16)
        job(*panel(n, 560, 128, b=15), 2, f"borders/cinnamon-apps/{n}-notice.png", 16)
        job(*panel(n), 1, f"borders/cinnamon-apps/{n}-shell-panel.png", 16)
        for on in (0, 1):      # the toggles in Cinnamon's menus: a leaf that slides from one side to the other, with a cross on it when it is on
            q = P[n]; x = 22 if on else 2; c = q["on"] if on else q["ink"]; m = x + 8
            open(f"{ROOT}/borders/cinnamon-apps/{n}-toggle-{'on' if on else 'off'}.svg", "w").write(f'<svg xmlns="http://www.w3.org/2000/svg" width="40" height="18"><rect x=".5" y=".5" width="39" height="17" fill="{q["accent"] if on else q["tint"]}" stroke="{q["accent"] if on else q["thin"]}"/><rect x="{x}" y="2" width="16" height="14" fill="{c}"/>' + (f'<path d="M{m - .8} 4.500h1.600v2.500h2.700v1.600h-2.700V13.500h-1.600V8.600h-2.700V7h2.700z" fill="{q["accent"]}"/>' if on else "") + "</svg>")
        p = P[n]; job(*S(2 * L * .6, 200, R(0, 0, 2 * L * .6, 200, p["page"]) + band(I, 0, 1, 2 * L * .6, 12, .6) + R(0, 0, 2 * L * .6, 1, I["ink"]) + R(0, 13, 2 * L * .6, 1, I["ink"])), 1, f"borders/cinnamon-apps/{n}-panel-bar.png", 16)
        for q, bb in (("frame", 11), ("bar", 5)):      # nine-piece masters for the Plasma style; the runs of foliage repeat
            LL = round(L * bb / 20); N_ = LL + 2 * (bb + 5); b_, m_ = frame(I, 0, 0, N_, N_, bb, True)
            if q == "frame": b_ += R(0, 0, N_, bb + 5, I["leaf"]) + R(0, 0, N_, 2, I["ink"]) + R(0, 0, 2, bb + 5, I["ink"]) + R(N_ - 2, 0, 2, bb + 5, I["ink"]) + column(I, 2.5, 4, bb, bb + 1, bb / 20) + column(I, N_ - 2.5 - bb, 4, bb, bb + 1, bb / 20) + R(m_ - 1.5, 4, N_ - 2 * m_ + 3, bb + 1, I["ink"]) + R(m_, 5.5, N_ - 2 * m_, bb, I["page"])
            job(*S(LL + 2 * (bb + 5), LL + 2 * (bb + 5), b_), 4, f"@{n}-{q}", 0)
    render(j)
    # the Plasma styles: the ruled one from plasma_style.py, with engraved frames in the colours of each theme
    DT = f"{ROOT}/plasma/desktoptheme"; NAME = {"vellum": "Scriptorium", "vellum-dark": "Scriptorium-Dark", "marian": "Scriptorium-Marian", "marian-dark": "Scriptorium-Marian-Dark", "lent": "Scriptorium-Lent", "lent-dark": "Scriptorium-Lent-Dark", "requiem": "Scriptorium-Requiem", "requiem-dark": "Scriptorium-Requiem-Dark"}
    def engraved(src, bb, m, bg, thick=None):
        im = Image.open(src).convert("RGB"); k = 4; s = bb + 5; LL = im.width / k - 2 * s; xs = [0, s, s + LL, 2 * s + LL]; o = []; y = 0
        for r, row in enumerate((("topleft", "top", "topright"), ("left", None, "right"), ("bottomleft", "bottom", "bottomright"))):
            for c, i in enumerate(row):
                if not i: continue
                w, h = xs[c + 1] - xs[c], xs[r + 1] - xs[r]; b = io.BytesIO(); g = im.crop([round(v * k) for v in (xs[c], xs[r], xs[c + 1], xs[r + 1])]).resize((round(w * 2), round(h * 2)), Image.LANCZOS); u = base64.b64encode(quant(g, 14)).decode()
                o.append(f'<image id="{i}" x="0" y="{y}" width="{f(w)}" height="{f(h)}" xlink:href="data:image/png;base64,{u}"/>'); o.append(f'<rect id="mask-{i}" x="{LL + 60}" y="{y}" width="{f(w)}" height="{f(h)}" fill="#000"/>'); y += h + 3
        o.append(f'<rect id="center" x="0" y="{y}" width="32" height="32" fill="{bg}"/><rect id="mask-center" x="{LL + 60}" y="{y}" width="32" height="32" fill="#000"/>'); y += 36
        for pre, v in (("", m),) + ((("thick-", thick),) if thick else ()):
            for side, v in (("top", v if bb < 9 else 9), ("bottom", v), ("left", v), ("right", v)): o.append(f'<rect id="{pre}hint-{side}-margin" x="0" y="{y}" width="{v}" height="{v}" fill="#000" fill-opacity="0"/>'); y += v + 3
        if thick: o.append(f'<rect id="thick-center" x="0" y="{y}" width="8" height="8" fill="{bg}"/>'); y += 11
        return f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{f(2 * LL + 120)}" height="{f(y)}" viewBox="0 0 {f(2 * LL + 120)} {f(y)}">{"".join(o)}</svg>'
    base = tempfile.mkdtemp(); shutil.copytree(f"{DT}/Scriptorium", f"{base}/s")
    for n in P:
        t = f"{DT}/{NAME[n]}"; shutil.rmtree(t, ignore_errors=True); shutil.copytree(f"{base}/s", t); src = {q: f"{T}/{[p for p, _ in out].index(f'@{n}-{q}')}.png" for q in ("frame", "bar")}
        for path, q, bb, m, th in (("dialogs/background", "frame", 11, 18, None), ("widgets/background", "frame", 11, 18, None), ("widgets/panel-background", "bar", 5, 9, 10)):
            s = engraved(src[q], bb, m, P[n]["page"], th)
            for v in ("", "solid/", "opaque/", "translucent/"): open(f"{t}/{v}{path}.svg", "w").write(s)
        m = open(f"{t}/metadata.json").read(); open(f"{t}/metadata.json", "w").write(re.sub(r'"Id": "[^"]*", "Name": "[^"]*"|"Id": "[^"]*",\s*"Name": "[^"]*"', f'"Id": "{NAME[n]}", "Name": "{NAME[n].replace("-", " ")}"', m))
    for i, (p, c) in enumerate(out):
        if p[0] == "@": continue
        if p[0] == "!":      # the left half of the open book; the woodcut that faces it and the shadow in the gutter are the same for all
            q = Image.open(f"{T}/{i}.png").convert("RGB"); os.makedirs(f"{ROOT}/boot/pages", exist_ok=True); q = Image.open(io.BytesIO(quant(q.resize((round(q.width * .75), 1200), Image.LANCZOS), 16))); q.putpalette((q.getpalette() + [0] * 768)[:768]); q.save(f"{ROOT}/{p[1:]}", bits=8, compress_level=9); continue      # eight bits a pixel: GRUB shows nothing at all when given fewer
        os.makedirs(os.path.dirname(f"{ROOT}/{p}"), exist_ok=True); open(f"{ROOT}/{p}", "wb").write(quant(Image.open(f"{T}/{i}.png").convert("RGB"), c))
    a = Image.open(os.environ["WOODCUT"]).convert("RGB"); a.resize((956, 1200), Image.LANCZOS).save(f"{ROOT}/boot/pages/woodcut.jpg", quality=80, progressive=False, optimize=True)
    g = Image.new("RGBA", (104, 8), "#120d0a"); g.putalpha(Image.frombytes("L", (104, 1), bytes(round(90 * (1 - abs(x - 51.5) / 52)) for x in range(104))).resize((104, 8))); g.save(f"{ROOT}/boot/pages/gutter.png")
if __name__ == "__main__": main()

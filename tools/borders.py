"""Incunabula window frames. Foliage is cut from Goudy's engraved initials (1918), not redrawn."""
import base64, io, json, tempfile, os, re, shutil, subprocess, sys, math
from PIL import Image
try: import oxipng      # pip install pyoxipng; the files come out a little smaller
except ImportError: oxipng = None
from type1 import F1
from render import render, f
Goudy = F1("public/initials/GoudyIn.pfb"); Orn = F1("arkandis/adforn/OrnementsADF.pfb")
ON = dict(ink="#1d1714", bar="#e6dbc2", page="#efe7d4", ground="#1d1714", leaf="#efe7d4", mark="#1d1714", rub="#8e2a1e", title="#1d1714")
OFF = dict(ink="#9a8d76", bar="#e3dac6", page="#e9e1cf", ground="#a99c84", leaf="#ebe3d1", mark="#9a8d76", rub="#9a8d76", title="#8a7e68")
# the same plates printed in bone on black
DARK_ON = dict(ink="#b5a582", bar="#26201b", page="#1b1714", ground="#15110e", leaf="#a8976f", mark="#e6dac2", rub="#c8604c", title="#e6dac2")
DARK_OFF = dict(ink="#51483b", bar="#1f1a16", page="#1b1714", ground="#15110e", leaf="#4a4236", mark="#7d725f", rub="#7d725f", title="#8d816c")
# Marian: lapis on white with gold corners, and gold on midnight blue
MARIAN_ON = dict(ink="#1d3a7a", bar="#dbe4f1", page="#eef2f8", ground="#1d3a7a", leaf="#f1f4fa", mark="#14234a", rub="#1f4fa8", title="#14234a", dye="#ad8630", dyed="#fdf9ee")
MARIAN_OFF = dict(ink="#94a5c6", bar="#e2e9f3", page="#eef2f8", ground="#9fb0cf", leaf="#eef2f8", mark="#7f90b5", rub="#7f90b5", title="#7083a8")
MARIAN_DARK_ON = dict(ink="#c2a458", bar="#1b3369", page="#11234f", ground="#1b429b", leaf="#e3cb86", mark="#f1ead4", rub="#b08a3a", title="#f1ead4", dye="#c39a3d", dyed="#11234f")
MARIAN_DARK_OFF = dict(ink="#3f5fa6", bar="#152a59", page="#11234f", ground="#14295d", leaf="#4c69ab", mark="#8ba0d2", rub="#7383a6", title="#93a6d2")
# Lent: violet foliage on ashes, and dull violet on a dark veil
LENT_ON = dict(ink="#3f2a4a", bar="#dbd5d7", page="#e9e5e4", ground="#47304f", leaf="#ece8e8", mark="#221b27", rub="#653076", title="#221b27", dye="#653076", dyed="#f1edec")
LENT_OFF = dict(ink="#a398a8", bar="#e2ddde", page="#e9e5e4", ground="#b0a5b4", leaf="#ebe7e7", mark="#9b8fa0", rub="#9b8fa0", title="#857a8a")
LENT_DARK_ON = dict(ink="#8a7393", bar="#1f1923", page="#17131a", ground="#120f15", leaf="#8a7393", mark="#dfd8d7", rub="#8d5c9f", title="#dfd8d7", dye="#5a3568", dyed="#d9cfdc")
LENT_DARK_OFF = dict(ink="#43384a", bar="#1b161f", page="#17131a", ground="#120f15", leaf="#40354a", mark="#7e7185", rub="#7e7185", title="#918597")
# Requiem: silver foliage on black, by day on silver paper
REQUIEM_ON = dict(ink="#111315", bar="#d3d6d9", page="#e4e6e8", ground="#111315", leaf="#e4e6e8", mark="#111315", rub="#3f4a57", title="#111315", dye="#78828e", dyed="#f4f5f6")
REQUIEM_OFF = dict(ink="#9a9fa5", bar="#dcdee0", page="#e4e6e8", ground="#a7acb1", leaf="#e6e8ea", mark="#90969c", rub="#90969c", title="#7d838a")
REQUIEM_DARK_ON = dict(ink="#a3abb4", bar="#141619", page="#0d0e10", ground="#08090a", leaf="#a3abb4", mark="#dcdfe3", rub="#6d7681", title="#e6e9ec", dye="#c3cbd5", dyed="#0d0e10")
REQUIEM_DARK_OFF = dict(ink="#3d4147", bar="#101214", page="#0d0e10", ground="#08090a", leaf="#383c42", mark="#767c84", rub="#767c84", title="#868c94")
INK = {"": (ON, OFF), "-Dark": (DARK_ON, DARK_OFF), "-Marian": (MARIAN_ON, MARIAN_OFF), "-Marian-Dark": (MARIAN_DARK_ON, MARIAN_DARK_OFF), "-Lent": (LENT_ON, LENT_OFF), "-Lent-Dark": (LENT_DARK_ON, LENT_DARK_OFF), "-Requiem": (REQUIEM_ON, REQUIEM_OFF), "-Requiem-Dark": (REQUIEM_DARK_ON, REQUIEM_DARK_OFF)}
L = 270
def R(x, y, w, h, c): return f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}" fill="{c}"/>'
def cut(P, w, h, x0, x1, flip):
    """one run of foliage from the capital I, w x h, optionally mirrored top to bottom"""
    y0, y1 = .046, .954; k = 100
    t = f'translate(0 {h}) scale(1 -1) ' if flip else ''
    return (f'<g transform="{t}"><svg width="{f(w)}" height="{f(h)}" viewBox="{x0*k} {y0*k} {(x1-x0)*k} {(y1-y0)*k}" preserveAspectRatio="none">'
            f'<rect x="0" y="0" width="{k}" height="{k}" fill="{P["leaf"]}"/><path d="{Goudy.path("I",0,0,k,k)}" fill="{P["ground"]}"/></svg></g>')
def strip(P, w):
    """vertical ornament, w wide and L long, seamless"""
    o = R(0, 0, w, L, P["ground"]); y = 4.5; seg = 63
    for a, b in ((.043, .335), (.655, .957)):
        for fl in (0, 1): o += f'<g transform="translate(0 {y})">{cut(P, w, seg, a, b, fl)}</g>'; y += seg
        c = y + 4.5; o += R(0, y, w, 9, P["leaf"]) + R(0, y + 1.2, w, 6.6, P["ground"]) + f'<path d="M{w/2} {c-2.4}L{w/2+5} {c}L{w/2} {c+2.4}L{w/2-5} {c}Z" fill="{P["leaf"]}"/>'; y += 9
    return o
def rose(P, x, y, s, n="nine"): return R(x, y, s, s, P.get("dye", P["ground"])) + f'<path d="{Orn.path(n, x+s*.12, y+s*.12, s*.76, s*.76)}" fill="{P.get("dyed", P["leaf"])}"/>'
class Column: S, T, B, BAR, MAX = 24, 34, 24, 34, 34
class Plain: S, T, B, BAR, MAX = 8, 38, 8, 30, 34
def sheet(K, P):
    """master: outer frame around an L x L opening"""
    S, T, B = K.S, K.T, K.B; W, H = 2 * S + L, T + L + B; o = R(0, 0, W, H, P["bar"])
    if K is Column:
        w = 20; st = strip(P, w); o = R(0, 0, W, H, P["ink"]) + R(1, 1, W - 2, H - 2, P["leaf"])
        o += f'<g transform="translate({S} {H-2})"><g transform="scale(1 -1)"><g transform="rotate(-90) translate({-w} 0)">{st}</g></g></g>'
        for sx, X in ((1, 0), (-1, W)):
            o += f'<g transform="translate({X} 0) scale({sx} 1)"><g transform="translate(2 {T})">{st}</g>{R(2, 2, w, T-3.2, P["ground"])}{rose(P, 2, (T-w)/2, w)}{rose(P, 2, H-2-w, w)}</g>'
        o += R(S - 1, 1, L + 2, T - 1, P["bar"]) + R(S - 1, T - 1, L + 2, 1, P["ink"]) + R(S - 1, 0, 1, H - B + 1, P["ink"]) + R(W - S, 0, 1, H - B + 1, P["ink"]) + R(S - 1, H - B, L + 2, 1, P["ink"])
    else:
        ln = lambda x, y, w, h, t: R(x, y, w, t, P["ink"]) + R(x, y + h - t, w, t, P["ink"]) + R(x, y, t, h, P["ink"]) + R(x + w - t, y, t, h, P["ink"])
        o += ln(0, 0, W, H, 1) + ln(3, 3, W - 6, H - 6, .7) + R(3, T - 1, W - 6, .7, P["ink"])
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{o}</svg>', W, H
TW = round(1.5 * L)
def topbar(P):
    """the bar at the top, filled with foliage half as large again as on the sides; the title stands on it on a sign of its own (titulus.py)"""
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{TW}" height="34">{R(0, 0, TW, 34, P["ink"])}{R(0, 1, TW, 32, P["leaf"])}<g transform="translate(0 32) scale(1.5 -1.5)"><g transform="translate(0 20) rotate(-90)">{strip(P, 20)}</g></g></svg>'
def maxbar(P): return f'<svg xmlns="http://www.w3.org/2000/svg" width="{L}" height="34">{R(0,0,L,34,P["bar"])}{R(0,33,L,1,P["ink"])}</svg>'
KINDS = ["close", "maximize", "restore", "minimize", "keepabove", "keepbelow", "alldesktops", "shade", "help", "menu"]
def button(P, kind, st, plate=False):
    """plate: on a small plate of its own, for the bars filled with foliage"""
    c = 12; m = P["mark"]; g = ""; ln = lambda d: f'<path d="{d}" fill="none" stroke="{m}" stroke-width="1.15" stroke-linecap="square"/>'
    if plate: g = f'<rect x="1.500" y="1.500" width="21" height="21" fill="{P["page"]}" stroke="{P["ink"]}"/>'
    if st != "active":
        fill = P["rub"] if kind == "close" else P["ink"]; g += f'<rect x="2" y="2" width="20" height="20" fill="{fill}" opacity="{1 if st == "hover" else .75}"/>'; m = P["page"]
    d = dict(close="M7.6 7.6L16.4 16.4M16.4 7.6L7.6 16.4", maximize="M12 6.6L17.4 12L12 17.4L6.6 12Z", restore="M10.4 8.4L15 13L10.4 17.6L5.8 13ZM12.6 6.4L18.2 12", minimize="M7 12H17",
             keepabove="M7 14.6L12 9.4L17 14.6", keepbelow="M7 9.4L12 14.6L17 9.4", alldesktops="M12 6.8V17.2M6.8 12H17.2", shade="M7 8.4H17M8 15.2L12 11.4L16 15.2", menu="M7 8.4H17M7 12H17M7 15.6H17").get(kind)
    g += ln(d) if d else f'<text x="12" y="16.6" text-anchor="middle" font-family="Scriptorium Garamond" font-size="15" fill="{m}">?</text>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24">{g}</svg>'
# ------------------------------------------------------------------ output
TMP = tempfile.mkdtemp(); SS = 6
def draw(mode):
    j = []
    for n, P in zip(("on", "off"), INK[mode]):
        for K in (Column, Plain): s, w, h = sheet(K, P); j.append((s, w, h, SS, f"{TMP}/{K.__name__}_{n}.png"))
        j.append((maxbar(P), L, 34, SS, f"{TMP}/max_{n}.png"))
        for k in KINDS:
            for st in ("active", "hover", "pressed"):
                for pl in (0, 1): j.append((button(P, k, st, pl), 24, 24, SS * 2, f"{TMP}/b{pl}_{n}_{k}_{st}.png"))
        j.append((topbar(P), TW, 34, SS, f"{TMP}/top_{n}.png"))
    render(j)
# the corner rosettes in the colour of the day; black is the plate as it stands
DYES = {"": dict(white="#b98a2b", red="#a8321f", green="#3f6b4a", purple="#5f3a78", rose="#b9677c"), "-Dark": dict(white="#c79a3c", red="#a63a29", green="#466f50", purple="#694388", rose="#b9677c")}
DYES["-Marian"] = dict(DYES[""], black="#1d1a1c"); DYES["-Marian-Dark"] = dict(DYES["-Dark"], black="#050a16") 
DYES["-Lent"] = dict(DYES[""], black="#1d1a1c"); DYES["-Lent-Dark"] = dict(DYES["-Dark"], black="#0a080c")      # their corners have a colour of their own, so black needs a plate too
DYES["-Requiem"] = dict(DYES[""], black="#111315"); DYES["-Requiem-Dark"] = dict(DYES["-Dark"], black="#08090a")
def dyes(root, name, K, G, k, mode):
    """only the four corners change, so they are kept as patches: {colour: {file or element: png}}"""
    ON = INK[mode][0]; out = {}; jobs = []
    for c, h in DYES[mode].items():
        P = dict(ON, dye=h, dyed="#15110e" if c == "white" else "#f3ead6")
        for q in {K, G}: s, w, hh = sheet(q, P); jobs.append((s, w, hh, SS, f"{TMP}/dye_{c}_{q.__name__}.png"))
    render(jobs)
    for c in DYES[mode]:
        o = out[c] = {"kde": {}, "gtk": {}}
        for q, t in ((K, "kde"), (G, "gtk")):
            im = Image.open(f"{TMP}/dye_{c}_{q.__name__}.png").convert("RGB")
            for p, b in cuts(q).items():
                if p not in ("topleft", "topright", "bottomleft", "bottomright"): continue
                w, h = round((b[2] - b[0]) * k), round((b[3] - b[1]) * k)
                if t == "kde": o[t][f"decoration-{p}"] = base64.b64encode(quant(crop(im, b, w * 2, h * 2))).decode()
                else:
                    for x in (1, 2): o[t][f"on-{p}{'@2' if x == 2 else ''}.png"] = base64.b64encode(quant(crop(im, b, w * x, h * x))).decode()
    os.makedirs(root, exist_ok=True); json.dump(out, open(f"{root}/{name}.json", "w"), separators=(",", ":"))
def quant(im, colors=24):
    b = io.BytesIO(); im.save(b, "PNG"); o = subprocess.run(["pngquant", "--speed", "1", "--strip", str(colors), "-"], input=b.getvalue(), capture_output=True, check=True).stdout
    return oxipng.optimize_from_memory(o, level=4) if oxipng else o
uri = lambda im, c=24: "data:image/png;base64," + base64.b64encode(quant(im, c)).decode()
def cuts(K):
    xs, ys = [0, K.S, K.S + L, 2 * K.S + L], [0, K.T, K.T + L, K.T + L + K.B]; n = [["topleft", "top", "topright"], ["left", None, "right"], ["bottomleft", "bottom", "bottomright"]]
    return {n[r][c]: (xs[c], ys[r], xs[c + 1], ys[r + 1]) for r in range(3) for c in range(3) if n[r][c]}
def crop(im, b, w, h): return im.crop([round(v * SS) for v in b]).resize((w, h), Image.LANCZOS)
HEAD = '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" '
def kde(root, name, title, K, k, mode):
    ON, OFF = INK[mode]; rgb = lambda h: ",".join(str(int(h[i:i + 2], 16)) for i in (1, 3, 5))
    d = f"{root}/{name}"; os.makedirs(d); e, y = [], 0
    def put(i, im, w, h):
        nonlocal y; e.append(f'<image id="{i}" x="0" y="{y}" width="{w}" height="{h}" xlink:href="{uri(im)}"/>'); y += h + 4
    for st, n in (("decoration", "on"), ("decoration-inactive", "off")):
        sh = Image.open(f"{TMP}/{K.__name__}_{n}.png").convert("RGB")
        for p, b in cuts(K).items():
            w, h = round((b[2] - b[0]) * k), round((b[3] - b[1]) * k)
            if p == "top" and K is Column: w = round(TW * k); put(f"{st}-{p}", Image.open(f"{TMP}/top_{n}.png").convert("RGB").resize((w * 2, h * 2), Image.LANCZOS), w, h)
            else: put(f"{st}-{p}", crop(sh, b, w * 2, h * 2), w, h)
        e.append(f'<rect id="{st}-center" x="0" y="{y}" width="32" height="32" fill="{ON["page"]}"/>'); y += 36
    for st, n in (("decoration-maximized", "on"), ("decoration-maximized-inactive", "off")):
        w, h = 32, round(34 * k)
        if K is Column: w = round(TW * k); put(f"{st}-center", Image.open(f"{TMP}/top_{n}.png").convert("RGB").resize((w * 2, h * 2), Image.LANCZOS), w, h)
        else: put(f"{st}-center", Image.open(f"{TMP}/max_{n}.png").convert("RGB").crop((0, 0, 32 * SS, 34 * SS)).resize((64, h * 2), Image.LANCZOS), w, h)
        e.append(f'<rect id="{st}-hint-tile-center" x="0" y="{y}" width="4" height="4"/>'); y += 8
    e.append(f'<rect id="hint-tile-center" x="0" y="{y}" width="4" height="4"/>')
    open(f"{d}/decoration.svg", "w").write(f'{HEAD}width="410" height="{y+8}" viewBox="0 0 410 {y+8}">' + "".join(e) + "</svg>")
    b = round(24 * k); P = {"on": ON, "off": OFF}
    for kd in KINDS:
        g = "".join(f'<g id="{i}-center" transform="translate({x*28} 0)"><rect width="24" height="24" fill="#000" fill-opacity="0"/>{button(P[n], kd, st, K is Column).split(">",1)[1].rsplit("</svg>",1)[0]}</g>'
                    for x, (i, n, st) in enumerate((("active", "on", "active"), ("hover", "on", "hover"), ("pressed", "on", "pressed"), ("inactive", "off", "active"), ("hover-inactive", "off", "hover"), ("pressed-inactive", "off", "pressed"))))
        open(f"{d}/{kd}.svg", "w").write(f'{HEAD}width="168" height="24" viewBox="0 0 168 24">{g}</svg>')
    S, T, B, bar, mx = (round(v * k) for v in (K.S, K.T, K.B, K.BAR, 34)); et = T - bar + (bar - b) // 2; eb = T - b - et
    open(f"{d}/{name}rc", "w").write(f"""[General]
ActiveTextColor={rgb(ON["title"])},255
InactiveTextColor={rgb(OFF["title"])},255
UseTextShadow=false
TitleAlignment=Center
TitleVerticalAlignment=Center
Animation=120
Shadow=true

[Layout]
BorderLeft={S}
BorderRight={S}
BorderBottom={B}
TitleEdgeTop={et}
TitleEdgeBottom={eb}
TitleEdgeLeft={S+8}
TitleEdgeRight={S+5}
TitleEdgeTopMaximized={(mx-b)//2}
TitleEdgeBottomMaximized={mx-b-(mx-b)//2}
TitleEdgeLeftMaximized=6
TitleEdgeRightMaximized=6
TitleBorderLeft=10
TitleBorderRight=10
TitleHeight={b}
ButtonWidth={b}
ButtonHeight={b}
ButtonSpacing=0
ExplicitButtonSpacer=8
PaddingLeft=0
PaddingRight=0
PaddingTop=0
PaddingBottom=0
""")
    open(f"{d}/metadata.desktop", "w").write(f"[Desktop Entry]\nName={title}\nComment=Window borders after early printed books\nType=Service\nX-KDE-PluginInfo-Name={name}\nX-KDE-PluginInfo-Version=1.0\nX-KDE-PluginInfo-License=MIT\n")
def cin(root, name, K, k, mode):
    ON, OFF = INK[mode]
    d = f"{root}/{name}/gtk-3.0"; a = f"{d}/assets"; os.makedirs(a); b = round(24 * k); S, T, B, bar, mx = (round(v * k) for v in (K.S, K.T, K.B, K.BAR, 34)); sv = lambda p, im: open(p, "wb").write(quant(im))
    for n in ("on", "off"):
        sh = Image.open(f"{TMP}/{K.__name__}_{n}.png").convert("RGB")
        for p, bx in cuts(K).items():
            w, h = round((bx[2] - bx[0]) * k), round((bx[3] - bx[1]) * k)
            for q in (1, 2):
                if p == "top" and K is Column: sv(f"{a}/{n}-top{'@2' if q == 2 else ''}.png", Image.open(f"{TMP}/top_{n}.png").convert("RGB").resize((round(TW * k) * q, h * q), Image.LANCZOS))
                else: sv(f"{a}/{n}-{p}{'@2' if q == 2 else ''}.png", crop(sh, bx, w * q, h * q))
        for kd in ("close", "maximize", "restore", "minimize", "menu"):
            for st in ("active", "hover"):
                im = Image.open(f"{TMP}/b{int(K is Column)}_{n}_{kd}_{st}.png").convert("RGBA")
                for q in (1, 2): sv(f"{a}/{n}-{kd}{'-hover' if st == 'hover' else ''}{'@2' if q == 2 else ''}.png", im.resize((b * q, b * q), Image.LANCZOS))
    u = lambda x: f'-gtk-scaled(url("assets/{x}.png"), url("assets/{x}@2.png"))'; W = "window.background.ssd"; D = f"{W} decoration"; TB = f"{D} headerbar.titlebar.default-decoration"
    want = T - bar + (bar - b) // 2                      # where the buttons should sit
    top = min(T - b, want + math.ceil(B / 2)); off = want - (top - B // 2)
    css = "/* Scriptorium window borders for Cinnamon 5.4 and later. Muffin draws frames from these GTK3 nodes. */\n"
    for bd, n, P in (("", "on", ON), (":backdrop", "off", OFF)):
        css += f"""{D}{bd} {{ margin: 0; border: none; border-radius: 0; box-shadow: none; padding: 0 {S}px {B}px; background-color: {P['bar']};
  background-image: {', '.join(u(n+'-'+p) for p in ('bottomleft','bottomright','bottom','left','right'))};
  background-repeat: no-repeat, no-repeat, repeat-x, repeat-y, repeat-y; background-position: left bottom, right bottom, {S}px 100%, 0 {T}px, 100% {T}px; background-origin: border-box; background-clip: border-box; }}
{TB}{bd} {{ margin: 0; border: none; border-radius: 0; box-shadow: none; padding: {top}px 4px {T-top-b}px; min-height: {b}px; background-color: {P['bar']};
  background-image: {', '.join(u(n+'-'+p) for p in ('topleft','topright','top'))}; background-repeat: no-repeat, no-repeat, repeat-x; background-position: left top, right top, {S}px 0; background-size: auto; background-origin: border-box; background-clip: border-box; }}
{W}.maximized decoration{bd} {{ padding: 0; background-image: none; }}
{W}.maximized decoration headerbar.titlebar.default-decoration{bd} {{ padding: {(mx-b)//2}px 6px {mx-b-(mx-b)//2}px; {f"background-image: {u(n+'-top')}; background-repeat: repeat-x; background-position: 0 0;" if K is Column else f"background-image: none; box-shadow: inset 0 -1px {P['ink']};"} }}
{TB} label.title{bd} {{ margin: -9px 0; padding: 0; color: {P['title']}; opacity: 1; text-shadow: none; }}
{TB} button.titlebutton{bd} {{ margin: 0; padding: 0; border: none; border-radius: 0; box-shadow: none; outline: none; opacity: 1; min-width: {b}px; min-height: {b}px; color: transparent; -gtk-icon-shadow: none; }}
{TB} button.titlebutton image{bd} {{ margin: 0; padding: 0; border: none; min-width: 0; min-height: 0; color: transparent; -gtk-icon-shadow: none; box-shadow: none; background: none; }}
"""
        for c in ("", "close", "minimize", "maximize"):
            for st in ("", ":hover", ":active"):
                css += f"{TB} button.titlebutton{'.'+c if c else ''}{st}{bd} {{ border: none; box-shadow: none; color: transparent; background: transparent {u(n+'-'+(c or 'menu')+('-hover' if st else ''))} 50% {off}px / auto no-repeat; }}\n"
        for c in ("", "close", "minimize", "maximize"):
            for st in ("", ":hover", ":active"): css += f"{W}.maximized decoration headerbar.titlebar.default-decoration button.titlebutton{'.'+c if c else ''}{st}{bd} {{ background-position: 50% 50%;{' background-image: '+u(n+'-restore'+('-hover' if st else ''))+';' if c == 'maximize' else ''} }}\n"
    open(f"{d}/scriptorium.css", "w").write(css)
if __name__ == "__main__":
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "borders")
    for d in ("kde", "cinnamon"):
        for n in os.listdir(f"{out}/{d}") if os.path.isdir(f"{out}/{d}") else []:
            if len(sys.argv) == 1 or re.sub("^Scriptorium(-Engraved(-Compact)?)?", "", n) in sys.argv[1:]: shutil.rmtree(f"{out}/{d}/{n}")
    for mode in INK:
        if len(sys.argv) > 1 and mode not in sys.argv[1:]: continue
        draw(mode)
        for n, t, K, k in (("Scriptorium", "Scriptorium", Plain, 1), ("Scriptorium-Engraved", "Scriptorium Engraved", Column, 1), ("Scriptorium-Engraved-Compact", "Scriptorium Engraved Compact", Column, 2 / 3)):
            if K is Column: dyes(out + "/dyes", n + mode, K, K, k, mode)
            kde(out + "/kde", n + mode, t + mode.replace("-", " "), K, k, mode); cin(out + "/cinnamon", n + mode, K, k, mode)

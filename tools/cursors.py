"""Quill pointer set. Barb-by-barb feather; the other shapes are plain engraved marks."""
import math, random, os, shutil, subprocess, tempfile
from math import pi, sin, cos, atan2
from PIL import Image
from render import render, f
ALIAS = {
 "left_ptr": "default arrow top_left_arrow", "pointer": "hand1 hand2 pointing_hand grab openhand e29285e634086352946a0e7090d73106 9d800788f1b08800ae810202380a0822",
 "text": "xterm ibeam", "wait": "watch", "progress": "left_ptr_watch half-busy 08e8e1c95fe2fc01f976f1e063a24ccd 3ecb610c1bf2410f44200f48c40d3599",
 "crosshair": "cross cross_reverse tcross plus cell diamond_cross color-picker", "fleur": "move all-scroll size_all grabbing closedhand dnd-move dnd-none 4498f0e0c1937ffe01fd06f973665830 9081237383d90e509aa00f00170e968f fcf21c00b30f7e3f83fe0dfd12e71cff",
 "not-allowed": "circle crossed_circle forbidden no-drop dnd-no-drop X_cursor pirate 03b6e0fcb3499374a867c041f52298f0", "help": "question_arrow whats_this left_ptr_help d9ce0ab605698f320427677b458ad60b 5c6cd98b3f3ebcb1f9c7f1c204630408",
 "copy": "dnd-copy 1081e37283d90000800003c07f3ef6bf 6407b0e94181790501fd1e167b474872 b66166c04f8c3109214a4fbd64a50fc8", "alias": "dnd-link link dnd-ask 3085a0e285430894940527032f8b26df 640fb0e74195791501fd1ed57b41487f a2a266d0498c3104214a47bd64ab0fc8",
 "ns-resize": "n-resize s-resize size_ver v_double_arrow sb_v_double_arrow top_side bottom_side row-resize split_v double_arrow 00008160000006810000408080010102 2870a09082c103050810ffdffffe0204",
 "ew-resize": "e-resize w-resize size_hor h_double_arrow sb_h_double_arrow left_side right_side col-resize split_h 028006030e0e7ebffc7f7070c0600140 14fef782d02440884392942c11205230",
 "nesw-resize": "ne-resize sw-resize size_bdiag fd_double_arrow top_right_corner bottom_left_corner fcf1c3c7cd4491d801f1e1c78f100000", "nwse-resize": "nw-resize se-resize size_fdiag bd_double_arrow top_left_corner bottom_right_corner c7088f0f3e6c8088236ef8e1e3e70000",
 "up-arrow": "up_arrow center_ptr sb_up_arrow", "down-arrow": "down_arrow sb_down_arrow", "left-arrow": "left_arrow sb_left_arrow", "right-arrow": "right_arrow sb_right_arrow", "zoom-in": "zoom_in", "zoom-out": "zoom_out"}
INK, PALE, RUB = "#1d1714", "#f6f0e2", "#8e2a1e"
def mix(a, b, t):
    A, B = ([int(h[i:i+2], 16) for i in (1, 3, 5)] for h in (a, b)); return "#%02x%02x%02x" % tuple(round(x + (y - x) * t) for x, y in zip(A, B))
def quill(px, tone="natural", seed=4):
    """unit square, nib at (.06,.95). px = final size: fewer, stouter barbs when small, so nothing turns to mush"""
    r = random.Random(seed); small = px < 40; o = ""; n = 46 if px < 30 else 70 if small else 150; W = 1.22 if small else 1.0
    def P(t): return .06 + .80 * t + .075 * sin(pi * t), .95 - .87 * t + .055 * sin(pi * t)
    def A(t): a, b = P(max(0, t - .01)), P(min(1.01, t + .01)); return atan2(b[1] - a[1], b[0] - a[0])
    def vane(t, s):
        if t < .25: return 0
        u = (t - .25) / .75; return (.175 if s > 0 else .098) * W * max(0, sin(pi * min(1, u * 1.02) ** .6)) ** .8
    def tip(t, s, k=1, j=0): x, y = P(t); a = A(t) + s * (.6 + j); w = vane(t, s) * k; return x + w * cos(a), y + w * sin(a)
    lo, mid, hi = {"natural": ("#4a3c30", "#a8977d", "#f1e9d8"), "rubric": ("#4d120c", "#9c3526", "#dfa08c")}[tone]
    edge = [tip(.25 + .75 * i / 50, 1) for i in range(51)] + [tip(.25 + .75 * i / 50, -1) for i in range(50, -1, -1)]; d = "M" + "L".join(f"{x:.4f} {y:.4f}" for x, y in edge) + "Z"
    q0, q1 = P(0), P(1); shaft = "M" + "L".join("%.4f %.4f" % P(i / 20) for i in range(21))
    rim = 1.5 / px
    o += f'<path d="{d}" fill="{PALE}" stroke="{PALE}" stroke-width="{rim*2.1:.4f}" stroke-linejoin="round" opacity=".9"/><path d="{shaft}" stroke="{PALE}" stroke-width="{.03+rim*2:.4f}" fill="none" stroke-linecap="round" opacity=".9"/>'
    o += f'<path d="{d}" fill="{mid}" stroke="{INK}" stroke-width="{rim*.75:.4f}" stroke-linejoin="round"/>'
    for s in (-1, 1):
        gaps = [(r.uniform(.45, .9), .011) for _ in range(2 if small else 3)]
        for i in range(n):
            t = .25 + .74 * i / n
            if any(abs(t - g) < w for g, w in gaps): continue
            x, y = P(t); ex, ey = tip(t, s, r.uniform(.95, 1.03), r.uniform(-.02, .02)); c = tip(t, s, .55, .14)
            bar = .5 + .5 * sin(t * 34 + (.5 if s < 0 else 0)); bar = min(1, max(0, (bar - .25) * 1.6)); col = mix(lo, hi, bar * (1 if s > 0 else .82) * r.uniform(.86, 1))
            o += f'<path d="M{x:.4f} {y:.4f}Q{c[0]:.4f} {c[1]:.4f} {ex:.4f} {ey:.4f}" stroke="{col}" stroke-width="{.75/n*1.25:.4f}" fill="none"/>'
    o += f'<path d="{shaft}" stroke="{INK}" stroke-width="{max(.032, 2.0/px):.4f}" fill="none"/><path d="{shaft}" stroke="#efe5cf" stroke-width="{max(.017, .95/px):.4f}" fill="none"/>'
    a = A(.02); nib = [(0, 0), (.095, -.026), (.125, 0), (.085, .022)]; g = " ".join(f"{q0[0]+u*cos(a)-v*sin(a):.4f},{q0[1]+u*sin(a)+v*cos(a):.4f}" for u, v in nib)
    return o + f'<polygon points="{g}" fill="{INK}"/>', (q0[0], q0[1])
def mark(d, px, w=1.25, extra=""): return f'<g fill="none" stroke-linecap="square" stroke-linejoin="miter"><path d="{d}" stroke="{PALE}" stroke-width="{(w*1.0+2.2)/px*32/32:.4f}"/><path d="{d}" stroke="{INK}" stroke-width="{max(w/px, .032):.4f}"/></g>' + extra
def solid(d, px): return f'<path d="{d}" fill="{INK}" stroke="{PALE}" stroke-width="{2/px:.4f}" paint-order="stroke" stroke-linejoin="round"/>'
def rot(b, a): return f'<g transform="rotate({a} .5 .5)">{b}</g>'
HEAD = lambda y, s: f"M.5 {y}L.62 {y+s*.2:.3f}Q.54 {y+s*.155:.3f} .5 {y+s*.165:.3f}Q.46 {y+s*.155:.3f} .38 {y+s*.2:.3f}Z"
def dbl(px, a): return rot(mark("M.5 .26V.74", px) + solid(HEAD(.12, 1) + HEAD(.88, -1), px), a), (.5, .5)
def one(px, a):
    th = math.radians(a); return rot(mark("M.5 .28V.84", px) + solid(HEAD(.12, 1), px), a), (.5 + .38 * sin(th), .5 - .38 * cos(th))
def text(px): return mark("M.5 .2V.8M.4 .15Q.48 .15 .5 .2Q.52 .15 .6 .15M.4 .85Q.48 .85 .5 .8Q.52 .85 .6 .85", px, 1.1), (.5, .5)
def busy(px, k, cx=.5, cy=.5, r=.33):
    """a small dial of twelve hours; the red mark travels round it"""
    o = f'<circle cx="{cx}" cy="{cy}" r="{r*1.12}" fill="{PALE}" opacity=".94"/><circle cx="{cx}" cy="{cy}" r="{r*1.12}" fill="none" stroke="{INK}" stroke-width="{max(1/px,.02):.4f}"/>'
    for i in range(12):
        on = i == k; w = .075 if on else .042; o += f'<path d="M0 {-r*.98:.4f}L{r*w*2:.4f} {-r*.76:.4f}L0 {-r*(.42 if on else .56):.4f}L{-r*w*2:.4f} {-r*.76:.4f}Z" transform="translate({cx} {cy}) rotate({i*30})" fill="{RUB if on else INK}" opacity="{1 if on else .8}"/>'
    return o
def badge(px, kind):
    q, h = quill(px); x, y = .76, .77; o = f'<g transform="translate(0 .0) scale(.8) translate(0 .19)">{q}</g><circle cx="{x}" cy="{y}" r=".19" fill="{PALE}" stroke="{INK}" stroke-width="{max(1/px,.02):.4f}"/>'
    d = {"copy": f"M{x-.09} {y}H{x+.09}M{x} {y-.09}V{y+.09}", "alias": f"M{x-.07} {y+.07}L{x+.06} {y-.06}M{x-.03} {y-.07}H{x+.07}V{y+.03}", "context-menu": f"M{x-.08} {y-.06}H{x+.08}M{x-.08} {y}H{x+.08}M{x-.08} {y+.06}H{x+.08}"}.get(kind)
    o += f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="{max(1.1/px,.026):.4f}"/>' if d else f'<text x="{x}" y="{y+.1}" text-anchor="middle" font-family="Scriptorium Garamond" font-weight="700" font-size=".3" fill="{RUB}">?</text>'
    return o, (h[0] * .8, (h[1] + .19) * .8)
def progress(px, k): q, h = quill(px); return f'<g transform="scale(.8) translate(0 .19)">{q}</g>' + busy(px, k, .77, .77, .17), (h[0] * .8, (h[1] + .19) * .8)
def forbid(px): return f'<g fill="none"><circle cx=".5" cy=".5" r=".3" stroke="{PALE}" stroke-width="{.07+2/px:.4f}"/><path d="M.3 .3L.7 .7" stroke="{PALE}" stroke-width="{.07+2/px:.4f}"/><circle cx=".5" cy=".5" r=".3" stroke="{RUB}" stroke-width=".07"/><path d="M.29 .29L.71 .71" stroke="{RUB}" stroke-width=".07"/></g>', (.5, .5)
def zoom(px, s): return mark("M.64 .64L.88 .88", px, 2.4) + f'<circle cx=".43" cy=".43" r=".28" fill="{PALE}" fill-opacity=".75" stroke="{INK}" stroke-width="{max(1.3/px,.035):.4f}"/>' + f'<path d="M.31 .43H.55{"M.43 .31V.55" if s > 0 else ""}" stroke="{INK}" stroke-width="{max(1.1/px,.03):.4f}"/>', (.43, .43)
S = lambda fn, *a: ([lambda px, a=a: fn(px, *a)])
SET = {"left_ptr": S(quill), "pointer": S(quill, "rubric"), "text": S(text), "vertical-text": [lambda px: (rot(text(px)[0], 90), (.5, .5))], "wait": [lambda px, k=k: (busy(px, k), (.5, .5)) for k in range(12)],
       "progress": [lambda px, k=k: progress(px, k) for k in range(12)], "crosshair": [lambda px: (mark("M.5 .12V.42M.5 .58V.88M.12 .5H.42M.58 .5H.88", px, 1), (.5, .5))],
       "fleur": [lambda px: (mark("M.5 .24V.76M.24 .5H.76", px) + "".join(rot(solid(HEAD(.08, .8), px), a) for a in (0, 90, 180, 270)), (.5, .5))], "not-allowed": S(forbid),
       "help": S(badge, "help"), "copy": S(badge, "copy"), "alias": S(badge, "alias"), "context-menu": S(badge, "context-menu"), "ns-resize": S(dbl, 0), "ew-resize": S(dbl, 90), "nesw-resize": S(dbl, 45), "nwse-resize": S(dbl, -45),
       "up-arrow": S(one, 0), "right-arrow": S(one, 90), "down-arrow": S(one, 180), "left-arrow": S(one, -90), "zoom-in": S(zoom, 1), "zoom-out": S(zoom, -1)}
SIZES = [24, 32, 48, 64]
wrap = lambda b, n: f'<svg xmlns="http://www.w3.org/2000/svg" width="{n}" height="{n}" viewBox="0 0 1 1">{b}</svg>'
if __name__ == "__main__":
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "cursors", "Scriptorium-Quill"); shutil.rmtree(out, ignore_errors=True); os.makedirs(f"{out}/cursors"); tmp = tempfile.mkdtemp()
    render([(wrap(fn(z)[0], z), z, z, 4, f"{tmp}/{k}_{i}_{z}.png") for k, fr in SET.items() for i, fn in enumerate(fr) for z in SIZES])
    for k, fr in SET.items():
        c = ""
        for z in SIZES:
            for i, fn in enumerate(fr):
                p = f"{tmp}/{k}_{i}_{z}.png"; Image.open(p).resize((z, z), Image.LANCZOS).save(p); h = fn(z)[1]; c += f"{z} {min(z-1,round(h[0]*z))} {min(z-1,round(h[1]*z))} {p}" + (" 120" if len(fr) > 1 else "") + "\n"
        open(f"{tmp}/{k}.cfg", "w").write(c); subprocess.run(["xcursorgen", f"{tmp}/{k}.cfg", f"{out}/cursors/{k}"], check=True)
        for a in ALIAS.get(k, "").split():
            if a not in SET: os.symlink(k, f"{out}/cursors/{a}")
    open(f"{out}/index.theme", "w").write("[Icon Theme]\nName=Scriptorium Quill\nComment=A barred quill; its vane turns red over links\nInherits=Adwaita\n")

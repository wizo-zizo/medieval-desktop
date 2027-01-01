"""The theme's colours, in one place. Vellum is black and red on paper; Marian is lapis and gold.
Run it to write color/, borders/cinnamon-shell/*marian*, terminal/ and apps/ again."""
import colorsys, json, os, re
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
# page: the paper; tint: a shade under it; field: where you type; accent: the second ink; rule: outer frame line; thin: inner one
P = {
    "vellum": dict(page="#efe7d4", tint="#e6dbc2", field="#f7f1e3", ink="#1d1714", dim="#6d6152", accent="#8e2a1e", on="#f7f1e3", rule="#1d1714", thin="#6d6152", strong="#40362e",
        ansi="#1d1714 #8e2a1e #2f5a40 #7a5610 #2f4470 #7d2a4c #1f5f66 #6d6152 #5b4f41 #a8382a #35684a #875f12 #3b558c #94335b #28717a #3a302a", select="#dccfb0"),
    "vellum-dark": dict(page="#1b1714", tint="#2b241e", field="#15110e", ink="#e6dac2", dim="#a3957c", accent="#d8755f", on="#1b1714", rule="#7d6f55", thin="#51483b", strong="#cfc2a8",
        ansi="#26201b #d2685a #8fa582 #c9a35c #8299bd #b5839a #86a8a6 #cfc3aa #94876f #e08574 #aebf9f #e0c084 #a3b7d6 #cda2b5 #a9c6c4 #f2ecdc", select="#4a3d31"),
    "marian": dict(page="#eef2f8", tint="#dbe4f1", field="#f9fbfe", ink="#14234a", dim="#56658a", accent="#1f4fa8", on="#f9fbfe", rule="#1d3a7a", thin="#7f90b5", strong="#2f4170",
        ansi="#14234a #a02c41 #2b6350 #84600f #1f4fa8 #6d3f8c #1c667c #56658a #3f4f78 #bb3b50 #357660 #96701a #2f64c6 #8351a3 #2a7c94 #26365f", select="#c3d3ec"),
    "marian-dark": dict(page="#11234f", tint="#1b3369", field="#0c1a3e", ink="#ebe6d6", dim="#a8b8dd", accent="#d9b65e", on="#11234f", rule="#b0954f", thin="#3f5fa6", strong="#ccd8f0",
        ansi="#1b3369 #d97a82 #8fb8a0 #d9b65e #7fa6e0 #b99ad0 #82bccb #c9cfdd #7383a6 #eb98a0 #abd0b9 #ecd08a #a4c2f0 #d0b6e2 #a4d3df #f5f1e4", select="#2d57ab"),
    # Lent: violet on ashes, and by night violet and bone on a dark veil
    "lent": dict(page="#e9e5e4", tint="#dbd5d7", field="#f4f1f0", ink="#221b27", dim="#675e6c", accent="#653076", on="#f4f1f0", rule="#3f2a4a", thin="#8d8093", strong="#463a4e",
        ansi="#221b27 #8f2c3c #3f5b4a #75591c #3f4a7c #653076 #36616b #675e6c #554b5b #a83e4e #4c6d59 #866822 #4e5b93 #7c4290 #417480 #352a3c", select="#d3c6da"),
    "lent-dark": dict(page="#17131a", tint="#261f2b", field="#110e14", ink="#dfd8d7", dim="#a095a4", accent="#b98acb", on="#17131a", rule="#76617f", thin="#463a4d", strong="#c9bfcb",
        ansi="#241d28 #c96b77 #8ea38f #bda06a #8a93c0 #b98acb #88a5ab #c9c0c5 #8b7f90 #dc8691 #a9bca9 #d3b988 #a6aed4 #cda6db #a5c0c5 #efe9e8", select="#43324d"),
    # Requiem: black and silver
    "requiem": dict(page="#e4e6e8", tint="#d3d6d9", field="#f1f2f3", ink="#111315", dim="#555b62", accent="#3f4a57", on="#f1f2f3", rule="#111315", thin="#868c93", strong="#33383d",
        ansi="#111315 #7f3238 #3d5a4c #6b5a2c #3c5272 #5f4a6e #3a6069 #555b62 #43494f #98404a #4b6d5d #7c6a38 #4b658a #735c84 #477580 #26292d", select="#bfc6cd"),
    "requiem-dark": dict(page="#0d0e10", tint="#1b1d20", field="#08090a", ink="#dcdfe3", dim="#989ea6", accent="#c3cbd5", on="#0d0e10", rule="#868d96", thin="#3a3e44", strong="#c4c8ce",
        ansi="#1b1d20 #b9777c #93a69b #b3a684 #93a5bd #a898b5 #93aab0 #c4c8ce #7c828a #cf9297 #aebfb5 #cabe9d #afc0d6 #c2b3ce #aec3c8 #f0f2f4", select="#363c44"),
}
for v in P.values(): v["ansi"] = v["ansi"].split()
rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
hx = lambda t: "#%02x%02x%02x" % tuple(max(0, min(255, round(x))) for x in t)
lum = lambda h: sum(a * b for a, b in zip(rgb(h), (.299, .587, .114)))
def translate(h, dark, hue="marian"):
    """a colour of the Vellum files as another theme would have it: the paper-to-ink scale and the red move over, other hues stay"""
    a, b = P["vellum" + "-dark" * dark], P[hue + "-dark" * dark]; h = h.lower()
    for k in ("page", "tint", "field", "ink", "dim", "accent", "rule", "thin", "strong", "select"):
        if a[k] == h: return b[k]
    if h in a["ansi"]: return b["ansi"][a["ansi"].index(h)]
    H, S, _ = colorsys.rgb_to_hls(*(x / 255 for x in rgb(h))); H, L, S = H, S, _; H *= 360
    if (H < 22 or H > 350) and S > .35 and L > .1: return hx(x * lum(h) / max(1, lum(a["accent"])) for x in rgb(b["accent"]))
    if 20 <= H <= 60 or S < .12:
        t = (lum(h) - lum(a["ink"])) / (lum(a["page"]) - lum(a["ink"])); return hx(i + (p - i) * t for i, p in zip(rgb(b["ink"]), rgb(b["page"])))
    return h
def recolour(text, dark, hue, triplets=False):
    if triplets: return re.sub(r"(?<=[=])(\d+),(\d+),(\d+)(?=\s)", lambda m: ",".join(map(str, rgb(translate(hx(map(int, m.groups())), dark, hue)))), text)
    return re.sub(r"#[0-9a-fA-F]{6}\b", lambda m: translate(m[0], dark, hue), text).replace("rgba(29, 23, 20", "rgba" + str(rgb(P[hue]["ink"]))[:-1])
def rd(p): return open(os.path.join(ROOT, p), encoding="utf-8").read()
def wr(p, s):
    p = os.path.join(ROOT, p); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, "w", encoding="utf-8").write(s)
TITLE = {"vellum": "Scriptorium", "vellum-dark": "Scriptorium Dark", "marian": "Scriptorium Marian", "marian-dark": "Scriptorium Marian Dark", "lent": "Scriptorium Lent", "lent-dark": "Scriptorium Lent Dark", "requiem": "Scriptorium Requiem", "requiem-dark": "Scriptorium Requiem Dark"}

def desktops():
    for hue in ("marian", "lent", "requiem"):
        N = hue.capitalize()
        for d in (False, True):
            t = "-Dark" if d else ""; s = "-dark" if d else ""; c = recolour(rd(f"color/Scriptorium{t}.colors"), d, hue, True); red = lambda v: "ForegroundNegative=" + ",".join(map(str, rgb(v)))
            wr(f"color/Scriptorium-{N}{t}.colors", c.replace("ColorScheme=Scriptorium" + t, f"ColorScheme=Scriptorium-{N}{t}").replace("Name=Scriptorium" + t.replace("-", " "), f"Name=Scriptorium {N}" + t.replace("-", " ")).replace(red(P[hue + s]["accent"]), red(P[hue + s]["ansi"][1])))
            wr(f"borders/cinnamon-shell/scriptorium-{hue}{s}.css", recolour(rd(f"borders/cinnamon-shell/scriptorium{s}.css"), d, hue))

def cinnamon_apps():
    """GTK 3 parts that belong to Cinnamon: its older lock screen and the Nemo file manager"""
    for n, p in P.items():
        c = rd("borders/cinnamon-apps/template.css"); wr(f"borders/cinnamon-apps/{n}.css", re.sub(r"\$([a-z]+)", lambda m: p[m[1]], c))

def apps():
    for n, p in P.items():
        a = p["ansi"]; T = TITLE[n]; f = "scriptorium-" + n; dark = n.endswith("dark"); q = {k: v for k, v in p.items() if k != "ansi"}
        wr(f"terminal/kitty-{n}.conf", f"# {T}\nbackground {p['page']}\nforeground {p['ink']}\ncursor {p['accent']}\nselection_background {p['select']}\nselection_foreground {p['ink']}\nactive_tab_background {p['tint']}\nactive_tab_foreground {p['accent']}\ninactive_tab_background {p['page']}\ninactive_tab_foreground {p['dim']}\nactive_border_color {p['accent']}\ninactive_border_color {p['thin']}\n" + "".join(f"color{i} {c}\n" for i, c in enumerate(a)))
        t = lambda h: ",".join(map(str, rgb(h)))
        wr(f"terminal/{T.replace(' ', '-')}.colorscheme", f"[General]\nDescription={T}\nOpacity=1\nWallpaper=\n\n" + "".join(f"[{k}]\nColor={t(v)}\n\n" for k, v in [("Background", p["page"]), ("BackgroundIntense", p["page"]), ("Foreground", p["ink"]), ("ForegroundIntense", a[15])] + [(f"Color{i}{s}", a[i + o]) for i in range(8) for s, o in (("", 0), ("Intense", 8))]))
        N = "black red green yellow blue magenta cyan white".split(); tm = lambda o: "".join(f'{k} = "{a[i + o]}"\n' for i, k in enumerate(N))
        wr(f"apps/alacritty/{f}.toml", f'# {T}\n[colors.primary]\nbackground = "{p["page"]}"\nforeground = "{p["ink"]}"\n[colors.cursor]\ntext = "{p["page"]}"\ncursor = "{p["accent"]}"\n[colors.selection]\ntext = "{p["ink"]}"\nbackground = "{p["select"]}"\n[colors.normal]\n{tm(0)}[colors.bright]\n{tm(8)}')
        x = lambda h: h[1:]
        wr(f"apps/foot/{f}.ini", f"# {T}\n[colors]\nbackground={x(p['page'])}\nforeground={x(p['ink'])}\nselection-background={x(p['select'])}\nselection-foreground={x(p['ink'])}\n" + "".join(f"regular{i}={x(a[i])}\nbright{i}={x(a[i + 8])}\n" for i in range(8)))
        wr(f"apps/ghostty/{f}", f"# {T}\nbackground = {p['page']}\nforeground = {p['ink']}\ncursor-color = {p['accent']}\nselection-background = {p['select']}\nselection-foreground = {p['ink']}\n" + "".join(f"palette = {i}={c}\n" for i, c in enumerate(a)))
        wr(f"apps/btop/{f}.theme", f"# {T}\n" + "".join(f'theme[{k}]="{v}"\n' for k, v in dict(main_bg=p["page"], main_fg=p["ink"], title=p["ink"], hi_fg=p["accent"], selected_bg=p["select"], selected_fg=p["ink"], inactive_fg=p["thin"], graph_text=p["dim"], meter_bg=p["tint"], proc_misc=a[6], cpu_box=p["rule"], mem_box=p["rule"], net_box=p["rule"], proc_box=p["rule"], div_line=p["thin"],
            temp_start=a[2], temp_mid=a[3], temp_end=a[1], cpu_start=a[2], cpu_mid=a[3], cpu_end=a[1], free_start=a[4], free_mid=a[4], free_end=a[12], cached_start=a[6], cached_mid=a[6], cached_end=a[14], available_start=a[3], available_mid=a[3], available_end=a[11], used_start=a[1], used_mid=a[1], used_end=a[9], download_start=a[4], download_mid=a[4], download_end=a[12], upload_start=a[5], upload_mid=a[5], upload_end=a[13], process_start=a[2], process_mid=a[3], process_end=a[1]).items()))
        # libadwaita and other GTK 4 apps take these names
        g = dict(window_bg_color=p["page"], window_fg_color=p["ink"], view_bg_color=p["field"], view_fg_color=p["ink"], headerbar_bg_color=p["tint"], headerbar_fg_color=p["ink"], headerbar_border_color=p["ink"], headerbar_backdrop_color=p["page"], sidebar_bg_color=p["tint"], sidebar_fg_color=p["ink"], sidebar_backdrop_color=p["tint"], secondary_sidebar_bg_color=p["tint"], card_bg_color=p["field"], card_fg_color=p["ink"], dialog_bg_color=p["page"], dialog_fg_color=p["ink"], popover_bg_color=p["page"], popover_fg_color=p["ink"], accent_bg_color=p["accent"], accent_fg_color=p["on"], accent_color=p["accent"], destructive_bg_color=a[1], destructive_fg_color=p["field"] if not dark else p["page"], destructive_color=a[1], success_color=a[2], warning_color=a[3], error_color=a[1])
        wr(f"apps/gtk4/{f}.css", f"/* {T} */\n" + "".join(f"@define-color {k} {v};\n" for k, v in g.items()) + ":root { --window-radius: 0px; }\n")
        wr(f"apps/obsidian/{f}.css", f"/* {T}: put it in the vault's .obsidian/snippets folder and switch it on under Appearance */\n.theme-{'dark' if dark else 'light'} {{\n" + "".join(f"  --{k}: {v};\n" for k, v in {"background-primary": p["page"], "background-primary-alt": p["tint"], "background-secondary": p["tint"], "background-secondary-alt": p["page"], "background-modifier-border": p["thin"], "background-modifier-hover": p["select"] + "66", "background-modifier-form-field": p["field"], "text-normal": p["ink"], "text-muted": p["dim"], "text-faint": p["dim"], "text-accent": p["accent"], "text-accent-hover": p["accent"], "text-selection": p["select"], "text-on-accent": p["on"], "interactive-accent": p["accent"], "interactive-accent-hover": p["accent"], "titlebar-background": p["tint"], "titlebar-background-focused": p["tint"], "code-background": p["tint"], "h1-color": p["accent"], "h2-color": p["accent"], "link-color": p["accent"], "tag-color": p["accent"], "font-text-theme": "'Scriptorium Garamond', 'EB Garamond', serif", **{f"color-{k}": a[i] for k, i in (("red", 1), ("green", 2), ("yellow", 3), ("blue", 4), ("purple", 5), ("cyan", 6))}}.items()) + "}\n")
        wr(f"apps/nvim/colors/{f}.lua", f"""-- {T}
vim.cmd("highlight clear"); vim.o.background = "{'dark' if dark else 'light'}"; vim.o.termguicolors = true; vim.g.colors_name = "{f}"
local c = {{ {", ".join(f'{k} = "{v}"' for k, v in q.items())} }}
local a = {{ {", ".join(f'"{v}"' for v in a)} }}      -- a[1] is terminal colour 0
""" + rd("apps/nvim/groups.lua"))
        tok = lambda s, c, st=None: {"scope": s, "settings": {"foreground": c, **({"fontStyle": st} if st else {})}}
        wr(f"apps/vscode/themes/{f}.json", json.dumps({"name": T, "type": "dark" if dark else "light", "semanticHighlighting": True, "colors": {
            "editor.background": p["page"], "editor.foreground": p["ink"], "editorCursor.foreground": p["accent"], "editor.selectionBackground": p["select"], "editor.lineHighlightBackground": p["tint"], "editorLineNumber.foreground": p["thin"] if not dark else p["dim"], "editorLineNumber.activeForeground": p["accent"], "editorIndentGuide.background1": p["tint"], "editorWidget.background": p["page"], "editorWidget.border": p["rule"], "editorGroupHeader.tabsBackground": p["tint"],
            "tab.activeBackground": p["page"], "tab.inactiveBackground": p["tint"], "tab.activeForeground": p["ink"], "tab.inactiveForeground": p["dim"], "tab.activeBorderTop": p["accent"], "tab.border": p["tint"], "sideBar.background": p["tint"], "sideBar.foreground": p["ink"], "sideBarSectionHeader.background": p["tint"], "sideBarTitle.foreground": p["accent"], "activityBar.background": p["tint"], "activityBar.foreground": p["accent"], "activityBar.inactiveForeground": p["dim"], "activityBarBadge.background": p["accent"], "activityBarBadge.foreground": p["on"],
            "statusBar.background": p["tint"], "statusBar.foreground": p["ink"], "statusBar.border": p["rule"], "statusBar.noFolderBackground": p["tint"], "statusBar.debuggingBackground": p["accent"], "statusBar.debuggingForeground": p["on"], "titleBar.activeBackground": p["tint"], "titleBar.activeForeground": p["ink"], "titleBar.inactiveBackground": p["page"], "titleBar.inactiveForeground": p["dim"], "panel.background": p["page"], "panel.border": p["rule"], "panelTitle.activeForeground": p["ink"], "panelTitle.activeBorder": p["accent"], "input.background": p["field"], "input.foreground": p["ink"], "input.border": p["thin"], "focusBorder": p["accent"], "dropdown.background": p["field"], "dropdown.foreground": p["ink"], "button.background": p["accent"], "button.foreground": p["on"],
            "list.activeSelectionBackground": p["select"], "list.activeSelectionForeground": p["ink"], "list.inactiveSelectionBackground": p["select"], "list.hoverBackground": p["select"] + "66", "list.highlightForeground": p["accent"], "menu.background": p["page"], "menu.foreground": p["ink"], "menu.selectionBackground": p["select"], "menu.selectionForeground": p["ink"], "notifications.background": p["page"], "notifications.foreground": p["ink"], "notifications.border": p["rule"], "badge.background": p["accent"], "badge.foreground": p["on"], "textLink.foreground": p["accent"], "gitDecoration.modifiedResourceForeground": a[3], "gitDecoration.untrackedResourceForeground": a[2], "gitDecoration.deletedResourceForeground": a[1], "terminal.background": p["page"], "terminal.foreground": p["ink"],
            **{f"terminal.ansi{b}{k.capitalize()}": a[i + o] for i, k in enumerate(N) for b, o in (("", 0), ("Bright", 8))}}, "tokenColors": [tok(["comment", "punctuation.definition.comment"], p["dim"], "italic"), tok(["keyword", "storage", "keyword.control"], p["accent"]), tok(["string", "constant.other.symbol"], a[2]), tok(["constant", "constant.numeric", "constant.language"], a[5]), tok(["entity.name.function", "support.function"], a[4]), tok(["entity.name.type", "support.type", "support.class", "entity.name.class"], a[3]), tok(["entity.name.tag"], p["accent"]), tok(["entity.other.attribute-name"], a[3]), tok(["variable", "meta.definition.variable"], p["ink"]), tok(["punctuation", "keyword.operator"], p["strong"]), tok(["markup.heading"], p["accent"], "bold"), tok(["markup.italic"], p["ink"], "italic"), tok(["markup.bold"], p["ink"], "bold"), tok(["invalid"], a[1])]}, indent=1) + "\n")
    wr("apps/vscode/package.json", json.dumps({"name": "scriptorium", "displayName": "Scriptorium", "description": "Black and red on paper, lapis and gold, violet and ashes, black and silver", "version": "1.0.0", "publisher": "scriptorium", "license": "MIT", "engines": {"vscode": "^1.70.0"}, "categories": ["Color Themes"], "contributes": {"themes": [{"label": TITLE[n], "uiTheme": "vs-dark" if n.endswith("dark") else "vs", "path": f"./themes/scriptorium-{n}.json"} for n in P]}}, indent=1) + "\n")

# leather, gold and the heraldic tinctures of the icons
ICONS = {
    "vellum": dict(leather="#8e2a1e", spine="#6f1f16", gold="#e3c27a", charge="#f3ead6", gules="#8e2a1e", azure="#2f4a7c", vert="#35684a", purpure="#5f3a78", sable="#2a221d", **{"or": "#a8721c"}),
    "vellum-dark": dict(leather="#93382a", spine="#6b271d", gold="#e0bd74", charge="#efe4cc", gules="#9c3c2d", azure="#3d5a8f", vert="#457a59", purpure="#70498b", sable="#3a3028", **{"or": "#b07d2b"}, ink="#a08e6c", page="#e6dac2", thin="#a3957c"),
    "marian": dict(leather="#1f4fa8", spine="#173b7f", gold="#ecd08a", charge="#f9fbfe", gules="#a02c41", azure="#1f4fa8", vert="#2b6350", purpure="#5e3a86", sable="#14234a", **{"or": "#a67c1e"}),
    "marian-dark": dict(leather="#2a54a6", spine="#1d3c7c", gold="#ecd08a", charge="#f5f1e4", gules="#a83a4c", azure="#2f64b8", vert="#36735e", purpure="#6d4796", sable="#22335c", **{"or": "#b48a34"}, ink="#a58b4e", page="#ebe6d6", thin="#a8b8dd"),
    "lent": dict(leather="#5a2d69", spine="#40204c", gold="#cdbfa0", charge="#f1edec", gules="#7d2b3f", azure="#46507c", vert="#4b6452", purpure="#653076", sable="#2a2230", **{"or": "#8f7a4c"}),
    "lent-dark": dict(leather="#5d3370", spine="#432452", gold="#cdbfa0", charge="#e9e3e2", gules="#823548", azure="#4c5786", vert="#4e6a57", purpure="#6b3a7f", sable="#332a39", ink="#8a7a92", page="#dfd8d7", thin="#a095a4", **{"or": "#8f7a4c"}),
    "requiem": dict(leather="#2b2f34", spine="#17191c", gold="#d3d8de", charge="#f1f2f3", gules="#6f343a", azure="#45566c", vert="#465c51", purpure="#54465f", sable="#1b1d20", **{"or": "#7b8087"}),
    "requiem-dark": dict(leather="#3a3f46", spine="#26292e", gold="#d3d8de", charge="#eceef0", gules="#74393f", azure="#4a5c74", vert="#4b6257", purpure="#594b65", sable="#2b2e33", ink="#8b929b", page="#dcdfe3", thin="#989ea6", **{"or": "#8a9097"}),
}
def icons():
    for n, p in P.items():
        c = {**{k: p[k] for k in ("ink", "page", "thin")}, **ICONS[n]}; wr(f"icons/inks/{n}.sed", "".join(f"s/{{{k}}}/{v}/g\n" for k, v in c.items()))

def boot():
    for n, p in P.items(): wr(f"boot/colours/{n}", "".join(f"{k} = {p[k]}\n" for k in ("page", "tint", "ink", "dim", "accent")) + "".join(f"ansi{i} = {c}\n" for i, c in enumerate(p["ansi"])))

if __name__ == "__main__": desktops(); cinnamon_apps(); apps(); icons(); boot()

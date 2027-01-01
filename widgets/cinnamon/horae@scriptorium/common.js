// Shared by the three Scriptorium desklets.
const { St, Gio, GLib, Clutter, Pango, Cinnamon } = imports.gi;
const Cairo = imports.cairo;
const Main = imports.ui.main;
const PopupMenu = imports.ui.popupMenu;
// one constant per line: Cinnamon exports only the first name of a list
const LIGHT = { INK: "#1d1714", DIM: "#6d6152", OFF: "#a3977f", RUB: "#8e2a1e", PAGE: "#efe7d4", TINT: "#e6dbc2", RULE: "#1d1714", THIN: "#6d6152", STRONG: "#40362e", dark: false, hue: "vellum" };
const DARK = { INK: "#e6dac2", DIM: "#a3957c", OFF: "#8a7d68", RUB: "#d8755f", PAGE: "#1b1714", TINT: "#2b241e", RULE: "#7d6f55", THIN: "#51483b", STRONG: "#cfc2a8", dark: true, hue: "vellum" };
const BLUE = { INK: "#14234a", DIM: "#56658a", OFF: "#8fa0c2", RUB: "#1f4fa8", PAGE: "#eef2f8", TINT: "#dbe4f1", RULE: "#1d3a7a", THIN: "#7f90b5", STRONG: "#2f4170", dark: false, hue: "marian" };
const NIGHT = { INK: "#ebe6d6", DIM: "#a8b8dd", OFF: "#7489bd", RUB: "#d9b65e", PAGE: "#11234f", TINT: "#1b3369", RULE: "#b0954f", THIN: "#3f5fa6", STRONG: "#ccd8f0", dark: true, hue: "marian" };
const ASHES = { INK: "#221b27", DIM: "#675e6c", OFF: "#a89cab", RUB: "#653076", PAGE: "#e9e5e4", TINT: "#dbd5d7", RULE: "#3f2a4a", THIN: "#8d8093", STRONG: "#463a4e", dark: false, hue: "lent" };
const VEIL = { INK: "#dfd8d7", DIM: "#a095a4", OFF: "#7b6f81", RUB: "#b98acb", PAGE: "#17131a", TINT: "#261f2b", RULE: "#76617f", THIN: "#463a4d", STRONG: "#c9bfcb", dark: true, hue: "lent" };
const SILVER = { INK: "#111315", DIM: "#555b62", OFF: "#969ba1", RUB: "#3f4a57", PAGE: "#e4e6e8", TINT: "#d3d6d9", RULE: "#111315", THIN: "#868c93", STRONG: "#33383d", dark: false, hue: "requiem" };
const SABLE = { INK: "#dcdfe3", DIM: "#989ea6", OFF: "#747a82", RUB: "#c3cbd5", PAGE: "#0d0e10", TINT: "#1b1d20", RULE: "#868d96", THIN: "#3a3e44", STRONG: "#c4c8ce", dark: true, hue: "requiem" };
const SETS = { vellum: [LIGHT, DARK], marian: [BLUE, NIGHT], lent: [ASHES, VEIL], requiem: [SILVER, SABLE] };
const lookOf = P => P.hue + (P.dark ? "-dark" : "");
const mix = (P, hex, a) => `rgba(${[1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16)).join(",")},${a})`;
// see-through paper: the paler inks are made stronger, and the letters get a soft edge in the colour of the paper
function sheer(P, body) {
    return Object.assign({}, P, { DIM: P.STRONG, OFF: P.DIM, PAGE: mix(P, P.PAGE, body), TINT: mix(P, P.TINT, body), RULE: body ? P.RULE : "transparent", THIN: body ? P.THIN : "transparent", EDGE: P.PAGE, HALO: ` text-shadow: 0px 0px 4px ${mix(P, P.PAGE, .95)};` });
}
const TEXT = "font-family: 'Scriptorium Garamond', serif;";
const HEAD = "font-family: 'Scriptorium Textura', serif; font-weight: normal;";

// Keeps a desklet's look: its inks (P), its size (W, H), how much everything is scaled (k) and which of its layouts it takes (way).
// Calls build() whenever one of them changes; build() makes desklet.sheet. ways() lists the layouts as [width, height] at the normal size.
// free: the letters keep their size, and more paper shows more text.
function frame(desklet, settings, ways, build, free) {
    const desk = new Gio.Settings({ schema_id: "org.cinnamon.desktop.interface" });
    // where the system has it, the "prefer dark" switch counts too: not every dark theme has "dark" in its name
    const portal = Gio.SettingsSchemaSource.get_default().lookup("org.x.apps.portal", true) ? new Gio.Settings({ schema_id: "org.x.apps.portal" }) : null;
    const night = () => /dark/i.test(desk.get_string("gtk-theme")) || !!(portal && portal.get_string("color-scheme") === "prefer-dark");
    const holder = new St.Widget({ layout_manager: new Clutter.BinLayout(), reactive: true, track_hover: true }); desklet.setContent(holder);
    const size = () => { const w = ways(); return desklet.size && desklet.size[0] ? desklet.size : w[0].map(v => v + RIM); };
    const fit = (w, h) => { if (free) return [1, 0]; const f = ways().map(q => Math.min(w / (q[0] + RIM), h / (q[1] + RIM))), k = Math.max(...f); return [k, f.indexOf(k)]; };
    let was = "";
    const set = (force) => {
        const dark = desklet.tone === "dark" || (desklet.tone !== "light" && night()), hue = SETS[desklet.palette] ? desklet.palette : (/-(marian|lent|requiem)/i.exec(desk.get_string("gtk-theme")) || ["", "vellum"])[1].toLowerCase();
        const base = SETS[hue][dark ? 1 : 0], [w, h] = size(), now = [dark, hue, desklet.clear, desklet.paper, w, h].join();
        if (force !== true && now === was) return;
        was = now; desklet.solid = base; desklet.P = desklet.clear ? sheer(base, desklet.paper / 100) : base; [desklet.k, desklet.way] = fit(w, h); desklet.oW = w; desklet.oH = h; desklet.W = w - RIM * desklet.k; desklet.H = h - RIM * desklet.k;      // W and H: what is left inside the border
        if (item) item.setToggleState(!!desklet.clear);
        const old = desklet.sheet; build(); holder.insert_child_below(desklet.sheet, grip); if (old) old.destroy(); grip.queue_repaint();
    };
    // the corner to pull; it shows when the pointer is over the desklet
    const S = global.ui_scale, grip = new St.DrawingArea({ width: 20 * S, height: 20 * S, reactive: true, track_hover: true, opacity: 0, x_align: Clutter.ActorAlign.END, y_align: Clutter.ActorAlign.END, x_expand: true, y_expand: true, accessible_name: "Resize" });
    grip.connect("repaint", () => { const g = grip.get_context(); rgb(g, desklet.solid.RUB); g.setLineWidth(1.5 * S); for (const d of [4, 8, 12]) { g.moveTo((16 - d) * S, 16 * S); g.lineTo(16 * S, (16 - d) * S); g.stroke(); } g.$dispose(); });
    holder.add_child(grip);
    let pull = null;
    const show = () => { grip.opacity = pull || holder.hover || grip.hover ? 255 : 0; }; holder.connect("notify::hover", show); grip.connect("notify::hover", show);
    grip.connect("enter-event", () => { global.set_cursor(Cinnamon.Cursor.RESIZE_BOTTOM_RIGHT); return Clutter.EVENT_PROPAGATE; });
    grip.connect("leave-event", () => { if (!pull) global.unset_cursor(); return Clutter.EVENT_PROPAGATE; });
    // While the corner is pulled, the whole screen's pointer comes to Cinnamon (as when a desklet is dragged): without that,
    // the pull was lost as soon as the pointer left the desklet, and its outline stayed behind.
    let watch = 0;
    const drop = () => {
        if (!pull) return;
        if (watch) { global.stage.disconnect(watch); watch = 0; }
        try { Main.popModal(grip); } catch (e) { }
        pull.box.destroy(); pull = null; global.unset_cursor(); show();
    };
    const end = (keep) => {
        const to = keep && pull && pull.to; drop();
        if (to) { settings.setValue("size", to); desklet.size = to; GLib.idle_add(GLib.PRIORITY_DEFAULT, () => { if (!desklet.gone) set(); return GLib.SOURCE_REMOVE; }); }
    };
    grip.connect("button-press-event", (a, e) => {
        if (e.get_button() !== 1) return Clutter.EVENT_PROPAGATE;
        drop();
        const [x, y] = e.get_coords(), [ox, oy] = holder.get_transformed_position();
        if (!Main.pushModal(grip)) return Clutter.EVENT_STOP;
        const box = new St.Widget({ style: `border: 2px solid ${desklet.solid.RUB};`, reactive: false });
        Main.uiGroup.add_actor(box); box.set_position(Math.round(ox), Math.round(oy)); box.set_size(desklet.oW * S, desklet.oH * S);
        pull = { x, y, w: desklet.oW, h: desklet.oH, box };
        watch = global.stage.connect("captured-event", (stage, ev) => {
            const t = ev.type();
            if (t === Clutter.EventType.MOTION) {
                const [mx, my] = ev.get_coords(); let w = Math.max(free ? 260 : 60, pull.w + (mx - pull.x) / S), h = Math.max(free ? 200 : 40, pull.h + (my - pull.y) / S); const [k] = fit(w, h);
                if (k < .5) { w *= .5 / k; h *= .5 / k; }          // smaller than half size it can't be read
                pull.to = [Math.round(w), Math.round(h)]; pull.box.set_size(pull.to[0] * S, pull.to[1] * S);
            } else if (t === Clutter.EventType.BUTTON_RELEASE) end(true);
            else if (t === Clutter.EventType.BUTTON_PRESS || (t === Clutter.EventType.KEY_PRESS && ev.get_key_symbol() === Clutter.KEY_Escape)) end(false);      // Esc gives it up
            else return Clutter.EVENT_PROPAGATE;
            return Clutter.EVENT_STOP;
        });
        return Clutter.EVENT_STOP;
    });
    // the same switches in the menu of the right button
    const item = new PopupMenu.PopupSwitchMenuItem("Transparent", false); item.connect("toggled", (i, on) => { settings.setValue("clear", on); desklet.clear = on; set(); }); desklet._menu.addMenuItem(item);
    const back = new PopupMenu.PopupMenuItem("Normal size"); back.connect("activate", () => { settings.setValue("size", []); desklet.size = []; set(); }); desklet._menu.addMenuItem(back);
    for (const [key, name] of [["theme", "tone"], ["palette", "palette"], ["clear", "clear"], ["paper", "paper"], ["size", "size"]]) settings.bind(key, name, set);
    const id = desk.connect("changed::gtk-theme", set), pid = portal && portal.connect("changed::color-scheme", set); set(true);
    return { redo: () => set(true), stop: () => { drop(); desk.disconnect(id); if (portal) portal.disconnect(pid); } };
}
// The paper in its border of printer's foliage, from the same engraved plates as the window borders.
// w and h are the room inside; the border adds RIM to each at the normal size. Without the plates it is a double rule.
const RIM = 28, plates = {};
function plate(look, part) {
    const k = `${look}-${part}`;
    if (!(k in plates)) { const f = GLib.build_filenamev([GLib.get_user_data_dir(), "scriptorium", "plates", k + ".png"]); plates[k] = GLib.file_test(f, GLib.FileTest.EXISTS) ? Cairo.ImageSurface.createFromPNG(f) : null; }
    return plates[k];
}
// a run of foliage w pixels wide: across, or down
function run(c, look, part, x, y, w, h, wide) {
    const s = plate(look, part); if (!s) return;
    c.save(); c.rectangle(x, y, w, h); c.clip(); c.translate(x, y); c.scale(wide / 80, wide / 80);
    const p = new Cairo.SurfacePattern(s); p.setExtend(Cairo.Extend.REPEAT); p.setFilter(Cairo.Filter.BEST); c.setSource(p); c.paint(); c.restore();
}
function sheet(d, P, w, h, pad) {
    const S = global.ui_scale, solid = d.solid, look = lookOf(solid), e = 13 * d.k * S, m = 2 * S, bare = P.RULE === "transparent";
    const outer = new St.Widget({ layout_manager: new Clutter.BinLayout(), reactive: true, style: `background-color: ${P.PAGE}; border: ${bare ? 0 : 1}px solid ${P.RULE};` });
    outer.set_size(Math.round((w + RIM * d.k) * S), Math.round((h + RIM * d.k) * S));
    if (!bare) {
        const a = new St.DrawingArea({ reactive: false, x_expand: true, y_expand: true, opacity: P.EDGE ? 200 : 255 });
        a.connect("repaint", () => {
            const c = a.get_context(), [W, H] = a.get_surface_size(), R = plate(look, "rosette");
            for (const y of [m, H - m - e]) run(c, look, "band", m + e, y, W - 2 * (m + e), e, e);
            for (const x of [m, W - m - e]) run(c, look, "column", x, m + e, e, H - 2 * (m + e), e);
            if (R) for (const [x, y] of [[m, m], [W - m - e, m], [m, H - m - e], [W - m - e, H - m - e]]) { c.save(); c.rectangle(x, y, e, e); c.clip(); c.translate(x, y); c.scale(e / 120, e / 120); const p = new Cairo.SurfacePattern(R); p.setFilter(Cairo.Filter.BEST); c.setSource(p); c.paint(); c.restore(); }
            const q = Math.round(m + e + S) + S / 2; rgb(c, solid.RULE); c.setLineWidth(S); c.rectangle(q, q, W - 2 * q, H - 2 * q); c.stroke(); c.$dispose();
        });
        outer.add_child(a);
    }
    const inner = new St.BoxLayout({ vertical: true, x_expand: true, y_expand: true, style: `margin: ${Math.round((e + m) / S + 1)}px; padding: ${pad};` });
    outer.add_child(inner);
    return [outer, inner];
}
// a band of the same foliage, to part one thing from another
function band(d, height) {
    const S = global.ui_scale, a = new St.DrawingArea({ height: Math.round(height * d.k * S), reactive: false }), P = d.solid;
    a.connect("repaint", () => { const c = a.get_context(), [w, h] = a.get_surface_size(); run(c, lookOf(P), "band", 0, 0, w, h, h); c.$dispose(); });
    return a;
}
const px = (d, n) => `${Math.round(n * d.k * 10) / 10}px`;
const dot = (d, n) => Math.max(1, Math.round(n * d.k * global.ui_scale));
const rgb = (c, h) => c.setSourceRGB(...[1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255));
const isDark = P => P.dark;
const shade = (P, day) => isDark(P) ? day.hexDark : day.hex;
// A bookmark ribbon in the colour of the day. Black on the dark sheet is drawn with a thin edge, so it can be seen.
function ribbon(P, day, width, height) {
    const a = new St.DrawingArea({ width, height, reactive: false, accessible_name: day.color });
    a.connect("repaint", () => {
        const c = a.get_context(), [w, h] = a.get_surface_size();
        c.moveTo(.5, 0); c.lineTo(.5, h - .5); c.lineTo(w / 2, h - w * .8); c.lineTo(w - .5, h - .5); c.lineTo(w - .5, 0);
        rgb(c, shade(P, day)); c.fillPreserve();
        if (isDark(P) && day.color === "black") { rgb(c, P.RULE); c.setLineWidth(1); c.stroke(); } else c.newPath();
        c.$dispose();
    });
    return a;
}
function label(text, style, wrap) {
    const l = new St.Label({ text: text || "", style: style || null });
    l.clutter_text.set_line_wrap(!!wrap); l.clutter_text.set_line_wrap_mode(Pango.WrapMode.WORD); l.clutter_text.set_ellipsize(wrap ? Pango.EllipsizeMode.NONE : Pango.EllipsizeMode.END);
    if (wrap) l.clutter_text.set_line_alignment(Pango.Alignment.CENTER);
    return l;
}
function button(child, name, act) {
    const b = new St.Button({ child, x_fill: true, reactive: true, can_focus: true, track_hover: true, accessible_name: name });
    b.connect("clicked", act);
    return b;
}
function bin(tool) {
    const own = GLib.build_filenamev([GLib.get_home_dir(), ".local", "bin", tool]);
    return GLib.file_test(own, GLib.FileTest.IS_EXECUTABLE) ? own : (GLib.find_program_in_path(tool) || own);
}
// Runs a command and hands back what it says. Nothing stays resident between calls.
function tell(argv, done) {
    try {
        const p = Gio.Subprocess.new([bin(argv[0])].concat(argv.slice(1)), Gio.SubprocessFlags.STDOUT_PIPE | Gio.SubprocessFlags.STDERR_PIPE);
        p.communicate_utf8_async(null, null, (s, res) => {
            let out = "", err = "";
            try { const r = s.communicate_utf8_finish(res); out = r[1] || ""; err = (r[2] || "").trim().split("\n").pop(); } catch (e) { err = String(e.message); }
            done(out, err);
        });
    } catch (e) { done("", argv[0] + " is not installed"); }
}
function ask(args, done, tool) {
    tell([tool || "horae", "json"].concat(args), (text, err) => { let out = null; try { out = JSON.parse(text); } catch (e) { err = err || String(e.message); } done(out, err); });
}
// Calls back when a file is written anew; returns a function that stops it. Used for the languages chosen in the Scriptorium window.
const HORAE = GLib.build_filenamev([GLib.get_user_config_dir(), "scriptorium", "horae.json"]);
function watch(path, act) {
    const m = Gio.File.new_for_path(path).monitor_file(Gio.FileMonitorFlags.NONE, null); let id = 0;
    m.connect("changed", () => { if (id) GLib.source_remove(id); id = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 400, () => { id = 0; act(); return GLib.SOURCE_REMOVE; }); });
    return () => { if (id) GLib.source_remove(id); id = 0; m.cancel(); };
}
// Calls back at the start of every minute; returns a function that stops it.
function everyMinute(act) {
    let id = 0;
    const next = () => { const n = new Date(); id = GLib.timeout_add(GLib.PRIORITY_LOW, 60000 - n.getSeconds() * 1000 - n.getMilliseconds() + 20, () => { next(); act(); return GLib.SOURCE_REMOVE; }); };
    next(); act();
    return () => { if (id) GLib.source_remove(id); id = 0; };
}
const day = (d) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
// The first letter of a title as one of Goudy's engraved capitals: the font holds the dark ground, the letter is the paper.
function initial(d, word, size) {
    const w = (word || "").replace(/^[^\p{L}]+/u, ""), letter = /^[A-Za-z\u00c0-\u017f]/.test(w) ? w.normalize("NFD")[0].toUpperCase() : "", P = d.solid, S = global.ui_scale;
    const ground = P.dark ? P.PAGE : P.hue === "vellum" ? P.INK : P.RULE;      // on the dark side the leaves are printed, not the ground
    const l = new St.Label({ text: letter || "❧", style: letter ? `font-family: 'Scriptorium Initials'; font-size: ${size}px; color: ${ground};` : `${TEXT} font-size: ${size * .6}px; color: ${P.RUB};` });
    return new St.Bin({ width: size * S, height: size * S, style: `background-color: ${letter && P.dark ? P.RULE : P.PAGE};`, child: l, x_align: St.Align.MIDDLE, y_align: St.Align.MIDDLE });
}

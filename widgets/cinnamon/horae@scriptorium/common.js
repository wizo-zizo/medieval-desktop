// Shared by the three Scriptorium desklets.
const { St, Gio, GLib, Clutter, Pango, Cinnamon } = imports.gi;
const Main = imports.ui.main;
const PopupMenu = imports.ui.popupMenu;
// one constant per line: Cinnamon exports only the first name of a list
const LIGHT = { INK: "#1d1714", DIM: "#6d6152", OFF: "#a3977f", RUB: "#8e2a1e", PAGE: "#efe7d4", TINT: "#e6dbc2", RULE: "#1d1714", THIN: "#6d6152", STRONG: "#40362e", dark: false, blue: false };
const DARK = { INK: "#e6dac2", DIM: "#a3957c", OFF: "#8a7d68", RUB: "#d8755f", PAGE: "#1b1714", TINT: "#2b241e", RULE: "#7d6f55", THIN: "#51483b", STRONG: "#cfc2a8", dark: true, blue: false };
const BLUE = { INK: "#14234a", DIM: "#56658a", OFF: "#8fa0c2", RUB: "#1f4fa8", PAGE: "#eef2f8", TINT: "#dbe4f1", RULE: "#1d3a7a", THIN: "#7f90b5", STRONG: "#2f4170", dark: false, blue: true };
const NIGHT = { INK: "#ebe6d6", DIM: "#9fabc4", OFF: "#6d7ca0", RUB: "#d9b65e", PAGE: "#0f1a33", TINT: "#1a294a", RULE: "#93804f", THIN: "#3a4a70", STRONG: "#c9d2e4", dark: true, blue: true };
const mix = (P, hex, a) => `rgba(${[1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16)).join(",")},${a})`;
// see-through paper: the paler inks are made stronger, and the letters get a soft edge in the colour of the paper
function sheer(P, body) {
    return Object.assign({}, P, { DIM: P.STRONG, OFF: P.DIM, PAGE: mix(P, P.PAGE, body), TINT: mix(P, P.TINT, body), RULE: body ? P.RULE : "transparent", THIN: body ? P.THIN : "transparent", EDGE: P.PAGE, HALO: ` text-shadow: 0px 0px 4px ${mix(P, P.PAGE, .95)};` });
}
const TEXT = "font-family: 'Scriptorium Garamond', serif;";
const HEAD = "font-family: 'Scriptorium Textura', serif; font-weight: normal;";

// Keeps a desklet's look: its inks (P), its size (W, H), how much everything is scaled (k) and which of its layouts it takes (way).
// Calls build() whenever one of them changes; build() makes desklet.sheet. ways() lists the layouts as [width, height] at the normal size.
function frame(desklet, settings, ways, build) {
    const desk = new Gio.Settings({ schema_id: "org.cinnamon.desktop.interface" });
    // where the system has it, the "prefer dark" switch counts too: not every dark theme has "dark" in its name
    const portal = Gio.SettingsSchemaSource.get_default().lookup("org.x.apps.portal", true) ? new Gio.Settings({ schema_id: "org.x.apps.portal" }) : null;
    const night = () => /dark/i.test(desk.get_string("gtk-theme")) || !!(portal && portal.get_string("color-scheme") === "prefer-dark");
    const holder = new St.Widget({ layout_manager: new Clutter.BinLayout(), reactive: true, track_hover: true }); desklet.setContent(holder);
    const size = () => { const w = ways(); return desklet.size && desklet.size[0] ? desklet.size : w[0]; };
    const fit = (w, h) => { const f = ways().map(q => Math.min(w / q[0], h / q[1])), k = Math.max(...f); return [k, f.indexOf(k)]; };
    let was = "";
    const set = (force) => {
        const dark = desklet.tone === "dark" || (desklet.tone !== "light" && night()), blue = desklet.palette === "marian" || (desklet.palette !== "vellum" && /marian/i.test(desk.get_string("gtk-theme")));
        const base = blue ? (dark ? NIGHT : BLUE) : dark ? DARK : LIGHT, [w, h] = size(), now = [dark, blue, desklet.clear, desklet.paper, w, h].join();
        if (force !== true && now === was) return;
        was = now; desklet.solid = base; desklet.P = desklet.clear ? sheer(base, desklet.paper / 100) : base; desklet.W = w; desklet.H = h; [desklet.k, desklet.way] = fit(w, h);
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
        Main.uiGroup.add_actor(box); box.set_position(Math.round(ox), Math.round(oy)); box.set_size(desklet.W * S, desklet.H * S);
        pull = { x, y, w: desklet.W, h: desklet.H, box };
        watch = global.stage.connect("captured-event", (stage, ev) => {
            const t = ev.type();
            if (t === Clutter.EventType.MOTION) {
                const [mx, my] = ev.get_coords(); let w = Math.max(60, pull.w + (mx - pull.x) / S), h = Math.max(40, pull.h + (my - pull.y) / S); const [k] = fit(w, h);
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
// The paper with its double rule. px() turns a size into one at the scale of the desklet.
function sheet(P, w, h, pad) {
    const outer = new St.Bin({ reactive: true, x_fill: true, y_fill: true, style: `background-color: ${P.PAGE}; border: 1px solid ${P.RULE}; padding: 2px;` });
    const inner = new St.BoxLayout({ vertical: true, style: `border: 1px solid ${P.THIN}; padding: ${pad};` });
    outer.set_size(w * global.ui_scale, h * global.ui_scale); outer.set_child(inner);
    return [outer, inner];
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
    const l = new St.Label({ text: text || "", style });
    l.clutter_text.set_line_wrap(!!wrap); l.clutter_text.set_line_wrap_mode(Pango.WrapMode.WORD); l.clutter_text.set_ellipsize(wrap ? Pango.EllipsizeMode.NONE : Pango.EllipsizeMode.END);
    if (wrap) l.clutter_text.set_line_alignment(Pango.Alignment.CENTER);
    return l;
}
function button(child, name, act) {
    const b = new St.Button({ child, x_fill: true, reactive: true, can_focus: true, track_hover: true, accessible_name: name });
    b.connect("clicked", act);
    return b;
}
function bin() {
    const own = GLib.build_filenamev([GLib.get_home_dir(), ".local", "bin", "horae"]);
    return GLib.file_test(own, GLib.FileTest.IS_EXECUTABLE) ? own : (GLib.find_program_in_path("horae") || own);
}
// Runs the horae command and hands back its JSON. Nothing stays resident between calls.
function ask(args, done) {
    try {
        const p = Gio.Subprocess.new([bin(), "json"].concat(args), Gio.SubprocessFlags.STDOUT_PIPE | Gio.SubprocessFlags.STDERR_PIPE);
        p.communicate_utf8_async(null, null, (s, res) => {
            let out = null, err = "";
            try { const r = s.communicate_utf8_finish(res); err = (r[2] || "").trim().split("\n").pop(); out = JSON.parse(r[1]); } catch (e) { err = err || String(e.message); }
            done(out, err);
        });
    } catch (e) { done(null, "horae is not installed"); }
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
    const ground = P.dark ? P.PAGE : P.blue ? P.RULE : P.INK;      // on the dark side the leaves are printed, not the ground
    const l = new St.Label({ text: letter || "❧", style: letter ? `font-family: 'Scriptorium Initials'; font-size: ${size}px; color: ${ground};` : `${TEXT} font-size: ${size * .6}px; color: ${P.RUB};` });
    return new St.Bin({ width: size * S, height: size * S, style: `background-color: ${letter && P.dark ? P.RULE : P.PAGE};`, child: l, x_align: St.Align.MIDDLE, y_align: St.Align.MIDDLE });
}

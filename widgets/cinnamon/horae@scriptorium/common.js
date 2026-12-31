// Shared by the three Scriptorium desklets.
const { St, Gio, GLib, Clutter, Pango } = imports.gi;
// one constant per line: Cinnamon exports only the first name of a list
const LIGHT = { INK: "#1d1714", DIM: "#6d6152", OFF: "#a3977f", RUB: "#8e2a1e", PAGE: "#efe7d4", TINT: "#e6dbc2", RULE: "#1d1714", THIN: "#6d6152" };
const DARK = { INK: "#e6dac2", DIM: "#a3957c", OFF: "#8a7d68", RUB: "#d8755f", PAGE: "#1b1714", TINT: "#2b241e", RULE: "#7d6f55", THIN: "#51483b" };
const TEXT = "font-family: 'Scriptorium Garamond', serif;";
const HEAD = "font-family: 'Scriptorium Textura', serif; font-weight: normal;";

// Gives the desklet its inks in P and calls build(); again whenever the desktop, or the desklet's own setting, turns light or dark.
function inks(desklet, settings, build) {
    const desk = new Gio.Settings({ schema_id: "org.cinnamon.desktop.interface" });
    // where the system has it, the "prefer dark" switch counts too: not every dark theme has "dark" in its name
    const portal = Gio.SettingsSchemaSource.get_default().lookup("org.x.apps.portal", true) ? new Gio.Settings({ schema_id: "org.x.apps.portal" }) : null;
    const night = () => /dark/i.test(desk.get_string("gtk-theme")) || !!(portal && portal.get_string("color-scheme") === "prefer-dark");
    const set = () => {
        const p = desklet.tone === "dark" || (desklet.tone !== "light" && night()) ? DARK : LIGHT;
        if (p === desklet.P) return;
        const old = desklet.sheet; desklet.P = p; build(); if (old) old.destroy();
    };
    settings.bind("theme", "tone", set); const id = desk.connect("changed::gtk-theme", set); const pid = portal && portal.connect("changed::color-scheme", set); set();
    return () => { desk.disconnect(id); if (portal) portal.disconnect(pid); };
}
function sheet(P, width, spacing) {
    const outer = new St.Bin({ reactive: true, x_fill: true, y_fill: true, style: `background-color: ${P.PAGE}; border: 1px solid ${P.RULE}; padding: 2px; width: ${width}px;` });
    const inner = new St.BoxLayout({ vertical: true, style: `border: 1px solid ${P.THIN}; padding: 12px 16px; spacing: ${spacing || 0}px;` });
    outer.set_child(inner);
    return [outer, inner];
}
const rgb = (c, h) => c.setSourceRGB(...[1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255));
const shade = (P, day) => P === DARK ? day.hexDark : day.hex;
// A bookmark ribbon in the colour of the day. Black on the dark sheet is drawn with a thin edge, so it can be seen.
function ribbon(P, day, width, height) {
    const a = new St.DrawingArea({ width, height, reactive: false, accessible_name: day.color });
    a.connect("repaint", () => {
        const c = a.get_context(), [w, h] = a.get_surface_size();
        c.moveTo(.5, 0); c.lineTo(.5, h - .5); c.lineTo(w / 2, h - w * .8); c.lineTo(w - .5, h - .5); c.lineTo(w - .5, 0);
        rgb(c, shade(P, day)); c.fillPreserve();
        if (P === DARK && day.color === "black") { rgb(c, P.RULE); c.setLineWidth(1); c.stroke(); } else c.newPath();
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

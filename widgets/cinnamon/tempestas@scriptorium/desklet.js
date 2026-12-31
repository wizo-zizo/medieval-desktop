const Desklet = imports.ui.desklet, Settings = imports.ui.settings;
const { St, Gio, GLib, Clutter } = imports.gi;
const C = require("./common");
const CONF = GLib.build_filenamev([GLib.get_user_config_dir(), "scriptorium", "weather.json"]);

class Tempestas extends Desklet.Desklet {
    constructor(meta, id) {
        super(meta, id);
        this.metadata["prevent-decorations"] = true; this._updateDecoration();
        this.dir = meta.path; this.wait = 0; this.sky = null; this.error = "";
        this.settings = new Settings.DeskletSettings(this, meta.uuid, id);
        this.settings.bind("place", "place", () => this.named()); this.settings.bind("tale", "tale", () => this.look.redo());
        this.look = C.frame(this, this.settings, () => [[330, 322], [610, 190]], () => this.build());      // one column, or two when it lies flat
        // the town can also be named with the command or in the Scriptorium window
        this.watch = Gio.File.new_for_path(CONF).monitor_file(Gio.FileMonitorFlags.NONE, null);
        this.watch.connect("changed", (m, f, o, e) => { if ([Gio.FileMonitorEvent.CHANGES_DONE_HINT, Gio.FileMonitorEvent.CREATED, Gio.FileMonitorEvent.DELETED, Gio.FileMonitorEvent.RENAMED].includes(e)) this.later(1, () => this.load()); });
        this.clock = GLib.timeout_add_seconds(GLib.PRIORITY_LOW, 1800, () => { this.load(); return GLib.SOURCE_CONTINUE; });
        this.unwatch = C.watch(C.HORAE, () => this.load());
        this.load();
    }
    later(s, act) { if (this.wait) GLib.source_remove(this.wait); this.wait = GLib.timeout_add_seconds(GLib.PRIORITY_DEFAULT, s, () => { this.wait = 0; act(); return GLib.SOURCE_REMOVE; }); }
    // the setting changes with every letter typed, so it waits until the name is finished
    named() { const p = (this.place || "").trim(); if (p.length > 1) this.later(2, () => C.tell(["tempestas", "place", p], (o, e) => { if (this.gone) return; if (e) { this.error = e.replace(/^tempestas: /, ""); this.sky = null; this.look.redo(); } else this.load(); })); }
    load() { C.ask([], (r, e) => { if (this.gone) return; this.unset = !!(r && r.unset); if (r && !r.error) { this.sky = r; this.error = ""; } else { this.error = r ? r.error : e; if (this.unset) this.sky = null; else this.later(180, () => this.load()); } this.look.redo(); }, "tempestas"); }
    icon(kind, size, colour) { return new St.Icon({ gicon: new Gio.FileIcon({ file: Gio.File.new_for_path(`${this.dir}/sky/${kind}-symbolic.svg`) }), icon_type: St.IconType.SYMBOLIC, icon_size: Math.round(size * this.k), style: `color: ${colour};` }); }
    build() {
        const P = this.P, z = v => C.px(this, v), H = P.HALO || "", s = this.sky, flat = this.way === 1; let box;
        const say = (t, size, colour, more, wrap) => C.label(t, `${C.TEXT} font-size: ${z(size)}; color: ${colour};${more || ""}${H}`, wrap);
        [this.sheet, box] = C.sheet(this, P, this.W, this.H, z(10));
        if (!s) {
            const col = new St.BoxLayout({ vertical: true, style: `spacing: ${z(6)};` });
            col.add(this.icon("cock", flat ? 72 : 110, P.INK), { x_fill: false, x_align: St.Align.MIDDLE });
            col.add(C.label("Tempestas", `${C.HEAD} font-size: ${z(22)}; color: ${P.RUB}; text-align: center;${H}`), { x_fill: true });
            col.add(say(this.unset || !this.error ? "Click here and name a town." : this.error, 16, P.INK, " text-align: center;", true), { x_fill: true });
            box.add(C.button(col, "Name a town", () => this.configureDesklet()), { expand: true, x_fill: true, y_fill: false });
            return;
        }
        box.vertical = !flat; box.style += ` spacing: ${z(flat ? 16 : 6)};`;
        const left = new St.BoxLayout({ vertical: true, style: `spacing: ${z(7)};` }), right = new St.BoxLayout({ vertical: true, style: `spacing: ${z(4)};` });
        box.add(left, { expand: true, x_fill: true, y_fill: false }); box.add(right, { expand: flat, x_fill: true, y_fill: false });
        if (flat) for (const b of [left, right]) b.set_width(Math.floor((this.W - 40 * this.k) / 2) * global.ui_scale);
        const head = new St.BoxLayout({ style: `spacing: ${z(12)};` }); left.add(head, { x_fill: true });
        // the woodcut of the day's sky
        const D = this.solid, ground = D.dark ? D.PAGE : D.hue === "vellum" ? D.INK : D.RULE, cut = new St.Bin({ style: `background-color: ${ground}; border: 1px solid ${D.dark ? D.RULE : D.PAGE}; padding: ${z(8)};`, child: this.icon(s.kind, 70, D.dark ? D.RUB : D.PAGE) });
        head.add(new St.Bin({ style: `border: 1px solid ${D.RULE}; background-color: ${ground}; padding: 2px;`, child: cut }), { y_fill: false });
        const words = new St.BoxLayout({ vertical: true }); head.add(words, { expand: true, x_fill: true, y_fill: false });
        words.add(C.label(s.place, `${C.HEAD} font-size: ${z(23)}; color: ${P.RUB};${H}`), { x_fill: true });
        const row = new St.BoxLayout({ style: `spacing: ${z(9)};` }); row.add(say(s.temp + "°", 42, P.INK)); row.add(say(`${s.low}° – ${s.high}°`, 15, P.DIM), { y_fill: false }); words.add(row, { x_fill: true });
        words.add(say(s.sky, 16, P.INK), { x_fill: true });
        if (this.tale) left.add(say(s.tale, 16, P.INK, " font-style: italic;", true), { x_fill: true });
        const band = () => { if (P.RULE !== "transparent") right.add(C.band(this, 10), { x_fill: true }); };
        band(); const days = new St.BoxLayout(); right.add(days, { x_fill: true });
        for (const d of s.days) {
            const c = new St.BoxLayout({ vertical: true }); days.add(c, { expand: true, x_fill: false });
            for (const a of [say(d.day, 13, P.DIM), this.icon(d.kind, 32, P.INK), say(`${d.low}°  ${d.high}°`, 14, P.INK)]) c.add(a, { x_fill: false, x_align: St.Align.MIDDLE });
        }
        band(); for (const t of [s.wind, `${s.rain}    ${s.sun}`]) right.add(say(t, 13, P.DIM, " text-align: center;"), { x_fill: true });
    }
    on_desklet_removed() { this.gone = true; this.unwatch(); this.look.stop(); this.watch.cancel(); GLib.source_remove(this.clock); if (this.wait) GLib.source_remove(this.wait); this.settings.finalize(); }
}
function main(meta, id) { return new Tempestas(meta, id); }

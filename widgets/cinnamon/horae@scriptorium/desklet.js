const Desklet = imports.ui.desklet, Settings = imports.ui.settings;
const { St, Gio, GLib, Clutter } = imports.gi;
const C = require("./common");
const LANGS = [["la", "Latine"], ["en", "English"], ["pt", "Português"]];

class Horae extends Desklet.Desklet {
    constructor(meta, id) {
        super(meta, id);
        this.metadata["prevent-decorations"] = true; this._updateDecoration();
        this.settings = new Settings.DeskletSettings(this, meta.uuid, id);
        this.settings.bind("languages", "stored", () => this.draw());
        this.stamp = "";
        this.unwatch = C.inks(this, this.settings, () => { [this.sheet, this.box] = C.sheet(this.P, 270); this.setContent(this.sheet); this.draw(); });
        // one string comparison a minute; the command runs only when an hour or the day turns
        this.stop = C.everyMinute(() => {
            const n = new Date(), t = `${String(n.getHours()).padStart(2, "0")}:${String(n.getMinutes()).padStart(2, "0")}`;
            const s = C.day(n) + " " + (this.now ? this.now.hours.filter(h => h.start && h.start <= t).length : -1);
            if (s === this.stamp && this.now) return;
            this.stamp = s;
            C.ask(["now"], (r, e) => { this.now = r || this.now; this.error = e; this.draw(); });
        });
    }
    get langs() { const s = (this.stored || "").split(",").filter(x => x); return s.length ? s : (this.now ? this.now.languages : ["la"]); }
    toggle(l) {
        const s = this.langs.filter(x => x !== l);
        if (s.length === this.langs.length) s.push(l);
        if (s.length) { this.settings.setValue("languages", s.join(",")); this.draw(); }
    }
    read(key) {
        const reader = GLib.build_filenamev([GLib.get_home_dir(), ".local", "bin", "horae-reader"]);
        try { Gio.Subprocess.new([reader, key, this.langs.join(","), this.tone], Gio.SubprocessFlags.NONE); } catch (e) { global.logError(e); }
    }
    draw() {
        if (this.gone) return;
        const b = this.box, L = this.langs, n = this.now; b.destroy_all_children();
        b.add(C.label(n ? n.title : (this.error || ""), `${C.TEXT} font-size: 15px; color: ${this.P.INK}; text-align: center;`, true), { x_fill: true });
        if (n) {
            b.add(C.label([n.rank, n.date[L[0]]].filter(x => x).join(" · "), `${C.TEXT} font-size: 12px; color: ${this.P.DIM}; text-align: center; padding-bottom: 8px;`), { x_align: St.Align.MIDDLE, x_fill: false });
            n.hours.forEach((h, i) => {
                const here = i === n.index, tone = here ? this.P.RUB : this.P.INK;
                const row = new St.BoxLayout(), name = C.label((here ? "❧ " : "") + h[L[0]], `${C.HEAD} font-size: 18px; color: ${tone};`);
                row.add(name, { expand: true, x_fill: true, y_fill: false });
                row.add(C.label(h.start, `${C.TEXT} font-size: 14px; color: ${here ? this.P.RUB : this.P.DIM};`), { y_fill: false });
                const btn = C.button(row, h[L[0]], () => this.read(h.key));
                btn.style = `padding: 4px 0;${i === 8 ? ` border-top: 1px solid ${this.P.DIM}; margin-top: 5px;` : ""}`;
                btn.connect("notify::hover", () => { name.style = `${C.HEAD} font-size: 18px; color: ${btn.hover ? this.P.RUB : tone};`; });
                b.add(btn, { x_fill: true });
            });
        }
        const row = new St.BoxLayout({ style: "spacing: 14px; padding-top: 6px;" });
        for (const [k, t] of LANGS) {
            const on = L.includes(k);
            row.add(C.button(C.label(t, `${C.TEXT} font-size: 13px; color: ${on ? this.P.INK : this.P.OFF};${on ? " text-decoration: underline;" : ""}`), t, () => this.toggle(k)));
        }
        b.add(row, { x_align: St.Align.MIDDLE, x_fill: false });
    }
    on_desklet_removed() { this.gone = true; this.stop(); this.unwatch(); this.settings.finalize(); }
}
function main(meta, id) { return new Horae(meta, id); }

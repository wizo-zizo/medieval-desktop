const Desklet = imports.ui.desklet, Tooltips = imports.ui.tooltips, Settings = imports.ui.settings;
const { St, Pango } = imports.gi, PangoCairo = imports.gi.PangoCairo;
const C = require("./common");
const LETTERS = { la: ["II", "III", "IV", "V", "VI", "S", "D"], en: ["M", "T", "W", "T", "F", "S", "S"], pt: ["2ª", "3ª", "4ª", "5ª", "6ª", "S", "D"] };
const NUM = "XII I II III IV V VI VII VIII IX X XI".split(" ");
const rgb = (c, h) => c.setSourceRGB(...[1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255));

class Clock extends Desklet.Desklet {
    constructor(meta, id) {
        super(meta, id);
        this.metadata["prevent-decorations"] = true; this._updateDecoration();
        this.offset = 0; this.tips = [];
        this.settings = new Settings.DeskletSettings(this, meta.uuid, id);
        this.unwatch = C.inks(this, this.settings, () => this.build());
        this.stop = C.everyMinute(() => {
            this.dial.queue_repaint();
            const t = C.day(new Date()); if (t === this.today) return;
            this.today = t; this.load();
            C.ask(["now"], r => { if (!r || this.gone) return; this.info = r; this.fill(); });
        });
    }
    build() {
        [this.sheet, this.box] = C.sheet(this.P, 280);
        this.dial = new St.DrawingArea({ width: 236, height: 236 });
        this.dial.connect("repaint", a => this.paint(a));
        this.box.add(this.dial, { x_align: St.Align.MIDDLE, x_fill: false });
        this.date = C.label("", `${C.TEXT} font-size: 15px; color: ${this.P.INK}; padding-top: 6px; text-align: center;`); this.box.add(this.date, { x_fill: true });
        this.feast = C.label("", `${C.TEXT} font-size: 14px; font-style: italic; color: ${this.P.RUB}; text-align: center;`, true); this.box.add(this.feast, { x_fill: true });
        this.cal = new St.BoxLayout({ vertical: true, style: `border-top: 1px solid ${this.P.DIM}; margin-top: 6px; padding-top: 4px;` }); this.box.add(this.cal, { x_fill: true });
        this.setContent(this.sheet);
        this.fill();
    }
    fill() {
        if (!this.info) return;
        this.lang = this.info.languages[0]; this.date.text = this.info.date[this.lang]; this.feast.text = this.info.title; this.draw();
    }
    paint(area) {
        const c = area.get_context(), [w] = area.get_surface_size(), r = w / 2 - 1, n = new Date();
        c.translate(w / 2, w / 2); c.setLineWidth(1); rgb(c, this.P.INK);
        for (const q of [1, .735]) { c.arc(0, 0, r * q, 0, 2 * Math.PI); c.stroke(); }
        for (let i = 0; i < 60; i++) { c.save(); c.rotate(i * Math.PI / 30); c.moveTo(0, -r); c.lineTo(0, -r * (i % 5 ? .965 : .94)); c.stroke(); c.restore(); }
        const lay = PangoCairo.create_layout(c), f = Pango.FontDescription.from_string("Scriptorium Garamond"); f.set_absolute_size(r * .165 * Pango.SCALE); lay.set_font_description(f);
        NUM.forEach((t, i) => { c.save(); c.rotate(i * Math.PI / 6); lay.set_text(t, -1); const [lw, lh] = lay.get_pixel_size(); c.moveTo(-lw / 2, -r * .845 - lh / 2); PangoCairo.show_layout(c, lay); c.restore(); });
        const m = n.getMinutes(), h = n.getHours() % 12 + m / 60;
        const hand = (a, l, s) => { c.save(); c.rotate(a); c.moveTo(-s * .35, r * .1); c.lineTo(-s, -l * .6); c.lineTo(0, -l); c.lineTo(s, -l * .6); c.lineTo(s * .35, r * .1); c.closePath(); c.fill(); c.restore(); };
        hand(h * Math.PI / 6, r * .46, r * .035); hand(m * Math.PI / 30, r * .68, r * .023);
        rgb(c, this.P.RUB); c.arc(0, 0, r * .03, 0, 2 * Math.PI); c.fill(); c.$dispose();
    }
    load() {
        const d = new Date(); d.setDate(1); d.setMonth(d.getMonth() + this.offset);
        C.ask(["month", C.day(d).slice(0, 7)], r => { if (this.gone) return; this.month = r; this.draw(); });
    }
    turn(by) { this.offset = by ? this.offset + by : 0; this.load(); }
    draw() {
        if (!this.month || !this.lang) return;
        this.tips.forEach(t => t.destroy()); this.tips = []; this.cal.destroy_all_children();
        const head = new St.BoxLayout(), arrow = (t, by, name) => C.button(C.label(t, `${C.TEXT} font-size: 20px; color: ${this.P.INK}; padding: 0 6px;`), name, () => this.turn(by));
        head.add(arrow("‹", -1, "Previous month"));
        head.add(C.button(C.label(this.month.names[this.lang], `${C.HEAD} font-size: 18px; color: ${this.P.INK}; text-align: center;`), "This month", () => this.turn(0)), { expand: true, x_fill: false, x_align: St.Align.MIDDLE });
        head.add(arrow("›", 1, "Next month")); this.cal.add(head, { x_fill: true });
        const cell = (t, col, size, extra) => new St.Bin({ reactive: true, track_hover: true, width: 34, height: 22, style: extra || "", child: C.label(t, `${C.TEXT} font-size: ${size}px; color: ${col};`) });
        let row = new St.BoxLayout(); LETTERS[this.lang].forEach((t, i) => row.add(cell(t, i === 6 ? this.P.RUB : this.P.DIM, 12))); this.cal.add(row, { x_fill: false, x_align: St.Align.MIDDLE });
        row = new St.BoxLayout(); for (let i = 0; i < this.month.first; i++) row.add(cell("", this.P.INK, 15));
        const now = this.offset === 0 ? new Date().getDate() : 0;
        for (const d of this.month.days) {
            if (row.get_n_children() === 7) { this.cal.add(row, { x_fill: false, x_align: St.Align.MIDDLE }); row = new St.BoxLayout(); }
            const c = cell(String(d.n), d.red ? this.P.RUB : this.P.INK, 15, d.n === now ? `border: 1px solid ${this.P.INK};` : ""); row.add(c);
            if (d.title) this.tips.push(new Tooltips.Tooltip(c, d.title + (d.rank ? "\n" + d.rank : "")));
        }
        while (row.get_n_children() < 7) row.add(cell("", this.P.INK, 15));
        this.cal.add(row, { x_fill: false, x_align: St.Align.MIDDLE });
    }
    on_desklet_removed() { this.gone = true; this.stop(); this.unwatch(); this.settings.finalize(); this.tips.forEach(t => t.destroy()); }
}
function main(meta, id) { return new Clock(meta, id); }

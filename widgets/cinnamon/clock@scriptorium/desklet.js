const Desklet = imports.ui.desklet, Tooltips = imports.ui.tooltips, Settings = imports.ui.settings;
const { St, Pango } = imports.gi, PangoCairo = imports.gi.PangoCairo;
const C = require("./common");
const rgb = C.rgb;
const LETTERS = { la: ["II", "III", "IV", "V", "VI", "S", "D"], en: ["M", "T", "W", "T", "F", "S", "S"], pt: ["2ª", "3ª", "4ª", "5ª", "6ª", "S", "D"] };
const NONE = { la: "Hic dies in libro deest", en: "No texts for this day", pt: "Sem textos para este dia" };
const NUM = "XII I II III IV V VI VII VIII IX X XI".split(" ");

class Clock extends Desklet.Desklet {
    constructor(meta, id) {
        super(meta, id);
        this.metadata["prevent-decorations"] = true; this._updateDecoration();
        this.offset = 0; this.tips = [];
        this.settings = new Settings.DeskletSettings(this, meta.uuid, id);
        this.settings.bind("clock", "dialed", () => { const old = this.sheet; this.build(); old.destroy(); });
        this.unwatch = C.inks(this, this.settings, () => this.build());
        this.stop = C.everyMinute(() => {
            if (this.dialed) this.dial.queue_repaint();
            const t = C.day(new Date()); if (t === this.today) return;
            this.today = t; this.picked = null; this.load();
            C.ask(["now"], r => { if (!r || this.gone) return; this.info = r; this.fill(); });
        });
    }
    build() {
        [this.sheet, this.box] = C.sheet(this.P, 280);
        if (this.dialed) {
            this.dial = new St.DrawingArea({ width: 236, height: 236 });
            this.dial.connect("repaint", a => this.paint(a));
            this.box.add(this.dial, { x_align: St.Align.MIDDLE, x_fill: false });
        }
        this.date = C.label("", `${C.TEXT} font-size: 15px; color: ${this.P.INK}; padding-top: ${this.dialed ? 6 : 0}px; text-align: center;`); this.box.add(this.date, { x_fill: true });
        this.feast = C.label("", `${C.TEXT} font-size: 14px; font-style: italic; color: ${this.P.RUB}; text-align: center;`, true); this.box.add(new St.Bin({ child: this.feast, x_fill: true, y_align: St.Align.MIDDLE, style: "min-height: 36px;" }), { x_fill: true });
        this.rank = C.label("", `${C.TEXT} font-size: 12px; color: ${this.P.DIM}; text-align: center;`); this.box.add(this.rank, { x_fill: true });
        this.cal = new St.BoxLayout({ vertical: true, style: `border-top: 1px solid ${this.P.DIM}; margin-top: 6px; padding-top: 4px;` }); this.box.add(this.cal, { x_fill: true });
        this.setContent(this.sheet);
        this.fill();
    }
    fill() {
        if (!this.info) return;
        this.lang = this.info.languages[0]; this.tell(); this.draw();
    }
    tell() { const d = this.picked || this.info; this.date.text = d.date[this.lang]; this.feast.text = d.title || NONE[this.lang]; this.rank.text = d.rank; }
    // shows the feast of a day in the calendar; today again if that is the one, or without a day
    pick(day) {
        this.picked = day && !(this.offset === 0 && day.n === new Date().getDate()) ? Object.assign({ month: this.month.names.la }, day) : null;
        this.tell(); this.mark();
    }
    mark() {
        const now = this.offset === 0 ? new Date().getDate() : 0, p = this.picked && this.picked.month === this.month.names.la ? this.picked.n : 0;
        for (const [n, c] of this.cells) c.style = n === p ? `border: 1px solid ${this.P.RUB}; background-color: ${this.P.TINT};` : n === now ? `border: 1px solid ${this.P.INK};` : "";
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
    turn(by) { this.offset = by ? this.offset + by : 0; if (!by) { this.picked = null; this.tell(); } this.load(); }
    draw() {
        if (!this.month || !this.lang) return;
        this.tips.forEach(t => t.destroy()); this.tips = []; this.cells = []; this.cal.destroy_all_children();
        const head = new St.BoxLayout(), arrow = (t, by, name) => C.button(C.label(t, `${C.TEXT} font-size: 20px; color: ${this.P.INK}; padding: 0 6px;`), name, () => this.turn(by));
        head.add(arrow("‹", -1, "Previous month"));
        head.add(C.button(C.label(this.month.names[this.lang], `${C.HEAD} font-size: 18px; color: ${this.P.INK}; text-align: center;`), "This month", () => this.turn(0)), { expand: true, x_fill: false, x_align: St.Align.MIDDLE });
        head.add(arrow("›", 1, "Next month")); this.cal.add(head, { x_fill: true });
        const cell = (t, col, size) => new St.Bin({ width: 34, height: 25, child: C.label(t, `${C.TEXT} font-size: ${size}px; color: ${col};`) });
        let row = new St.BoxLayout(); LETTERS[this.lang].forEach((t, i) => row.add(cell(t, i === 6 ? this.P.RUB : this.P.DIM, 12))); this.cal.add(row, { x_fill: false, x_align: St.Align.MIDDLE });
        row = new St.BoxLayout(); for (let i = 0; i < this.month.first; i++) row.add(cell("", this.P.INK, 15));
        for (const d of this.month.days) {
            if (row.get_n_children() === 7) { this.cal.add(row, { x_fill: false, x_align: St.Align.MIDDLE }); row = new St.BoxLayout(); }
            const c = C.button(C.label(String(d.n), `${C.TEXT} font-size: 15px; color: ${d.red ? this.P.RUB : this.P.INK};`), `${d.date[this.lang]}, ${d.title}`, () => this.pick(d));
            c.set_size(34, 25); c.x_fill = false; c.y_fill = false; row.add(c); this.cells.push([d.n, c]);
            if (d.title) {      // the colour of the day
                const hollow = this.P === C.DARK && d.color === "black", l = c.get_child(), v = new St.BoxLayout({ vertical: true }); c.set_child(null); v.add(l, { x_fill: false, x_align: St.Align.MIDDLE });
                v.add(new St.Bin({ width: 12, height: hollow ? 3 : 2, style: `background-color: ${C.shade(this.P, d)};${hollow ? ` border: 1px solid ${this.P.RULE};` : ""}` }), { x_fill: false, x_align: St.Align.MIDDLE }); c.set_child(v);
            }
            if (d.title) this.tips.push(new Tooltips.Tooltip(c, d.title + (d.rank ? "\n" + d.rank : "")));
        }
        while (row.get_n_children() < 7) row.add(cell("", this.P.INK, 15));
        this.cal.add(row, { x_fill: false, x_align: St.Align.MIDDLE }); this.mark();
    }
    on_desklet_removed() { this.gone = true; this.stop(); this.unwatch(); this.settings.finalize(); this.tips.forEach(t => t.destroy()); }
}
function main(meta, id) { return new Clock(meta, id); }

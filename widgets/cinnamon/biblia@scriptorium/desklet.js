const Desklet = imports.ui.desklet, Settings = imports.ui.settings, Main = imports.ui.main, PopupMenu = imports.ui.popupMenu;
const { St, GLib, Clutter, Pango } = imports.gi, PangoCairo = imports.gi.PangoCairo;
const C = require("./common");
const bytes = t => unescape(encodeURIComponent(t)).length;

class Biblia extends Desklet.Desklet {
    constructor(meta, id) {
        super(meta, id);
        this.metadata["prevent-decorations"] = true; this._updateDecoration();
        this.page = null; this.books = []; this.error = ""; this.choosing = null; this.timer = 0;
        this.settings = new Settings.DeskletSettings(this, meta.uuid, id);
        this.settings.bind("book", "book"); this.settings.bind("chapter", "chapter"); this.settings.bind("stay", "stay"); this.settings.bind("remarks", "remarks");
        this.settings.bind("translation", "translation", () => this.load()); this.settings.bind("letters", "letters", () => this.look.redo());
        for (const k of ["passing", "every"]) this.settings.bind(k, k, () => this.plan());
        this.look = C.frame(this, this.settings, () => [[540, 420]], () => this.build(), true);
        const now = new PopupMenu.PopupMenuItem("Show a verse now"); now.connect("activate", () => this.pass(false, true)); this._menu.addMenuItem(now);
        this.passes = new PopupMenu.PopupSwitchMenuItem("Passing verses", !!this.passing); this.passes.connect("toggled", (i, on) => { this.settings.setValue("passing", on); this.passing = on; this.plan(true); }); this._menu.addMenuItem(this.passes);
        this.unwatch = C.watch(C.HORAE, () => this.load());
        this.load(); this.plan(true);
    }
    ask(args, done) { C.ask(args.concat(this.translation ? ["-l", this.translation] : []), (r, e) => { if (!this.gone) done(r, e); }, "biblia"); }
    load() { this.ask(["books"], r => { if (r) this.books = r.books; }); this.open(this.book, this.chapter); }
    open(b, k) {
        this.ask(["chapter", b, String(k)], (r, e) => {
            this.error = r ? "" : e; if (r) { this.page = r; this.choosing = null; this.book = r.book; this.chapter = r.chapter; this.settings.setValue("book", r.book); this.settings.setValue("chapter", r.chapter); }
            this.look.redo();
        });
    }
    turn(by) {
        if (!this.page) return; const k = this.page.chapter + by, i = this.books.findIndex(b => b[0] === this.page.book), n = this.books[i + by];
        if (k >= 1 && k <= this.page.chapters) this.open(this.page.book, k);
        else if (n && by > 0) this.open(n[0], 1); else if (n) this.ask(["chapter", n[0], "1"], r => { if (r) this.open(n[0], r.chapters); });
    }
    say(text, colour, size, wrap) { const l = C.label(text, `${C.TEXT} font-size: ${size || this.letters}px; color: ${colour};${this.P.HALO || ""}`, wrap); l.clutter_text.set_line_alignment(Pango.Alignment.LEFT); return l; }
    build() {
        const P = this.P, S = global.ui_scale, H = P.HALO || ""; let box;
        [this.sheet, box] = C.sheet(this, P, this.W, this.H, "8px 10px"); box.style += " spacing: 5px;";
        const head = new St.BoxLayout(), p = this.page, hover = (b, l, style) => { const set = () => l.style = `${style} color: ${b.hover ? P.RUB : P.INK};${H}`; b.connect("notify::hover", set); set(); return b; };
        const arrow = (t, by, name) => { const l = C.label(t); return hover(C.button(l, name, () => this.turn(by)), l, `${C.TEXT} font-size: 24px; padding: 0 8px;`); };
        // the book and the chapter are two things to press, each opening its own table
        const pick = (t, name, what, size) => { const l = C.label(t + " ▾"), b = C.button(l, name, () => { this.choosing = this.choosing === what || (what !== "books" && this.choosing && this.choosing !== "books") ? null : what; this.look.redo(); });
            const set = () => { const on = b.hover || (what === "books" ? this.choosing === "books" : this.choosing && this.choosing !== "books"); b.style = `border: 1px solid ${on ? P.RUB : P.THIN}; background-color: ${on ? P.TINT : "transparent"}; padding: 1px 10px;`; l.style = `${C.HEAD} font-size: ${size}px; color: ${on ? P.RUB : P.INK};${H}`; }; b.connect("notify::hover", set); set(); return b; };
        const mid = new St.BoxLayout({ style: "spacing: 6px;" }); mid.add(pick(p ? p.la : "Biblia Sacra", "Choose a book", "books", 22), { y_fill: false }); if (p && p.chapters > 1) mid.add(pick(String(p.chapter), "Choose a chapter", p, 20), { y_fill: false });
        head.add(arrow("‹", -1, "Previous chapter"), { y_fill: false }); head.add(mid, { expand: true, x_fill: false, x_align: St.Align.MIDDLE, y_fill: false }); head.add(arrow("›", 1, "Next chapter"), { y_fill: false });
        box.add(head, { x_fill: true }); if (P.RULE !== "transparent") box.add(C.band(this, 11), { x_fill: true });
        const view = new St.ScrollView({ hscrollbar_policy: St.PolicyType.NEVER, vscrollbar_policy: St.PolicyType.AUTOMATIC, enable_mouse_scrolling: true, x_fill: true, y_fill: true });
        for (const part of view.get_vscroll_bar().get_children()) part.style = part.name === "vhandle" || part instanceof St.Button ? `background-image: none; background-color: ${P.THIN}; border: 0; border-radius: 0; min-width: 7px;` : `background-image: none; background-color: transparent; border: 1px solid ${P.THIN}; border-radius: 0;`;
        const list = new St.BoxLayout({ vertical: true, style: "spacing: 4px;" }); view.add_actor(list); box.add(view, { expand: true, x_fill: true, y_fill: true });
        const wide = Math.floor(this.W - 46);      // room for the scroll bar
        if (this.choosing) this.table(list, wide);
        else if (p) this.text(list, wide, p); else if (this.error) list.add(this.say(this.error, P.INK, 0, true));
    }
    text(list, wide, p) {
        const P = this.P, S = global.ui_scale, paired = p.translation !== "la", aside = paired && wide > this.letters * 22, half = aside ? Math.floor((wide - 14) / 2) : wide, top = { y_fill: false, y_align: St.Align.START };
        const put = (a, w) => { a.set_width(w * S); return a; }, margin = Math.round(this.letters * (p.verses.length > 99 ? 1.75 : 1.3));
        // the number stands in the margin, in the second ink
        const verse = (v, t, ink) => { const b = new St.BoxLayout(); b.add(put(this.say(String(v), P.RUB, Math.round(this.letters * .85)), margin), top); b.add(put(this.say(t, ink, 0, true), half - margin), top); return put(b, half); };
        p.verses.forEach(([v, la, tr], i) => {
            const row = new St.BoxLayout({ vertical: !aside, style: `spacing: ${aside ? 14 : 1}px;` }); list.add(row, { x_fill: true });
            if (!i && la) {      // the first verse opens with an engraved capital
                const side = Math.round(this.letters * 3.1), open = new St.BoxLayout({ style: "spacing: 7px;" }), m = la.match(/^[^A-Za-z\u00c0-\u017f\u01fc-\u01ff]*[A-Za-z\u00c0-\u017f\u01fc-\u01ff]/);
                open.add(C.initial(this, la, side), top); open.add(put(this.say(m ? la.slice(m[0].length) : la, P.INK, 0, true), half - side - 7), top); row.add(put(open, half), top);
            } else row.add(verse(v, la, P.INK), top);
            if (paired && tr) row.add(verse(v, tr, P.DIM), top);
        });
    }
    // the table of books, then of chapters
    table(list, wide) {
        const P = this.P, S = global.ui_scale, all = this.choosing === "books", per = all ? Math.max(1, Math.floor(wide / 165)) : Math.max(4, Math.floor(wide / 46)), w = Math.floor((wide - 5 * (per - 1)) / per); let row;
        const items = all ? this.books.map(b => [b[1], b[0] === this.book, () => this.ask(["chapter", b[0], "1"], r => { if (!r) return; if (r.chapters === 1) return this.open(b[0], 1); this.choosing = r; this.look.redo(); })])
            : Array.from({ length: this.choosing.chapters }, (x, i) => [String(i + 1), this.choosing.book === this.book && i + 1 === this.chapter, () => this.open(this.choosing.book, i + 1)]);
        if (!all) list.add(C.label(this.choosing.la, `${C.HEAD} font-size: 20px; color: ${P.RUB};${P.HALO || ""}`));
        items.forEach(([t, here, act], i) => {
            if (i % per === 0) { row = new St.BoxLayout({ style: "spacing: 5px;" }); list.add(row); }
            const l = C.label(t, `${C.TEXT} font-size: 15px; color: ${here ? P.RUB : P.INK}; text-align: center;`), b = C.button(l, t, act), set = () => { b.style = `border: 1px solid ${here || b.hover ? P.RUB : P.THIN}; padding: 2px 4px; background-color: ${b.hover ? P.TINT : "transparent"};`; };
            b.connect("notify::hover", set); set(); b.set_width(w * S); row.add(b);
        });
    }

    // ------------------------------------------------ the passing verses, and one time in three a remark on what is happening
    // the first comes a minute or so after the widget is loaded, so it is seen that they work
    plan(first, again) {
        if (this.timer) GLib.source_remove(this.timer); this.timer = 0;
        if (this.passes) this.passes.setToggleState(!!this.passing);
        if (!this.passing || this.gone) return;
        this.timer = GLib.timeout_add_seconds(GLib.PRIORITY_LOW, first ? 60 : again ? 90 : Math.max(60, Math.round(this.every * 60 * (.6 + .8 * Math.random()))), () => {
            this.timer = 0; if (!Main.layoutManager.monitors.some(m => m.inFullscreen)) this.pass(!first && this.remarks && Math.random() < .34); this.plan(); return GLib.SOURCE_REMOVE;
        });
    }
    pass(remark, sure) { if (remark) C.ask(this.translation && this.translation !== "la" ? ["-l", this.translation] : [], r => { if (r && !this.gone) this.write({ la: r.quip, quip: true }, sure); }, "titivillus"); else this.ask(["verse"], r => { if (r) this.write(r, sure); }); }
    // where there is room, clear of the widgets and the windows; "free" says whether there was any
    room(m, w, h) {
        const boxes = []; for (const d of imports.ui.deskletManager.definitions) if (d.desklet) { const a = d.desklet.actor, [x, y] = a.get_transformed_position(); boxes.push([x, y, a.width, a.height, 3]); }
        for (const a of global.get_window_actors()) { const q = a.meta_window; if (!q || q.minimized || ![0, 3].includes(q.get_window_type()) || q.get_workspace() !== global.workspace_manager.get_active_workspace()) continue; const r = q.get_frame_rect(); boxes.push([r.x, r.y, r.width, r.height, 1]); }
        const pad = 40 * global.ui_scale, W = m.width - w - 2 * pad, H = m.height - h - 3 * pad; let best = null, least = Infinity;
        for (let i = 0; i < 120; i++) {
            const x = m.x + pad + Math.random() * Math.max(0, W), y = m.y + pad + Math.random() * Math.max(0, H); let cost = Math.min(x - m.x, m.x + m.width - x - w) / m.width * .2;
            for (const [a, b, c, d, k] of boxes) cost += k * Math.max(0, Math.min(x + w + 12, a + c) - Math.max(x - 12, a)) * Math.max(0, Math.min(y + h + 12, b + d) - Math.max(y - 12, b)) / (w * h);
            if (cost < least) { least = cost; best = [Math.round(x), Math.round(y), cost < .11]; }
        }
        return best;
    }
    // a few small lines, written word by word, left to dry, and gone again. They lie on the desktop, under the windows, without paper, and clicks go through.
    // While windows cover everything it waits for some room, unless it was asked for.
    write(v, sure) {
        this.wipe();
        const S = global.ui_scale, m = Main.layoutManager.primaryMonitor, wide = Math.round(Math.min(400 * S, m.width / 3)), edge = 5 * S, G = "Scriptorium Garamond", parts = [];
        const a = this.over = new St.DrawingArea({ reactive: false, width: wide + 2 * edge, height: 10 });
        let h = edge, words = 0;
        const add = (text, face, size, colour) => {
            const lay = a.create_pango_layout(text), f = Pango.FontDescription.from_string(face); f.set_absolute_size(size * S * Pango.SCALE); lay.set_font_description(f); lay.set_width(wide * Pango.SCALE); lay.set_wrap(Pango.WrapMode.WORD);
            const w = text.split(" "); parts.push({ lay, w, y: h, colour, from: words }); words += w.length; h += lay.get_pixel_size()[1] + 2 * S;
        };
        // by day in dark ink with a light edge, by night the other way round
        const D = this.solid, [ink, second, red, glow] = D.dark ? ["#fbf5e6", "#f4ead2", { vellum: "#ffa68f", marian: "#e8cf86", lent: "#dcb6ea", requiem: "#d5dce5" }[D.hue], [.05, .03, .02]] : [D.INK, D.STRONG, D.RUB, [.98, .96, .9]];
        add(v.la, v.quip ? G + " Italic" : "Scriptorium Textura", 20, ink);
        if (v.text) add(v.text, G + " Italic", 17, second);
        if (v.ref) add("✠ " + v.ref, G, 16, red);
        let n = 0; a.set_height(Math.ceil(h + edge));
        a.connect("repaint", () => {
            const c = a.get_context(); c.setLineJoin(1);
            for (const { lay, w, y, colour, from } of parts) {
                const k = Math.min(w.length, n - from); if (k <= 0) break;
                c.save(); c.translate(edge, y);
                if (k < w.length) { const p = lay.index_to_pos(bytes(w.slice(0, k).join(" "))), x = p.x / Pango.SCALE, t = p.y / Pango.SCALE; c.rectangle(-edge, -edge, wide + 2 * edge, t + (t > 0 ? edge : 0)); c.rectangle(-edge, t, x + edge, p.height / Pango.SCALE); c.clip(); }
                // an edge round every letter, softer outside, so they can be read over any picture
                for (const [width, dark] of [[8, .16], [5.5, .3], [3, .8]]) { c.setSourceRGBA(...glow, dark); c.setLineWidth(width * S); PangoCairo.layout_path(c, lay); c.stroke(); }
                C.rgb(c, colour); c.newPath(); c.moveTo(0, 0); PangoCairo.show_layout(c, lay); c.restore();
            }
            c.$dispose();
        });
        const [x, y, free] = this.room(m, a.width, a.height); if (!free && !sure) { a.destroy(); this.over = null; this.plan(false, true); return; }
        Main.deskletContainer.actor.add_actor(a); a.set_position(x, y);
        const end = () => { this.pen = GLib.timeout_add_seconds(GLib.PRIORITY_LOW, this.stay, () => { this.pen = 0; a.ease({ opacity: 0, duration: 1800, mode: Clutter.AnimationMode.EASE_IN_QUAD, onComplete: () => { if (this.over === a) this.wipe(); } }); return GLib.SOURCE_REMOVE; }); };
        this.pen = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 110, () => { n++; a.queue_repaint(); if (n < words) return GLib.SOURCE_CONTINUE; end(); return GLib.SOURCE_REMOVE; });
    }
    wipe() { if (this.pen) GLib.source_remove(this.pen); this.pen = 0; const o = this.over; this.over = null; if (o) o.destroy(); }
    on_desklet_removed() { this.gone = true; this.unwatch(); this.plan(); this.wipe(); this.look.stop(); this.settings.finalize(); }
}
function main(meta, id) { return new Biblia(meta, id); }

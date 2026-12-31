const Desklet = imports.ui.desklet, Settings = imports.ui.settings, Main = imports.ui.main;
const { St, Gio, GLib, Clutter } = imports.gi;
const C = require("./common");
const WAYS = [[276, 344], [620, 178]];      // one column, or three when it lies flat
const LANGS = [["la", "Latine"], ["en", "English"], ["pt", "Português"]];

// The list of hours. One lies on the desktop; the shortcut opens another above the windows.
class Sheet {
    constructor(owner, over) {      // over: above the windows, at the normal size and on solid paper
        this.owner = owner; this.P = over ? owner.solid : owner.P; this.solid = owner.solid; this.k = over ? 1 : owner.k; this.flat = !over && owner.way === 1; this.stops = [];
        const [paper, box] = C.sheet(this, this.P, over ? WAYS[0][0] : owner.W, over ? WAYS[0][1] : owner.H, `${C.px(this, 11)} ${C.px(this, 10)}`); this.box = box;      // the rows keep some room of their own for the keyboard's frame
        this.actor = new St.Widget({ layout_manager: new Clutter.BinLayout(), reactive: true }); this.actor.add_child(paper);
        this.actor.connect("key-press-event", (a, e) => this.key(e));
        this.draw();
    }
    // every place the keyboard can stop: the hours, the Mass, then the languages
    at() { return this.stops.indexOf(global.stage.get_key_focus()); }
    go(i) { const n = this.stops.length; if (n) this.stops[(i + n) % n].grab_key_focus(); }
    start() { this.go(this.owner.now ? this.owner.now.index : 0); }
    key(e) {
        const k = e.get_key_symbol(), i = this.at(), H = this.owner.now ? this.owner.now.hours : [], n = k >= Clutter.KEY_KP_1 && k <= Clutter.KEY_KP_9 ? k - Clutter.KEY_KP_1 : k - Clutter.KEY_1;
        if (k === Clutter.KEY_Escape) this.owner.dismiss();
        else if (k === Clutter.KEY_Down || k === Clutter.KEY_Right || k === Clutter.KEY_Tab) this.go(i + 1);
        else if (k === Clutter.KEY_Up || k === Clutter.KEY_Left || k === Clutter.KEY_ISO_Left_Tab) this.go(i - 1);
        else if (k === Clutter.KEY_Home) this.go(0);
        else if (k === Clutter.KEY_End) this.go(H.length - 1);
        else if (n >= 0 && n < H.length) this.owner.read(H[n].key);
        else return Clutter.EVENT_PROPAGATE;
        return Clutter.EVENT_STOP;
    }
    button(child, name, act, look) {
        const b = C.button(child, name, act), set = () => look(b, b.has_key_focus()); this.stops.push(b);
        set(); for (const w of ["notify::hover", "key-focus-in", "key-focus-out"]) b.connect(w, set);
        return b;
    }
    draw() {
        const o = this.owner, P = this.P, b = this.box, L = o.langs, n = o.now, at = this.at(), z = v => C.px(this, v), H = P.HALO || ""; b.destroy_all_children(); this.stops = [];
        b.add(C.label(n ? n.title : (o.error || ""), `${C.TEXT} font-size: ${z(15)}; color: ${P.INK}; text-align: center;${H}`, true), { x_fill: true });
        if (n) {
            b.add(C.label([n.rank, n.date[L[0]]].filter(x => x).join(" · "), `${C.TEXT} font-size: ${z(12)}; color: ${P.DIM}; text-align: center; padding-bottom: ${z(6)};${H}`), { x_align: St.Align.MIDDLE, x_fill: false });
            const table = new St.BoxLayout({ vertical: !this.flat, style: `spacing: ${this.flat ? z(14) : "0px"};` }); b.add(table, { expand: true, x_fill: true, y_fill: true });
            let col = table;
            n.hours.forEach((h, i) => {
                if (this.flat && i % 3 === 0) { col = new St.BoxLayout({ vertical: true }); table.add(col, { expand: true, x_fill: true, y_fill: true }); }
                const here = i === n.index, row = new St.BoxLayout(), name = C.label((here ? "❧ " : "") + h[L[0]], null);
                row.add(name, { expand: true, x_fill: true, y_fill: false });
                row.add(C.label(h.start, `${C.TEXT} font-size: ${z(14)}; color: ${here ? P.RUB : P.DIM};${H}`), { y_fill: false });
                if (i === 8 && !this.flat) col.add(new St.Bin({ style: `border-top: 1px solid ${P.DIM}; margin: ${z(3)} ${z(6)} 0 ${z(6)};` }), { x_fill: true });
                col.add(this.button(row, h[L[0]], () => o.read(h.key), (btn, f) => {
                    btn.style = `padding: ${z(2)} ${z(5)}; border: 1px solid ${f ? P.RUB : "transparent"};`;
                    name.style = `${C.HEAD} font-size: ${z(18)}; color: ${here || f || btn.hover ? P.RUB : P.INK};${H}`;
                }), { expand: true, x_fill: true, y_fill: false });
            });
        }
        const row = new St.BoxLayout({ style: `spacing: ${z(4)}; padding-top: ${z(4)};` });
        for (const [k, t] of LANGS) {
            const on = L.includes(k), l = C.label(t, null);
            row.add(this.button(l, t, () => o.toggle(k), (btn, f) => {
                btn.style = `padding: 0 ${z(4)}; border: 1px solid ${f ? P.RUB : "transparent"};`;
                l.style = `${C.TEXT} font-size: ${z(13)}; color: ${f ? P.RUB : on ? P.INK : P.OFF};${on ? " text-decoration: underline;" : ""}${H}`;
            }));
        }
        b.add(row, { x_align: St.Align.MIDDLE, x_fill: false });
        if (this.ribbon) this.ribbon.destroy(); this.ribbon = null;
        if (n) {
            this.ribbon = C.ribbon(P, n, C.dot(this, 7), C.dot(this, this.flat ? 80 : 150)); this.ribbon.set({ x_align: Clutter.ActorAlign.END, y_align: Clutter.ActorAlign.START, x_expand: true, y_expand: true, translation_x: -C.dot(this, 24) });
            this.actor.add_child(this.ribbon);
        }
        if (at >= 0) this.go(at);
    }
}

class Horae extends Desklet.Desklet {
    constructor(meta, id) {
        super(meta, id);
        this.metadata["prevent-decorations"] = true; this._updateDecoration();
        this.settings = new Settings.DeskletSettings(this, meta.uuid, id);
        this.settings.bind("languages", "stored", () => this.draw());
        this.stamp = ""; this.hotkey = "scriptorium-horae-" + id;
        this.settings.bind("shortcut", "shortcut", () => this.bindKey()); this.bindKey();
        this.look = C.frame(this, this.settings, () => WAYS, () => { this.dismiss(); this.view = new Sheet(this); this.sheet = this.view.actor; });
        this.unwatch = C.watch(C.HORAE, () => { this.settings.setValue("languages", ""); this.stored = ""; this.stamp = ""; C.ask(["now"], r => { if (this.gone) return; this.now = r || this.now; this.draw(); }); });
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
    draw() { if (this.gone) return; for (const v of [this.view, this.over]) if (v) v.draw(); }
    toggle(l) {
        const s = this.langs.filter(x => x !== l);
        if (s.length === this.langs.length) s.push(l);
        if (s.length) { this.settings.setValue("languages", s.join(",")); this.draw(); }
    }
    bindKey() { Main.keybindingManager.removeHotKey(this.hotkey); Main.keybindingManager.addHotKey(this.hotkey, this.shortcut, () => this.over ? this.dismiss() : this.summon()); }
    // the shortcut opens the same sheet above every window, with the keyboard on the present hour
    summon() {
        const v = new Sheet(this, true), a = v.actor, m = Main.layoutManager.currentMonitor || Main.layoutManager.primaryMonitor;
        Main.uiGroup.add_actor(a);
        if (!Main.pushModal(a)) { a.destroy(); return; }
        this.over = v; const [, , w, h] = a.get_preferred_size();
        a.set_position(Math.round(m.x + (m.width - w) / 2), Math.round(m.y + (m.height - h) / 2));
        this.away = global.stage.connect("captured-event", (s, e) => {
            if (e.type() !== Clutter.EventType.BUTTON_PRESS || a.contains(e.get_source())) return Clutter.EVENT_PROPAGATE;
            this.dismiss(); return Clutter.EVENT_STOP;
        });
        v.start();
    }
    dismiss() {
        if (!this.over) return;
        const a = this.over.actor; this.over = null; global.stage.disconnect(this.away); Main.popModal(a); a.hide();
        GLib.idle_add(GLib.PRIORITY_DEFAULT, () => { a.destroy(); return GLib.SOURCE_REMOVE; });      // not while one of its own keys is being handled
    }
    read(key) {
        this.dismiss();
        const reader = GLib.build_filenamev([GLib.get_home_dir(), ".local", "bin", "horae-reader"]);
        try { Gio.Subprocess.new([reader, key, this.langs.join(","), `${this.tone}-${this.palette}`], Gio.SubprocessFlags.NONE); } catch (e) { global.logError(e); }
    }
    on_desklet_removed() { this.gone = true; this.dismiss(); Main.keybindingManager.removeHotKey(this.hotkey); this.stop(); this.unwatch(); this.look.stop(); this.settings.finalize(); }
}
function main(meta, id) { return new Horae(meta, id); }

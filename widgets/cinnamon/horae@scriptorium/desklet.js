const Desklet = imports.ui.desklet, Settings = imports.ui.settings, Main = imports.ui.main;
const { St, Gio, GLib, Clutter } = imports.gi;
const C = require("./common");
const LANGS = [["la", "Latine"], ["en", "English"], ["pt", "Português"]];

// The list of hours. One lies on the desktop; the shortcut opens another above the windows.
class Sheet {
    constructor(owner) {
        this.owner = owner; this.P = owner.P; this.stops = [];
        const [paper, box] = C.sheet(this.P, 270); this.box = box;
        this.actor = new St.Widget({ layout_manager: new Clutter.BinLayout(), reactive: true }); this.actor.add_child(paper);
        this.box.style = `border: 1px solid ${this.P.THIN}; padding: 12px 10px;`;      // the rows keep 6px of their own for the keyboard's frame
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
        const o = this.owner, P = this.P, b = this.box, L = o.langs, n = o.now, at = this.at(); b.destroy_all_children(); this.stops = [];
        b.add(C.label(n ? n.title : (o.error || ""), `${C.TEXT} font-size: 15px; color: ${P.INK}; text-align: center;`, true), { x_fill: true });
        if (n) {
            b.add(C.label([n.rank, n.date[L[0]]].filter(x => x).join(" · "), `${C.TEXT} font-size: 12px; color: ${P.DIM}; text-align: center; padding-bottom: 8px;`), { x_align: St.Align.MIDDLE, x_fill: false });
            n.hours.forEach((h, i) => {
                const here = i === n.index, row = new St.BoxLayout(), name = C.label((here ? "❧ " : "") + h[L[0]], null);
                row.add(name, { expand: true, x_fill: true, y_fill: false });
                row.add(C.label(h.start, `${C.TEXT} font-size: 14px; color: ${here ? P.RUB : P.DIM};`), { y_fill: false });
                if (i === 8) b.add(new St.Bin({ style: `border-top: 1px solid ${P.DIM}; margin: 5px 6px 0 6px;` }), { x_fill: true });
                b.add(this.button(row, h[L[0]], () => o.read(h.key), (btn, f) => {
                    btn.style = `padding: 3px 5px; border: 1px solid ${f ? P.RUB : "transparent"};`;
                    name.style = `${C.HEAD} font-size: 18px; color: ${here || f || btn.hover ? P.RUB : P.INK};`;
                }), { x_fill: true });
            });
        }
        const row = new St.BoxLayout({ style: "spacing: 4px; padding-top: 6px;" });
        for (const [k, t] of LANGS) {
            const on = L.includes(k), l = C.label(t, null);
            row.add(this.button(l, t, () => o.toggle(k), (btn, f) => {
                btn.style = `padding: 0 4px; border: 1px solid ${f ? P.RUB : "transparent"};`;
                l.style = `${C.TEXT} font-size: 13px; color: ${f ? P.RUB : on ? P.INK : P.OFF};${on ? " text-decoration: underline;" : ""}`;
            }));
        }
        b.add(row, { x_align: St.Align.MIDDLE, x_fill: false });
        if (this.ribbon) this.ribbon.destroy(); this.ribbon = null;
        if (n) {
            this.ribbon = C.ribbon(P, n, 7, 150); this.ribbon.set({ x_align: Clutter.ActorAlign.END, y_align: Clutter.ActorAlign.START, x_expand: true, y_expand: true, translation_x: -8 });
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
        this.unwatch = C.inks(this, this.settings, () => { this.dismiss(); this.view = new Sheet(this); this.sheet = this.view.actor; this.setContent(this.sheet); });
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
        const v = new Sheet(this), a = v.actor, m = Main.layoutManager.currentMonitor || Main.layoutManager.primaryMonitor;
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
        try { Gio.Subprocess.new([reader, key, this.langs.join(","), this.tone], Gio.SubprocessFlags.NONE); } catch (e) { global.logError(e); }
    }
    on_desklet_removed() { this.gone = true; this.dismiss(); Main.keybindingManager.removeHotKey(this.hotkey); this.stop(); this.unwatch(); this.settings.finalize(); }
}
function main(meta, id) { return new Horae(meta, id); }

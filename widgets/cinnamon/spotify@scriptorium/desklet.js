const Desklet = imports.ui.desklet, Settings = imports.ui.settings;
const { St, Gio, GLib, Clutter } = imports.gi;
const C = require("./common");
const PATH = "/org/mpris/MediaPlayer2", PLAYER = "org.mpris.MediaPlayer2.Player", PRE = "org.mpris.MediaPlayer2.";
const rgb = (c, h) => c.setSourceRGB(...[1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255));
const MARKS = { prev: [[[1, 2], [3, 2], [3, 14], [1, 14]], [[4, 8], [15, 2], [15, 14]]], play: [[[4, 1], [16, 8], [4, 15]]], pause: [[[4, 2], [7, 2], [7, 14], [4, 14]], [[11, 2], [14, 2], [14, 14], [11, 14]]], next: [[[14, 2], [16, 2], [16, 14], [14, 14]], [[13, 8], [2, 2], [2, 14]]] };

class Spotify extends Desklet.Desklet {
    constructor(meta, id) {
        super(meta, id);
        this.metadata["prevent-decorations"] = true; this._updateDecoration();
        this.names = new Set(); this.bus = Gio.DBus.session; this.timer = 0; this.cancel = new Gio.Cancellable();
        this.settings = new Settings.DeskletSettings(this, meta.uuid, id);
        this.unwatch = C.inks(this, this.settings, () => this.build());
        this.subs = [
            this.bus.signal_subscribe("org.freedesktop.DBus", "org.freedesktop.DBus", "NameOwnerChanged", "/org/freedesktop/DBus", "org.mpris.MediaPlayer2", Gio.DBusSignalFlags.MATCH_ARG0_NAMESPACE, (c, s, p, i, n, v) => { const [name, , now] = v.deep_unpack(); now ? this.names.add(name) : this.names.delete(name); this.pick(); }),
            this.bus.signal_subscribe(null, "org.freedesktop.DBus.Properties", "PropertiesChanged", PATH, PLAYER, 0, () => this.pull()),
            this.bus.signal_subscribe(null, PLAYER, "Seeked", PATH, null, 0, () => this.pull())];
        this.bus.call("org.freedesktop.DBus", "/org/freedesktop/DBus", "org.freedesktop.DBus", "ListNames", null, null, 0, -1, this.cancel, (b, r) => { try { b.call_finish(r).deep_unpack()[0].filter(n => n.startsWith(PRE)).forEach(n => this.names.add(n)); this.pick(); } catch (e) { } });
    }
    build() {
        [this.sheet, this.box] = C.sheet(this.P, 390); this.box.vertical = false; this.box.style += " padding: 8px; spacing: 14px;";
        this.art = new St.Bin({ width: 116, height: 116, style: `background-color: ${this.P.TINT}; border: 1px solid ${this.P.RULE};` }); this.box.add(this.art);
        const col = new St.BoxLayout({ vertical: true }); this.box.add(col, { expand: true, x_fill: true, y_fill: true });
        this.title = C.label("Silentium", `${C.HEAD} font-size: 20px; color: ${this.P.INK};`); this.artist = C.label("", `${C.TEXT} font-size: 16px; color: ${this.P.INK};`); this.album = C.label("", `${C.TEXT} font-size: 14px; font-style: italic; color: ${this.P.DIM};`);
        for (const l of [this.title, this.artist, this.album]) col.add(l, { x_fill: true });
        const row = new St.BoxLayout({ style: "spacing: 12px;" }); col.add(row, { expand: true, x_fill: true, y_fill: false, y_align: St.Align.END });
        this.shape = { prev: "prev", play: "play", next: "next" };
        for (const [k, name, m] of [["prev", "Previous", "Previous"], ["play", "Play or pause", "PlayPause"], ["next", "Next", "Next"]]) {
            const d = new St.DrawingArea({ width: 18, height: 16 }), b = C.button(d, name, () => this.call(m));
            d.connect("repaint", a => { const c = a.get_context(); rgb(c, b.hover ? this.P.RUB : this.P.INK); for (const p of MARKS[this.shape[k]]) { p.forEach((q, i) => i ? c.lineTo(...q) : c.moveTo(...q)); c.closePath(); c.fill(); } c.$dispose(); });
            b.connect("notify::hover", () => d.queue_repaint()); this[k] = d; row.add(b, { y_fill: false });
        }
        this.bar = new St.DrawingArea({ height: 16 }); row.add(this.bar, { expand: true, x_fill: true });
        this.bar.connect("repaint", a => { const c = a.get_context(), [w] = a.get_surface_size(); rgb(c, this.P.DIM); c.rectangle(0, 7.5, w, 1); c.fill(); if (this.length > 0) { const x = 5 + Math.min(1, this.where() / this.length) * (w - 10); rgb(c, this.P.RUB); c.moveTo(x, 3); c.lineTo(x + 5, 8); c.lineTo(x, 13); c.lineTo(x - 5, 8); c.closePath(); c.fill(); } c.$dispose(); });
        this.setContent(this.sheet);
        this.url = undefined; this.pull();
    }
    pick() { const n = [...this.names]; this.name = n.find(x => /spotify/i.test(x)) || n[0] || null; this.pull(); }      // Spotify first, else any player
    call(m) { if (this.name) this.bus.call(this.name, PATH, PLAYER, m, null, null, 0, -1, this.cancel, (b, r) => { try { b.call_finish(r); } catch (e) { } }); }
    where() { return this.pos + (this.playing ? GLib.get_monotonic_time() - this.at : 0); }
    pull() {
        if (!this.name) return this.show_({});
        this.bus.call(this.name, PATH, "org.freedesktop.DBus.Properties", "GetAll", new GLib.Variant("(s)", [PLAYER]), null, 0, -1, this.cancel, (b, r) => { try { this.show_(b.call_finish(r).recursiveUnpack()[0]); } catch (e) { } });
    }
    show_(p) {
        const m = p.Metadata || {}; this.playing = p.PlaybackStatus === "Playing"; this.length = Number(m["mpris:length"] || 0); this.pos = Number(p.Position || 0); this.at = GLib.get_monotonic_time();
        this.title.text = m["xesam:title"] || (this.name ? "Spotify" : "Silentium"); this.artist.text = (m["xesam:artist"] || []).join(", "); this.album.text = m["xesam:album"] || "";
        this.shape.play = this.playing ? "pause" : "play"; this.play.queue_repaint(); this.bar.queue_repaint(); this.cover(m["mpris:artUrl"] || "");
        if (this.playing && !this.timer) this.timer = GLib.timeout_add_seconds(GLib.PRIORITY_LOW, 2, () => { this.bar.queue_repaint(); return GLib.SOURCE_CONTINUE; });
        if (!this.playing && this.timer) { GLib.source_remove(this.timer); this.timer = 0; }
    }
    cover(url) {
        if (url === this.url) return; this.url = url;
        this.art.set_child(url ? St.TextureCache.get_default().load_uri_async(url, 108, 108) : C.label("♪", `${C.TEXT} font-size: 44px; color: ${this.P.DIM};`));
    }
    on_desklet_removed() { this.cancel.cancel(); this.unwatch(); this.settings.finalize(); this.subs.forEach(s => this.bus.signal_unsubscribe(s)); if (this.timer) GLib.source_remove(this.timer); }
}
function main(meta, id) { return new Spotify(meta, id); }

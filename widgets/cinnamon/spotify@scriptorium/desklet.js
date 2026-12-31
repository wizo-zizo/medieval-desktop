const Desklet = imports.ui.desklet, Settings = imports.ui.settings;
const { St, Gio, GLib, Clutter } = imports.gi;
const C = require("./common");
const PATH = "/org/mpris/MediaPlayer2", PLAYER = "org.mpris.MediaPlayer2.Player", PRE = "org.mpris.MediaPlayer2.";
const rgb = C.rgb;
const MARKS = { prev: [[[1, 2], [3, 2], [3, 14], [1, 14]], [[4, 8], [15, 2], [15, 14]]], play: [[[4, 1], [16, 8], [4, 15]]], pause: [[[4, 2], [7, 2], [7, 14], [4, 14]], [[11, 2], [14, 2], [14, 14], [11, 14]]], next: [[[14, 2], [16, 2], [16, 14], [14, 14]], [[13, 8], [2, 2], [2, 14]]] };

// Ut queant laxis, the hymn that gave the notes their names. Steps are counted from the lowest line; each inner list is one syllable.
const HYMN = [[[-1], [0], [2], [0, 1], [0]], [[0], [0], [-1], [0], [1], [1]], [[1, 2, 3], [1], [0], [1, -1], [0]], [[2], [3], [4], [3, 2], [0], [0]], [[3, 4, 3], [1], [2], [3], [0]], [[4], [3], [4], [2], [3, 4], [4]], [[3, 2], [1, 0], [-1], [1], [0]]];

class Spotify extends Desklet.Desklet {
    constructor(meta, id) {
        super(meta, id);
        this.metadata["prevent-decorations"] = true; this._updateDecoration();
        this.names = new Set(); this.bus = Gio.DBus.session; this.timer = 0; this.cancel = new Gio.Cancellable();
        this.settings = new Settings.DeskletSettings(this, meta.uuid, id);
        this.look = C.frame(this, this.settings, () => [[416, 168], [212, 366]], () => this.build());      // the picture beside the title, or above it
        this.subs = [
            this.bus.signal_subscribe("org.freedesktop.DBus", "org.freedesktop.DBus", "NameOwnerChanged", "/org/freedesktop/DBus", "org.mpris.MediaPlayer2", Gio.DBusSignalFlags.MATCH_ARG0_NAMESPACE, (c, s, p, i, n, v) => { const [name, , now] = v.deep_unpack(); now ? this.names.add(name) : this.names.delete(name); this.pick(); }),
            this.bus.signal_subscribe(null, "org.freedesktop.DBus.Properties", "PropertiesChanged", PATH, PLAYER, 0, () => this.pull()),
            this.bus.signal_subscribe(null, PLAYER, "Seeked", PATH, null, 0, () => this.pull())];
        this.bus.call("org.freedesktop.DBus", "/org/freedesktop/DBus", "org.freedesktop.DBus", "ListNames", null, null, 0, -1, this.cancel, (b, r) => { try { b.call_finish(r).deep_unpack()[0].filter(n => n.startsWith(PRE)).forEach(n => this.names.add(n)); this.pick(); } catch (e) { } });
    }
    build() {
        const P = this.P, z = v => C.px(this, v), H = P.HALO || "", tall = this.way === 1, k = this.k; let box;
        [this.sheet, box] = C.sheet(this, P, this.W, this.H, z(10)); box.style += ` spacing: ${z(7)};`;
        const head = new St.BoxLayout({ vertical: tall, style: `spacing: ${z(tall ? 7 : 14)};` }); box.add(head, { expand: true, x_fill: true, y_fill: true });
        this.side = Math.floor(tall ? Math.min(this.W - 6 - 20 * k, this.H - 6 - 176 * k) : Math.min(this.H - 6 - 78 * k, this.W - 6 - 260 * k)); const S = global.ui_scale;
        this.art = new St.Bin({ width: this.side * S, height: this.side * S, style: `background-color: ${this.solid.PAGE}; border: 1px solid ${this.solid.RULE};` });      // the cover, or the title's first letter
        head.add(this.art, { expand: tall, x_fill: false, y_fill: false, x_align: St.Align.MIDDLE, y_align: St.Align.MIDDLE });
        const col = new St.BoxLayout({ vertical: true }); head.add(col, { expand: !tall, x_fill: true, y_fill: false, y_align: St.Align.MIDDLE });
        const at = tall ? " text-align: center;" : "", line = new St.BoxLayout({ style: `spacing: ${z(4)};` }); col.add(line, { x_fill: true });
        this.cap = new St.Bin(); line.add(this.cap, { y_fill: false });      // beside a cover, the capital opens the title itself
        this.title = C.label("Silentium", `${C.HEAD} font-size: ${z(21)}; color: ${P.INK};${at}${H}`); line.add(this.title, { expand: true, x_fill: true, y_fill: false });
        this.artist = C.label("", `${C.TEXT} font-size: ${z(16)}; color: ${P.INK};${at}${H}`); this.album = C.label("", `${C.TEXT} font-size: ${z(14)}; font-style: italic; color: ${P.DIM};${at}${H}`);
        const low = new St.BoxLayout({ style: `spacing: ${z(10)};` }), who = new St.BoxLayout({ vertical: true }); col.add(low, { x_fill: true }); low.add(who, { expand: true, x_fill: true, y_fill: false });
        for (const l of [this.artist, this.album]) who.add(l, { x_fill: true });
        const row = new St.BoxLayout({ style: `spacing: ${z(12)};` }), q = k * global.ui_scale;
        this.bar = new St.DrawingArea({ height: C.dot(this, 46) });
        const seek = C.button(this.bar, "Position in the song", () => { const [x] = global.get_pointer(), [ox] = this.bar.get_transformed_position(), w = this.bar.width; if (this.length > 0) this.go(Math.max(0, Math.min(1, (x - ox - this.x0) / (w - this.x0 - this.xe)))); });
        box.add(seek, { x_fill: true });
        if (tall) box.add(row, { x_fill: false, x_align: St.Align.MIDDLE }); else low.add(row, { y_fill: false, y_align: St.Align.MIDDLE });
        this.shape = { prev: "prev", play: "play", next: "next" };
        for (const [k, name, m] of [["prev", "Previous", "Previous"], ["play", "Play or pause", "PlayPause"], ["next", "Next", "Next"]]) {
            const d = new St.DrawingArea({ width: C.dot(this, 18), height: C.dot(this, 16) }), b = C.button(d, name, () => this.call(m));
            d.connect("repaint", a => { const c = a.get_context(); c.scale(q, q); rgb(c, b.hover ? this.P.RUB : this.P.INK); for (const p of MARKS[this.shape[k]]) { p.forEach((q, i) => i ? c.lineTo(...q) : c.moveTo(...q)); c.closePath(); c.fill(); } c.$dispose(); });
            b.connect("notify::hover", () => d.queue_repaint()); this[k] = d; row.add(b, { y_fill: false });
        }
        this.bar.connect("repaint", a => this.sing(a));
        this.url = undefined; this.pull();
    }
    // Four lines and square notes, as in a chant book: what has been sung is in full ink, the present note in the second ink.
    sing(a) {
        const c = a.get_context(), [w, h] = a.get_surface_size(), g = h / 5, P = this.P, d = g * .8, y = s => h * .8 - s * g / 2, live = this.length > 0, S = global.ui_scale; this.x0 = g * 1.7; this.xe = g * .9;
        const room = (w - g * 2.2) / (g * .98); let x = 0, all = [], n = 0;
        for (const phrase of HYMN) {          // as many phrases as there is room for
            let q = x; const add = []; for (const s of phrase) { for (const step of s) { add.push([q, step]); q += 1; } q += .5; }
            if (n && q + .2 > room) break;
            all = all.concat(add); all.push([q - .1, null]); x = q + .9; n++;
        }
        const wide = x - 1, sung = all.filter(q => q[1] !== null), done = live ? Math.min(1, this.where() / this.length) : 0; let at = live ? 0 : -1; while (live && at + 1 < sung.length && sung[at + 1][0] / wide <= done) at++;
        const ink = (hex, al) => { const [R, G, B] = [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16) / 255); c.setSourceRGBA(R, G, B, al); };
        if (P.EDGE) { ink(P.EDGE, .6); for (let i = 0; i < 4; i++) c.rectangle(0, y(i * 2) - 1.5 * S, w, 3 * S); c.fill(); }
        rgb(c, P.RUB); for (let i = 0; i < 4; i++) c.rectangle(0, Math.round(y(i * 2)), w, S); c.fill();
        rgb(c, P.INK); const top = y(6); c.rectangle(g * .3, top - g * .62, g * .24, g * 1.24); c.rectangle(g * .3, top - g * .78, g * .62, g * .5); c.rectangle(g * .3, top + g * .28, g * .62, g * .5); c.fill();      // the C clef
        let i = -1;
        for (const [v, step] of all) {
            const X = this.x0 + v / wide * (w - this.x0 - this.xe);
            if (step === null) { rgb(c, P.INK); c.rectangle(X + d * .3, y(6) - g * .3, S, g * 1.2); c.fill(); continue; }
            i++; i === at ? ink(P.RUB, 1) : ink(P.INK, i < at || !live ? 1 : .36); c.save(); c.translate(X + d / 2, y(step));
            if (i === at) { c.rotate(Math.PI / 4); c.rectangle(-d * .46, -d * .46, d * .92, d * .92); } else { c.moveTo(-d / 2, -d * .46); c.lineTo(d / 2, -d * .38); c.lineTo(d / 2, d * .46); c.lineTo(-d / 2, d * .38); c.closePath(); }
            c.fill(); c.restore();
        }
        c.$dispose();
    }
    go(to) { if (this.track) this.bus.call(this.name, PATH, PLAYER, "SetPosition", new GLib.Variant("(ox)", [this.track, Math.floor(to * this.length)]), null, 0, -1, this.cancel, (b, r) => { try { b.call_finish(r); } catch (e) { } this.pull(); }); }
    pick() { const n = [...this.names]; this.name = n.find(x => /spotify/i.test(x)) || n[0] || null; this.pull(); }      // Spotify first, else any player
    call(m) { if (this.name) this.bus.call(this.name, PATH, PLAYER, m, null, null, 0, -1, this.cancel, (b, r) => { try { b.call_finish(r); } catch (e) { } }); }
    where() { return this.pos + (this.playing ? GLib.get_monotonic_time() - this.at : 0); }
    pull() {
        if (!this.name) return this.show_({});
        this.bus.call(this.name, PATH, "org.freedesktop.DBus.Properties", "GetAll", new GLib.Variant("(s)", [PLAYER]), null, 0, -1, this.cancel, (b, r) => { try { this.show_(b.call_finish(r).recursiveUnpack()[0]); } catch (e) { } });
    }
    show_(p) {
        const m = p.Metadata || {}; this.playing = p.PlaybackStatus === "Playing"; this.length = Number(m["mpris:length"] || 0); this.pos = Number(p.Position || 0); this.at = GLib.get_monotonic_time();
        this.song = m["xesam:title"] || (this.name ? "Spotify" : "Silentium"); this.track = m["mpris:trackid"]; this.artist.text = (m["xesam:artist"] || []).join(", "); this.album.text = m["xesam:album"] || "";
        const mute = !this.name; if (mute !== this.mute) { this.mute = mute; this.quip = ""; if (mute) C.ask(["about", "silence"], r => { if (r && !this.gone && this.mute) { this.quip = r.quip; this.album.text = r.quip; } }, "titivillus"); }      // a word about the silence
        this.album.clutter_text.set_line_wrap(mute); this.album.clutter_text.set_ellipsize(mute ? 0 : 3); if (mute) this.album.text = this.quip;
        this.shape.play = this.playing ? "pause" : "play"; this.play.queue_repaint(); this.bar.queue_repaint(); this.cover(m["mpris:artUrl"] || "");
        if (this.playing && !this.timer) this.timer = GLib.timeout_add_seconds(GLib.PRIORITY_LOW, 2, () => { this.bar.queue_repaint(); return GLib.SOURCE_CONTINUE; });
        if (!this.playing && this.timer) { GLib.source_remove(this.timer); this.timer = 0; }
    }
    cover(url) {
        const cap = !!url && this.way !== 1 && /^[A-Za-z\u00c0-\u017f]/.test(this.song); this.title.text = cap ? this.song.slice(1) : this.song;
        const now = [url, this.song].join("|"); if (now === this.url) return; this.url = now;
        if (this.cap.get_child()) this.cap.get_child().destroy(); if (cap) this.cap.set_child(C.initial(this, this.song, Math.round(29 * this.k)));
        this.art.set_child(url ? St.TextureCache.get_default().load_uri_async(url, (this.side - 8) * global.ui_scale, (this.side - 8) * global.ui_scale) : C.initial(this, this.song, this.side - 4));
    }
    on_desklet_removed() { this.cancel.cancel(); this.gone = true; this.look.stop(); this.settings.finalize(); this.subs.forEach(s => this.bus.signal_unsubscribe(s)); if (this.timer) GLib.source_remove(this.timer); }
}
function main(meta, id) { return new Spotify(meta, id); }

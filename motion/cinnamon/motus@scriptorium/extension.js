// Scriptorium: movement. Each effect is a small shader over one window, menu or notification, there only while it moves.
const { Clutter, Cogl, GLib, GObject, Meta, St } = imports.gi;
const ByteArray = imports.byteArray;
const Main = imports.ui.main, PopupMenu = imports.ui.popupMenu;

const PAPER = { "": "#fcfaf5", "-dark": "#16130e", "-marian": "#eef2f8", "-marian-dark": "#11234f", "-lent": "#e9e5e4", "-lent-dark": "#17131a", "-requiem": "#e4e6e8", "-requiem-dark": "#0d0e10" };
const T = Meta.WindowType, WINDOWS = [T.NORMAL, T.DIALOG, T.MODAL_DIALOG], MENUS = [T.MENU, T.DROPDOWN_MENU, T.POPUP_MENU];
const OUT = Clutter.AnimationMode.EASE_OUT_QUART, IN = Clutter.AnimationMode.EASE_IN_QUAD, SINE = Clutter.AnimationMode.EASE_OUT_SINE;
const slow = () => global.scriptorium_slow || 1;      // to look at a movement closely: set it in Looking Glass
let dir = "", parts = {}, undo = [];

function source(name) {
    const paper = (() => { const t = String(St.Settings ? St.Settings.get().gtk_theme : "").toLowerCase(), h = PAPER[(/-(marian|lent|requiem)/.exec(t) || [""])[0] + (/-dark$/.test(t) ? "-dark" : "")] || PAPER[""]; return [1, 3, 5].map(i => (parseInt(h.substr(i, 2), 16) / 255).toFixed(3)).join(", "); })();
    const s = parts[name] = parts[name] || JSON.parse(ByteArray.toString(GLib.file_get_contents(`${dir}/${name}.json`)[1]));
    return `uniform sampler2D tex;\nconst vec3 paper = vec3(${paper});\n${s.declarations.replace("uniform vec3 paper;", "")}\nvoid main() {\n${s.body.replace("cogl_sampler0", "tex")}\ncogl_color_out *= cogl_color_in.a;\n}\n`;
}
const Folio = GObject.registerClass({ GTypeName: "ScriptoriumFolio" + GLib.get_monotonic_time() }, class Folio extends Clutter.ShaderEffect {
    _init(name) { super._init({ shader_type: Cogl.ShaderType ? Cogl.ShaderType.FRAGMENT : 1 }); this.set_shader_source(source(name)); }
    put(k, v) { const g = new GObject.Value(); g.init(GObject.TYPE_FLOAT); g.set_float(v); this.set_uniform_value(k, g); }
});

// p runs from 0 (shut) to 1 (open); `side` is added to it for the shaders that know two sides
function play(actor, name, ms, mode = OUT, shut = false, side = 0) {
    if (!Main.animations_enabled || !actor || actor.is_finalized && actor.is_finalized()) return;
    try {
        stop(actor);
        const e = new Folio(name), set = v => { e.put("p", side + Math.min(1, Math.max(0, shut ? 1 - v : v))); if (name === "scroll") e.put("one", 1 / Math.max(1, actor.height)); e.queue_repaint(); };
        let t; try { t = new Clutter.Timeline({ actor, duration: ms * slow() }); } catch (x) { t = new Clutter.Timeline({ duration: ms * slow() }); } t.set_progress_mode(mode);
        set(0); actor.add_effect_with_name("scriptorium", e);
        const f = actor._folio = { t, dead: false, gone: actor.connect("destroy", () => { f.dead = true; actor._folio = null; t.stop(); }) };
        t.connect("new-frame", () => { if (!f.dead) set(t.get_progress()); }); t.connect("completed", () => { if (!f.dead && !shut) stop(actor); });      // a shut book stays shut until the window is gone
        t.start();
    } catch (x) { global.logError("motus@scriptorium", x); actor.remove_effect_by_name("scriptorium"); }
}
function stop(actor) { const f = actor._folio; if (f) { f.dead = true; actor._folio = null; actor.disconnect(f.gone); f.t.stop(); } if (actor.get_effect("scriptorium")) actor.remove_effect_by_name("scriptorium"); }

const type = a => a.meta_window ? a.meta_window.get_window_type() : -1;
const running = (a, ...ps) => ps.map(p => a.get_transition(p)).find(Boolean);
function on(object, signal, act) { const id = object.connect(signal, act); undo.push(() => object.disconnect(id)); }
function patch(object, name, make) { const had = Object.prototype.hasOwnProperty.call(object, name), was = object[name]; object[name] = make(was); undo.push(() => { if (had) object[name] = was; else delete object[name]; }); }

function init(meta) { dir = meta.path; }

function enable() {
    const wm = Main.wm, own = () => { wm.desktop_effects_map_type = "none"; };      // Cinnamon's own way of opening windows steps aside
    own(); on(global.settings, "changed", () => { wm.onSettingsChanged(global.settings, ""); own(); });
    undo.push(() => wm.onSettingsChanged(global.settings, ""));

    on(global.window_manager, "map", (_w, a) => {
        const t = type(a);
        if (WINDOWS.includes(t) && wm.desktop_effects_windows) play(a, "leaves", 260);
        else if (MENUS.includes(t) && wm.desktop_effects_menus) play(a, "scroll", 200, SINE);
    });
    on(global.window_manager, "destroy", (_w, a) => {
        const fade = running(a, "opacity"); if (!fade || !WINDOWS.includes(type(a))) return;
        for (const p of ["scale-x", "scale-y"]) a.remove_transition(p);
        a.set_scale(1, 1); fade.set_duration(170 * slow()); fade.set_progress_mode(Clutter.AnimationMode.EASE_IN_QUART); play(a, "leaves", 170, IN, true);
    });
    on(global.window_manager, "minimize", (_w, a) => { const t = running(a, "scale-y", "opacity", "y"); if (t) { const ms = Math.max(240, t.get_duration()); for (const p of ["scale-x", "scale-y", "x", "y", "opacity"]) { const o = a.get_transition(p); if (o) o.set_duration(ms * slow()); } play(a, "scroll", ms, Clutter.AnimationMode.LINEAR, true); } });
    on(global.window_manager, "unminimize", (_w, a) => { if (wm.desktop_effects_windows) play(a, "scroll", 260, SINE); });

    patch(wm, "_switchWorkspace", was => function (cw, from, to, direction) {
        if (!Main.animations_enabled || Main.modalCount) return was.call(this, cw, from, to, direction);
        Main.soundManager.play("switch"); this.showWorkspaceOSD();
        const D = Meta.MotionDirection, back = [D.LEFT, D.UP, D.UP_LEFT, D.DOWN_LEFT].includes(direction), held = this._movingWindow, grab = global.display.get_grab_op(), focus = global.display.get_focus_window(); this._movingWindow = undefined;
        cw.completed_switch_workspace();
        for (const a of global.get_window_actors()) { const w = a.meta_window;
            if (!w || w === held || w.is_on_all_workspaces() || !WINDOWS.includes(type(a)) || a.get_workspace() !== to || !w.showing_on_its_workspace() || (grab === Meta.GrabOp.MOVING || grab === Meta.GrabOp.KEYBOARD_MOVING) && w === focus) continue;
            play(a, "turn", 300, OUT, false, back ? 2 : 0); }
    });
    patch(PopupMenu.PopupMenu.prototype, "open", was => function (animate) {
        const move = !this.isOpen && wm.desktop_effects_menus; was.call(this, move ? false : animate);
        if (move && this.isOpen) play(this.actor, "scroll", 200, SINE, false, this._orientation === St.Side.BOTTOM ? 2 : 0);
    });
    const tray = Main.messageTray;
    if (tray && tray._notificationBin && tray._showNotification) patch(tray, "_showNotification", was => function (...a) { was.apply(this, a); play(this._notificationBin, "letter", 380); });
}

function disable() {
    while (undo.length) { try { undo.pop()(); } catch (x) { global.logError("motus@scriptorium", x); } }
    global.get_window_actors().forEach(stop);
}

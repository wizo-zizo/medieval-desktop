// Windows open like a codex and shut again, menus come down like a scroll, notifications are let down like one, a minimised window is rolled up and put away, and changing desktops turns the leaf.
// The drawing is in the shaders; this only says when.
"use strict";
const other = ["ksmserver ksmserver", "ksmserver-logout-greeter ksmserver-logout-greeter", "kscreenlocker_greet kscreenlocker_greet", "ksplashqml ksplashqml", "spectacle org.kde.spectacle", "spectacle spectacle", "plasmashell org.kde.plasma.verse"];
const [leaves, scroll, turn] = ["leaves", "scroll", "turn"].map(n => effect.addFragmentShader(Effect.MapTexture, n + ".frag"));
let opening, closing;
function load() {
    opening = animationTime(effect.readConfig("Open", 260)); closing = animationTime(effect.readConfig("Close", 170));
    const h = String(effect.readConfig("Paper", "#efe7d4")), rgb = [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255);
    for (const s of [scroll, turn]) try { effect.setUniform(s, "paper", rgb); } catch (e) { }      // a shader that makes no use of it has none to set
}
// which movement a window has, how long it takes beside the book, and what is added to its progress
function movement(w) {
    if (w.notification || w.criticalNotification) return [null, .8, 0];
    if (other.includes(w.windowClass) || w.onScreenDisplay || w.outline || w.lockScreen || w.desktopWindow || w.dock || w.splash || w.tooltip) return null;
    const up = effects.cursorPos.y > w.y + w.height * .6;      // called from below, it opens upwards
    if (w.appletPopup) return [null, .7, up ? 2 : 0];
    if (w.popupWindow || w.popupMenu || w.dropdownMenu || w.comboBox) return w.height < 40 ? null : [scroll, .6, up ? 2 : 0];
    if (/^plasmashell /.test(w.windowClass) && !w.hasDecoration || !w.managed || w.utility || w.toolbar) return null;
    return w.normalWindow || w.dialog || w.hasDecoration ? [leaves, 1, 0] : null;
}
function stop(w, ...keys) { for (const k of keys) if (w[k]) { cancel(w[k]); delete w[k]; } }
function play(w, open) {
    if (effects.hasActiveFullScreenEffect || open && !w.visible || !open && (!w.visible || w.skipsCloseAnimation)) return;
    const role = open ? Effect.WindowAddedGrabRole : Effect.WindowClosedGrabRole, m = movement(w);
    if (!m || !effect.grab(w, role)) return;
    stop(w, "leavesOpen", "leavesClose", "leavesPut", "leavesTurn");
    const go = (from, to, time, curve) => animate({ window: w, duration: time * m[1], curve, keepAlive: !open, animations: [m[0] === null      // these change their size as they appear, and then KWin hands a shader an empty picture; so the sheet is let down with KWin's own means
            ? { type: Effect.Clip, sourceAnchor: m[2] ? Effect.Bottom : Effect.Top, targetAnchor: m[2] ? Effect.Bottom : Effect.Top, from: { value1: 1, value2: from }, to: { value1: 1, value2: to } }
            : { type: Effect.ShaderUniform, uniform: "leaf", fragmentShader: m[0], from: m[2] + from, to: m[2] + to }] });
    if (!open) w.leavesClose = go(1, 0, closing, QEasingCurve.InQuad);
    else w.leavesOpen = go(0, 1, opening, QEasingCurve.OutQuart);
}
// rolled up, and then carried to its place in the taskbar; the other way round when it comes back
function put(w, away) {
    if (effects.hasActiveFullScreenEffect) return;
    const i = w.iconGeometry, g = w.geometry; stop(w, "leavesPut", "leavesOpen"); if (!i.width || !i.height) return;
    const here = { value1: 0, value2: 0 }, there = { value1: i.x + i.width / 2 - g.x - g.width / 2, value2: i.y + i.height / 2 - g.y - g.height / 2 };
    const full = { value1: g.width, value2: g.height }, small = { value1: Math.max(i.width, g.width * .16), value2: g.height * .16 }, late = away ? QEasingCurve.InQuart : QEasingCurve.OutQuart;
    w.leavesPut = animate({
        window: w, duration: opening,
        animations: [{ type: Effect.ShaderUniform, uniform: "leaf", fragmentShader: scroll, curve: away ? QEasingCurve.OutCubic : QEasingCurve.InCubic, from: away ? 1 : 0, to: away ? 0 : 1 },
            { type: Effect.Translation, curve: late, from: away ? here : there, to: away ? there : here }, { type: Effect.Size, curve: late, from: away ? full : small, to: away ? small : full }]
    });
}
function desktop(was, is, moving) {
    if (effects.hasActiveFullScreenEffect && !effect.isActiveFullScreenEffect) return;
    const all = effects.desktops ?? [], back = all.indexOf(is) < all.indexOf(was) ? 2 : 0;
    for (const w of effects.stackingOrder) {
        const a = w.isOnDesktop(was), b = w.isOnDesktop(is); if (w === moving || a === b || w.minimized || !w.isOnActivity(effects.currentActivity)) continue;
        stop(w, "leavesTurn", "leavesOpen");
        w.leavesTurn = animate({ window: w, duration: opening * 1.1, curve: a ? QEasingCurve.InCubic : QEasingCurve.OutCubic, fullScreen: true, keepAlive: false, animations: [{ type: Effect.ShaderUniform, uniform: "leaf", fragmentShader: turn, from: (a ? back : 2 - back) + (a ? 1 : 0), to: (a ? back : 2 - back) + (a ? 0 : 1) }] });
    }
}
function watch(w) { w.minimizedChanged.connect(() => put(w, w.minimized)); }
effect.configChanged.connect(load); load();
effects.windowAdded.connect(w => { watch(w); play(w, true); }); effects.stackingOrder.forEach(watch);
effects.windowClosed.connect(w => play(w, false));
effects.desktopChanged.connect(desktop);
effects.windowDataChanged.connect((w, role) => {      // another effect has taken the window over
    if (role === Effect.WindowAddedGrabRole && w.leavesOpen && effect.isGrabbed(w, role)) stop(w, "leavesOpen");
    if (role === Effect.WindowClosedGrabRole && w.leavesClose && effect.isGrabbed(w, role)) stop(w, "leavesClose");
});

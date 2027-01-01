// The theme's inks. Follows the desktop's colours, light or dark and in which of the four themes, unless this widget is told otherwise.
import QtQuick
QtObject {
    id: inks
    property string mode: "auto"        // light, dark or auto
    property string palette: "auto"     // vellum, marian, lent, requiem or auto
    property bool clear: false          // over a picture, the paler ink is made stronger
    property SystemPalette desktop: SystemPalette { }
    readonly property bool dark: mode === "dark" || (mode !== "light" && desktop.window.hslLightness < .5)
    function near(a, b) { const c = Qt.color(b); return Math.abs(a.r - c.r) + Math.abs(a.g - c.g) + Math.abs(a.b - c.b) < .03; }
    readonly property string hue: all[palette] ? palette : near(desktop.window, "#e1dddd") || near(desktop.window, "#1a161d") ? "lent" : near(desktop.window, "#dcdee0") || near(desktop.window, "#101113") ? "requiem" : desktop.window.hslHue > .54 && desktop.window.hslHue < .7 && desktop.window.hslSaturation > .24 ? "marian" : "vellum"
    readonly property var all: ({
        "vellum": {
                "page": "#efe7d4",
                "tint": "#e6dbc2",
                "ink": "#1d1714",
                "dim": "#6d6152",
                "accent": "#8e2a1e",
                "on": "#f7f1e3",
                "rule": "#1d1714",
                "thin": "#6d6152",
                "strong": "#40362e"
        },
        "vellum-dark": {
                "page": "#1b1714",
                "tint": "#2b241e",
                "ink": "#e6dac2",
                "dim": "#a3957c",
                "accent": "#d8755f",
                "on": "#1b1714",
                "rule": "#7d6f55",
                "thin": "#51483b",
                "strong": "#cfc2a8"
        },
        "marian": {
                "page": "#eef2f8",
                "tint": "#dbe4f1",
                "ink": "#14234a",
                "dim": "#56658a",
                "accent": "#1f4fa8",
                "on": "#f9fbfe",
                "rule": "#1d3a7a",
                "thin": "#7f90b5",
                "strong": "#2f4170"
        },
        "marian-dark": {
                "page": "#11234f",
                "tint": "#1b3369",
                "ink": "#ebe6d6",
                "dim": "#a8b8dd",
                "accent": "#d9b65e",
                "on": "#11234f",
                "rule": "#b0954f",
                "thin": "#3f5fa6",
                "strong": "#ccd8f0"
        },
        "lent": { "page": "#e9e5e4", "tint": "#dbd5d7", "ink": "#221b27", "dim": "#675e6c", "accent": "#653076", "on": "#f4f1f0", "rule": "#3f2a4a", "thin": "#8d8093", "strong": "#463a4e" },
        "lent-dark": { "page": "#17131a", "tint": "#261f2b", "ink": "#dfd8d7", "dim": "#a095a4", "accent": "#b98acb", "on": "#17131a", "rule": "#76617f", "thin": "#463a4d", "strong": "#c9bfcb" },
        "requiem": { "page": "#e4e6e8", "tint": "#d3d6d9", "ink": "#111315", "dim": "#555b62", "accent": "#3f4a57", "on": "#f1f2f3", "rule": "#111315", "thin": "#868c93", "strong": "#33383d" },
        "requiem-dark": { "page": "#0d0e10", "tint": "#1b1d20", "ink": "#dcdfe3", "dim": "#989ea6", "accent": "#c3cbd5", "on": "#0d0e10", "rule": "#868d96", "thin": "#3a3e44", "strong": "#c4c8ce" }
    })
    readonly property string look: hue + (dark ? "-dark" : "")
    readonly property var p: all[look]
    readonly property color page: p.page
    readonly property color tint: p.tint
    readonly property color ink: p.ink
    readonly property color dim: clear ? p.strong : p.dim
    readonly property color rule: p.rule
    readonly property color thin: p.thin
    readonly property color rub: p.accent
    readonly property color on: p.on
}

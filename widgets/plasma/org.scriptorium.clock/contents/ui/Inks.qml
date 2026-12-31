// The theme's inks. Follows the desktop's colours, light or dark and red or blue, unless this widget is told otherwise.
import QtQuick
QtObject {
    id: inks
    property string mode: "auto"        // light, dark or auto
    property string palette: "auto"     // vellum, marian or auto
    property bool clear: false          // over a picture, the paler ink is made stronger
    property SystemPalette desktop: SystemPalette { }
    readonly property bool dark: mode === "dark" || (mode !== "light" && desktop.window.hslLightness < .5)
    readonly property bool blue: palette === "marian" || (palette !== "vellum" && desktop.window.hslHue > .54 && desktop.window.hslHue < .7 && desktop.window.hslSaturation > .24)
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
                "page": "#0f1a33",
                "tint": "#1a294a",
                "ink": "#ebe6d6",
                "dim": "#9fabc4",
                "accent": "#d9b65e",
                "on": "#0f1a33",
                "rule": "#93804f",
                "thin": "#3a4a70",
                "strong": "#c9d2e4"
        }
    })
    readonly property string look: (blue ? "marian" : "vellum") + (dark ? "-dark" : "")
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

// The two sets of inks. Follows the desktop's colour scheme unless this widget is told otherwise.
import QtQuick
QtObject {
    property string mode: "auto"
    property bool clear: false      // over a picture, the paler ink is made stronger
    property SystemPalette desktop: SystemPalette { }
    readonly property bool dark: mode === "dark" || (mode !== "light" && desktop.window.hslLightness < .5)
    readonly property color page: dark ? "#1b1714" : "#efe7d4"
    readonly property color tint: dark ? "#2b241e" : "#e6dbc2"
    readonly property color ink: dark ? "#e6dac2" : "#1d1714"
    readonly property color dim: dark ? (clear ? "#cfc2a8" : "#a3957c") : (clear ? "#40362e" : "#6d6152")
    readonly property color rule: dark ? "#7d6f55" : "#1d1714"
    readonly property color rub: dark ? "#d8755f" : "#8e2a1e"
}

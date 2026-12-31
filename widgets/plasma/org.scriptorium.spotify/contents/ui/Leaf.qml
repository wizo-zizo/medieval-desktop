// A sheet of paper with a printer's double rule. When it is see-through, the letters keep a thin edge in its colour.
import QtQuick
Rectangle {
    id: leaf
    required property var inks
    property bool clear: false
    property int paper: 65          // per cent of the paper left when it is see-through
    readonly property real body: clear ? paper / 100 : 1
    // the layouts it can take, as [width, height] at the normal size; the one that can be largest is used
    property var ways: [[100, 100]]
    readonly property var fits: ways.map(w => Math.min(width / w[0], height / w[1]))
    readonly property int way: fits.indexOf(Math.max(...fits))
    readonly property real k: Math.max(.2, fits[way])
    function px(n) { return Math.max(1, Math.round(n * k)); }
    readonly property int halo: clear ? Text.Outline : Text.Normal
    readonly property color glow: Qt.alpha(inks.page, .6)
    default property alias content: inner.data
    color: Qt.alpha(inks.page, body)
    border { width: body > 0 ? 1 : 0; color: inks.rule }
    Rectangle { visible: leaf.body > 0; anchors.fill: parent; anchors.margins: 3; color: "transparent"; border { width: 1; color: inks.dark ? "#51483b" : inks.dim } }
    Item { id: inner; anchors.fill: parent; anchors.margins: 4 }
}

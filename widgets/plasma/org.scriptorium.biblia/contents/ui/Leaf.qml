// A sheet of paper in an engraved border. When it is see-through, the letters keep a thin edge in its colour.
import QtQuick
Rectangle {
    id: leaf
    required property var inks
    property bool clear: false
    property int paper: 65          // per cent of the paper left when it is see-through
    readonly property real body: clear ? paper / 100 : 1
    // the layouts it can take, as [width, height] at the normal size; the one that can be largest is used
    property var ways: [[100, 100]]
    readonly property var fits: ways.map(w => Math.min(width / (w[0] + rim), height / (w[1] + rim)))
    readonly property int rim: 28    // what the border adds to a layout
    readonly property int way: fits.indexOf(Math.max(...fits))
    readonly property real k: Math.max(.2, fits[way])
    function px(n) { return Math.max(1, Math.round(n * k)); }
    readonly property int halo: clear ? Text.Outline : Text.Normal
    readonly property color glow: Qt.alpha(inks.page, .6)
    default property alias content: inner.data
    color: Qt.alpha(inks.page, body)
    border { width: body > 0 ? 1 : 0; color: inks.rule }
    Plate { id: plate; visible: leaf.body > 0; opacity: leaf.clear ? Math.min(1, leaf.body + .15) : 1; anchors { fill: parent; margins: 2 } inks: leaf.inks; w: leaf.px(13) }
    Rectangle { visible: leaf.body > 0; anchors { fill: parent; margins: plate.w + 3 } color: "transparent"; border { width: 1; color: inks.rule } }
    Item { id: inner; anchors { fill: parent; margins: plate.w + 4 } }
}

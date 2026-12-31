// The reading window: created when an hour is opened, destroyed when it is closed.
import QtQuick
import QtQuick.Controls
Window {
    id: win
    property var inks: Inks { }
    // the texts arrive with the light inks written into them
    function tint(t) { return inks.dark ? t.replace(/#8e2a1e/g, inks.rub).replace(/#6d6152/g, inks.dim) : t; }
    property var rows: []
    property int cols: rows.length ? rows[0].length : 1
    property string heading: ""
    property string feast: ""
    property var day: null
    property real size: 18
    width: cols > 1 ? 380 * cols + 60 : 620; height: 760
    visible: true; color: inks.page; title: heading
    function show_(r, e) { heading = r ? r.title : ""; feast = r ? r.feast : e; day = r; rows = r ? r.rows : []; list.positionViewAtBeginning(); requestActivate(); }
    Shortcut { sequences: [StandardKey.Cancel]; onActivated: win.close() }
    Shortcut { sequences: [StandardKey.ZoomIn, "Ctrl+="]; onActivated: win.size = Math.min(34, win.size + 1) }
    Shortcut { sequences: [StandardKey.ZoomOut]; onActivated: win.size = Math.max(12, win.size - 1) }
    ListView {
        id: list
        anchors { fill: parent; leftMargin: 30; rightMargin: 14 }
        model: win.rows; clip: true; focus: true; cacheBuffer: 400; boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { }
        Keys.onSpacePressed: contentY = Math.min(contentY + height * .9, Math.max(0, contentHeight - height))
        Keys.onDownPressed: flick(0, -900)
        Keys.onUpPressed: flick(0, 900)
        Keys.onPressed: e => { if (e.key === Qt.Key_Home) positionViewAtBeginning(); else if (e.key === Qt.Key_End) positionViewAtEnd(); else return; e.accepted = true; }
        header: Item {
            width: list.width; height: top.height
            Ribbon { day: win.day; inks: win.inks; anchors { right: parent.right; rightMargin: 34 } width: 14; height: 92 }
            Column {
                id: top
                width: list.width; topPadding: 26; bottomPadding: 18; spacing: 2
                Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: win.heading; color: win.inks.rub; font { family: "Scriptorium Textura"; pixelSize: 34 } }
                Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: win.feast; color: win.inks.dim; font { family: "Scriptorium Garamond"; pixelSize: 17; italic: true } }
            }
        }
        footer: Item { height: 40 }
        delegate: Row {
            id: r
            required property var modelData
            width: list.width - 26; spacing: 28; bottomPadding: 18
            Repeater {
                model: r.modelData
                delegate: Text {
                    required property string modelData
                    width: (r.width - r.spacing * (win.cols - 1)) / win.cols
                    text: win.tint(modelData); textFormat: Text.StyledText; wrapMode: Text.WordWrap; color: win.inks.ink; lineHeight: 1.12
                    font { family: "Scriptorium Garamond"; pixelSize: win.size }
                }
            }
        }
    }
}

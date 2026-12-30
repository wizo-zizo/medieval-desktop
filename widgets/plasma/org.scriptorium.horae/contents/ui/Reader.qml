// The reading window: created when an hour is opened, destroyed when it is closed.
import QtQuick
import QtQuick.Controls
Window {
    id: win
    property var rows: []
    property int cols: rows.length ? rows[0].length : 1
    property string heading: ""
    property string feast: ""
    property real size: 18
    width: cols > 1 ? 380 * cols + 60 : 620; height: 760
    visible: true; color: "#efe7d4"; title: heading
    function show_(r, e) { heading = r ? r.title : ""; feast = r ? r.feast : e; rows = r ? r.rows : []; list.positionViewAtBeginning(); requestActivate(); }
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
        header: Column {
            width: list.width; topPadding: 26; bottomPadding: 18; spacing: 2
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: win.heading; color: "#8e2a1e"; font { family: "Scriptorium Textura"; pixelSize: 34 } }
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: win.feast; color: "#6d6152"; font { family: "Scriptorium Garamond"; pixelSize: 17; italic: true } }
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
                    text: modelData; textFormat: Text.StyledText; wrapMode: Text.WordWrap; color: "#1d1714"; lineHeight: 1.12
                    font { family: "Scriptorium Garamond"; pixelSize: win.size }
                }
            }
        }
    }
}

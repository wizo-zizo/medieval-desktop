// A border of printer's foliage, from the same engraved plates as the window borders: two runs, two columns and a rosette in each corner.
import QtQuick
Item {
    id: plate
    required property var inks
    property real w: 13             // how wide the border is
    property bool rows: true        // false: only the bands above and below, without corners
    readonly property string at: Qt.resolvedUrl("plates/" + inks.look + "-")
    // the plates are drawn large and set down small, so they stay sharp on any screen
    component Run: Item {
        property bool down: false
        clip: true
        Image {
            source: plate.at + (parent.down ? "column.png" : "band.png"); fillMode: parent.down ? Image.TileVertically : Image.TileHorizontally
            horizontalAlignment: Image.AlignLeft; verticalAlignment: Image.AlignTop; smooth: true; mipmap: true; asynchronous: false
            width: parent.down ? 80 : parent.width * 80 / plate.w; height: parent.down ? parent.height * 80 / plate.w : 80; scale: plate.w / 80; transformOrigin: Item.TopLeft
        }
    }
    readonly property real e: rows ? w : 0
    Run { x: plate.e; width: plate.width - 2 * plate.e; height: plate.w }
    Run { x: plate.e; y: plate.height - plate.w; width: plate.width - 2 * plate.e; height: plate.w }
    Run { visible: plate.rows; down: true; y: plate.w; width: plate.w; height: plate.height - 2 * plate.w }
    Run { visible: plate.rows; down: true; x: plate.width - plate.w; y: plate.w; width: plate.w; height: plate.height - 2 * plate.w }
    Repeater {
        model: plate.rows ? 4 : 0
        Image { required property int index; source: plate.at + "rosette.png"; x: index % 2 ? plate.width - plate.w : 0; y: index > 1 ? plate.height - plate.w : 0; width: plate.w; height: plate.w; smooth: true; mipmap: true }
    }
}

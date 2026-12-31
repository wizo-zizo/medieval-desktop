// Alt+Tab: the windows as leaves of a book. A ribbon marks the one you go to, and its title is written below with an engraved capital.
import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.kwin as KWin
KWin.TabBoxSwitcher {
    id: box
    Instantiator {
        active: box.visible
        delegate: PlasmaCore.Dialog {
            location: PlasmaCore.Types.Floating; backgroundHints: PlasmaCore.Dialog.NoBackground
            visible: true; flags: Qt.Popup | Qt.X11BypassWindowManagerHint
            x: box.screenGeometry.x + (box.screenGeometry.width - book.width) / 2
            y: box.screenGeometry.y + (box.screenGeometry.height - book.height) / 2
            onSceneGraphError: () => { }      // otherwise Qt may stop KWin when the graphics are reset
            mainItem: FocusScope {
                id: book
                focus: true
                readonly property real u: Kirigami.Units.gridUnit / 18
                readonly property int edge: Math.round(22 * u)
                readonly property int pad: edge + Math.round(18 * u)
                readonly property real most: box.screenGeometry.width * .88
                readonly property int count: Math.max(1, leaves.count)
                readonly property int across: { const n = Math.max(1, Math.floor((most - 2 * pad) / leaves.cellWidth)); return count <= n ? Math.max(count, Math.min(n, 2)) : Math.min(n, Math.ceil(count / Math.ceil(count / n))); }
                readonly property int down: Math.min(Math.ceil(count / across), Math.max(1, Math.floor((box.screenGeometry.height * .84 - 2 * pad - foot.height) / leaves.cellHeight)))
                width: across * leaves.cellWidth + 2 * pad; height: down * leaves.cellHeight + foot.height + 2 * pad
                property alias tones: inks
                Inks { id: inks }
                Rectangle { anchors.fill: parent; color: inks.page; border { width: 1; color: inks.rule } }
                Plate { anchors { fill: parent; margins: 3 } inks: book.tones; w: book.edge }
                Rectangle { anchors { fill: parent; margins: book.edge + 5 } color: "transparent"; border { width: 1; color: inks.rule } }
                GridView {
                    id: leaves
                    x: book.pad; y: book.pad; width: book.across * cellWidth; height: book.down * cellHeight; clip: true; focus: true
                    model: box.model; currentIndex: box.currentIndex; keyNavigationWraps: true; highlightMoveDuration: 0
                    cellWidth: Math.round(268 * book.u); cellHeight: Math.round(218 * book.u)
                    onCurrentIndexChanged: box.currentIndex = currentIndex
                    delegate: Item {
                        id: leaf
                        required property int index
                        required property string caption
                        required property var icon
                        required property var windowId
                        readonly property bool here: GridView.isCurrentItem
                        width: leaves.cellWidth; height: leaves.cellHeight
                        Accessible.name: caption; Accessible.role: Accessible.ListItem
                        TapHandler { onTapped: { box.model.activate(leaf.index); } }
                        Rectangle {      // the leaf: the window in a ruled border, engraved when it is the one
                            id: sheet
                            anchors { fill: parent; margins: Math.round(7 * book.u) } color: leaf.here ? inks.tint : inks.page; border { width: 1; color: leaf.here ? inks.rub : inks.thin }
                            Plate { visible: leaf.here; anchors { fill: parent; margins: 2 } inks: book.tones; w: Math.round(11 * book.u) }
                            Rectangle { anchors { fill: parent; margins: leaf.here ? Math.round(11 * book.u) + 4 : 4 } color: "transparent"; border { width: 1; color: leaf.here ? inks.rule : inks.thin } }
                            Item {
                                anchors { fill: parent; margins: Math.round(20 * book.u); bottomMargin: Math.round(44 * book.u) }
                                KWin.WindowThumbnail { anchors.fill: parent; wId: leaf.windowId }
                            }
                            Row {
                                anchors { bottom: parent.bottom; bottomMargin: Math.round(18 * book.u); horizontalCenter: parent.horizontalCenter } spacing: Math.round(6 * book.u)
                                Kirigami.Icon { width: Math.round(20 * book.u); height: width; source: leaf.icon; anchors.verticalCenter: parent.verticalCenter }
                                Text { width: Math.min(implicitWidth, sheet.width - 74 * book.u); text: leaf.caption; textFormat: Text.PlainText; elide: Text.ElideRight; color: leaf.here ? inks.rub : inks.ink; font { family: "Scriptorium Garamond"; pixelSize: Math.round(16 * book.u) } }
                            }
                        }
                        Ribbon { visible: leaf.here; day: ({ color: "", hex: inks.rub.toString(), hexDark: inks.rub.toString() }); inks: book.tones; x: parent.width - 42 * book.u; y: 2; width: Math.round(13 * book.u); height: Math.round(74 * book.u) }
                    }
                }
                Item {
                    id: foot
                    anchors { bottom: parent.bottom; bottomMargin: book.pad } x: book.pad; width: parent.width - 2 * book.pad; height: Math.round(66 * book.u)
                    readonly property string name: leaves.count ? leaves.currentItem?.caption ?? "" : "Nullus liber apertus"
                    Plate { y: Math.round(6 * book.u); width: parent.width; height: w; inks: book.tones; rows: false; w: Math.round(10 * book.u) }
                    Initial { id: great; anchors.bottom: parent.bottom; inks: book.tones; word: foot.name; width: Math.round(42 * book.u); height: width }
                    Text { anchors { left: great.right; leftMargin: Math.round(10 * book.u); right: parent.right; verticalCenter: great.verticalCenter } text: great.letter ? foot.name.replace(/^[^A-Za-zÀ-žǼ-ǿ]*[A-Za-zÀ-žǼ-ǿ]/u, "") : foot.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: inks.ink; font { family: "Scriptorium Textura"; pixelSize: Math.round(25 * book.u) } }
                }
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Left) leaves.moveCurrentIndexLeft(); else if (e.key === Qt.Key_Right) leaves.moveCurrentIndexRight();
                    else if (e.key === Qt.Key_Up) leaves.moveCurrentIndexUp(); else if (e.key === Qt.Key_Down) leaves.moveCurrentIndexDown(); else return;
                    e.accepted = true;
                }
            }
        }
    }
}

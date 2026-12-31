// The list of hours. Used by the widget on the desktop and by the one the shortcut opens.
import QtQuick
import QtQuick.Layouts
Leaf {
    id: sheet
    required property var host          // the widget
    signal chosen(string key)
    inks: host.inks
    // every place the keyboard can stop: the hours, the Mass, then the languages
    readonly property int count: rows.count + tongues.count
    function stop(i) { return i < rows.count ? rows.itemAt(i) : tongues.itemAt(i - rows.count); }
    function at() { for (let i = 0; i < count; i++) if (stop(i)?.activeFocus) return i; return -1; }
    function go(i) { if (count) stop((i + count) % count).forceActiveFocus(Qt.TabFocusReason); }
    function start() { go(host.now ? host.now.index : 0); }
    Keys.onPressed: e => {
        const i = at(), n = e.key - Qt.Key_1;
        if (e.key === Qt.Key_Down || e.key === Qt.Key_Right) i < 0 ? start() : go(i + 1);
        else if (e.key === Qt.Key_Up || e.key === Qt.Key_Left) i < 0 ? start() : go(i - 1);
        else if (e.key === Qt.Key_Home) go(0);
        else if (e.key === Qt.Key_End) go(rows.count - 1);
        else if (n >= 0 && n < rows.count) chosen(host.now.hours[n].key);
        else return;
        e.accepted = true;
    }
    TapHandler { onTapped: sheet.start() }      // click the paper, then use the arrows
    ways: [[270, 372], [600, 176]]          // one column, or three when it lies flat
    readonly property bool flat: way === 1
    implicitWidth: 270 + rim; implicitHeight: 372 + rim
    Layout.minimumWidth: 130; Layout.minimumHeight: 100; Layout.preferredWidth: implicitWidth; Layout.preferredHeight: implicitHeight
    Ribbon { day: host.now; inks: host.inks; anchors { right: parent.right; rightMargin: sheet.px(4) } y: -4; width: sheet.px(7); height: sheet.height * .46 }
    ColumnLayout {
        anchors { fill: parent; leftMargin: sheet.px(18); rightMargin: sheet.px(18); topMargin: sheet.px(12); bottomMargin: sheet.px(10) }
        spacing: 0
        Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight; text: host.now ? host.now.title : host.error; color: host.ink; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(16) } }
        Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; Layout.bottomMargin: sheet.px(6); horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: host.now ? [host.now.rank, host.now.date[host.langs[0]] ?? ""].filter(x => x).join(" · ") : ""; color: host.dim; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(12) } }
        GridLayout {
            Layout.fillWidth: true; Layout.fillHeight: true
            flow: GridLayout.TopToBottom; rows: sheet.flat ? 3 : 9; columns: sheet.flat ? 3 : 1; rowSpacing: 0; columnSpacing: sheet.px(30)
            Repeater {
                id: rows
                model: host.now ? host.now.hours : []
                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool here: index === host.now.index
                    readonly property color tone: here || mouse.containsMouse || activeFocus ? host.rub : host.ink
                    Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1; Layout.minimumHeight: sheet.px(24)
                    Layout.topMargin: index === 8 && !sheet.flat ? sheet.px(5) : 0
                    activeFocusOnTab: true
                    Keys.onReturnPressed: sheet.chosen(modelData.key)
                    Keys.onEnterPressed: sheet.chosen(modelData.key)
                    Keys.onSpacePressed: sheet.chosen(modelData.key)
                    Accessible.role: Accessible.Button; Accessible.name: modelData[host.langs[0]]
                    Rectangle { visible: row.activeFocus; anchors { fill: parent; leftMargin: -5; rightMargin: -5; topMargin: 1; bottomMargin: 1 } color: "transparent"; border { width: 1; color: host.rub } }
                    Rectangle { visible: row.index === 8 && !sheet.flat; width: parent.width; height: 1; y: -3; color: host.dim; opacity: .5 }
                    Rectangle { visible: row.here; width: sheet.px(6); height: width; rotation: 45; x: -sheet.px(13); anchors.verticalCenter: parent.verticalCenter; color: host.rub }
                    Text { style: sheet.halo; styleColor: sheet.glow; anchors.verticalCenter: parent.verticalCenter; text: row.modelData[host.langs[0]]; color: row.tone; font { family: "Scriptorium Textura"; pixelSize: sheet.px(19) } }
                    Text { style: sheet.halo; styleColor: sheet.glow; anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: row.modelData.start; color: row.here ? host.rub : host.dim; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(15) } }
                    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: sheet.chosen(row.modelData.key) }
                }
            }
        }
        Row {
            Layout.alignment: Qt.AlignHCenter; Layout.topMargin: sheet.px(6); spacing: sheet.px(14)
            Repeater {
                id: tongues
                model: [["la", "Latine"], ["en", "English"], ["pt", "Português"]]
                delegate: Text {
                    required property var modelData
                    readonly property bool on: host.langs.includes(modelData[0])
                    style: sheet.halo; styleColor: sheet.glow
                    text: modelData[1]; color: activeFocus ? host.rub : on ? host.ink : host.dim; opacity: on || activeFocus ? 1 : .6
                    activeFocusOnTab: true
                    Keys.onReturnPressed: host.toggle(modelData[0])
                    Keys.onEnterPressed: host.toggle(modelData[0])
                    Keys.onSpacePressed: host.toggle(modelData[0])
                    Rectangle { visible: parent.activeFocus; anchors { fill: parent; margins: -3 } color: "transparent"; border { width: 1; color: host.rub } }
                    font { family: "Scriptorium Garamond"; pixelSize: sheet.px(13); underline: on }
                    Accessible.role: Accessible.CheckBox; Accessible.name: text; Accessible.checked: on
                    MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: host.toggle(parent.modelData[0]) }
                }
            }
        }
    }
}

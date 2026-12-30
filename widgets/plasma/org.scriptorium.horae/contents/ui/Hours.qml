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
    implicitWidth: 270; implicitHeight: 372
    Layout.minimumWidth: 262; Layout.minimumHeight: 350; Layout.preferredWidth: 270; Layout.preferredHeight: 372
    ColumnLayout {
        anchors { fill: parent; leftMargin: 18; rightMargin: 18; topMargin: 12; bottomMargin: 10 }
        spacing: 0
        Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight; text: host.now ? host.now.title : host.error; color: host.ink; font { family: "Scriptorium Garamond"; pixelSize: 16 } }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter; Layout.maximumWidth: parent.width; Layout.bottomMargin: 6; spacing: 6
            Rectangle { width: 7; height: 7; rotation: 45; color: host.now ? host.now.hex : host.dim; border { width: 1; color: host.ink } }
            Text { Layout.fillWidth: true; elide: Text.ElideRight; text: host.now ? [host.now.rank, host.now.date[host.langs[0]] ?? ""].filter(x => x).join(" · ") : ""; color: host.dim; font { family: "Scriptorium Garamond"; pixelSize: 12 } }
        }
        Repeater {
            id: rows
            model: host.now ? host.now.hours : []
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                readonly property bool here: index === host.now.index
                readonly property color tone: here || mouse.containsMouse || activeFocus ? host.rub : host.ink
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 24
                Layout.topMargin: index === 8 ? 5 : 0
                activeFocusOnTab: true
                Keys.onReturnPressed: sheet.chosen(modelData.key)
                Keys.onEnterPressed: sheet.chosen(modelData.key)
                Keys.onSpacePressed: sheet.chosen(modelData.key)
                Accessible.role: Accessible.Button; Accessible.name: modelData[host.langs[0]]
                Rectangle { visible: row.activeFocus; anchors { fill: parent; leftMargin: -5; rightMargin: -5; topMargin: 1; bottomMargin: 1 } color: "transparent"; border { width: 1; color: host.rub } }
                Rectangle { visible: row.index === 8; width: parent.width; height: 1; y: -3; color: host.dim; opacity: .5 }
                Rectangle { visible: row.here; width: 6; height: 6; rotation: 45; x: -13; anchors.verticalCenter: parent.verticalCenter; color: host.rub }
                Text { anchors.verticalCenter: parent.verticalCenter; text: row.modelData[host.langs[0]]; color: row.tone; font { family: "Scriptorium Textura"; pixelSize: 19 } }
                Text { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: row.modelData.start; color: row.here ? host.rub : host.dim; font { family: "Scriptorium Garamond"; pixelSize: 15 } }
                MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: sheet.chosen(row.modelData.key) }
            }
        }
        Row {
            Layout.alignment: Qt.AlignHCenter; Layout.topMargin: 6; spacing: 14
            Repeater {
                id: tongues
                model: [["la", "Latine"], ["en", "English"], ["pt", "Português"]]
                delegate: Text {
                    required property var modelData
                    readonly property bool on: host.langs.includes(modelData[0])
                    text: modelData[1]; color: activeFocus ? host.rub : on ? host.ink : host.dim; opacity: on || activeFocus ? 1 : .6
                    activeFocusOnTab: true
                    Keys.onReturnPressed: host.toggle(modelData[0])
                    Keys.onEnterPressed: host.toggle(modelData[0])
                    Keys.onSpacePressed: host.toggle(modelData[0])
                    Rectangle { visible: parent.activeFocus; anchors { fill: parent; margins: -3 } color: "transparent"; border { width: 1; color: host.rub } }
                    font { family: "Scriptorium Garamond"; pixelSize: 13; underline: on }
                    Accessible.role: Accessible.CheckBox; Accessible.name: text; Accessible.checked: on
                    MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: host.toggle(parent.modelData[0]) }
                }
            }
        }
    }
}

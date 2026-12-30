import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    readonly property var inks: Inks { mode: Plasmoid.configuration.theme }
    readonly property color ink: inks.ink
    readonly property color dim: inks.dim
    readonly property color rub: inks.rub
    property var now: null
    property string error: ""
    property string stamp: ""
    readonly property var langs: Plasmoid.configuration.languages ? Plasmoid.configuration.languages.split(",") : (now ? now.languages : ["la"])
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: now ? now.hours[now.index][langs[0]] : ""
    toolTipSubText: now ? now.title : ""

    function refresh() { horae.ask("now", (r, e) => { now = r ?? now; error = e; }); }
    function toggle(l) {
        let s = langs.filter(x => x !== l);
        if (s.length === langs.length) s.push(l);
        if (s.length) Plasmoid.configuration.languages = s.join(",");
    }
    Horae { id: horae }
    // one string comparison a minute; the command itself runs only when an hour or the day turns
    Timer {
        interval: 60000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            const t = Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm");
            const h = root.now ? root.now.hours.filter(x => x.start && x.start <= t.slice(11)).length : -1;
            const s = t.slice(0, 10) + " " + h;
            if (s !== root.stamp || !root.now) { root.stamp = s; root.refresh(); }
        }
    }
    Loader { id: reader; active: false; source: "Reader.qml"; onLoaded: { item.inks = root.inks; item.closing.connect(() => Qt.callLater(() => active = false)); } }
    function read(key) {
        reader.active = true;
        horae.ask("text " + key + " qt -l " + langs.join(","), (r, e) => { if (reader.item) reader.item.show_(r, e); });
    }

    fullRepresentation: Leaf {
        inks: root.inks
        implicitWidth: 270; implicitHeight: 372
        Layout.minimumWidth: 262; Layout.minimumHeight: 350; Layout.preferredWidth: 270; Layout.preferredHeight: 372
        ColumnLayout {
            anchors { fill: parent; leftMargin: 18; rightMargin: 18; topMargin: 12; bottomMargin: 10 }
            spacing: 0
            Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight; text: root.now ? root.now.title : root.error; color: root.ink; font { family: "Scriptorium Garamond"; pixelSize: 16 } }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter; Layout.maximumWidth: parent.width; Layout.bottomMargin: 6; spacing: 6
                Rectangle { width: 7; height: 7; rotation: 45; color: root.now ? root.now.hex : root.dim; border { width: 1; color: root.ink } }
                Text { Layout.fillWidth: true; elide: Text.ElideRight; text: root.now ? [root.now.rank, root.now.date[root.langs[0]] ?? ""].filter(x => x).join(" · ") : ""; color: root.dim; font { family: "Scriptorium Garamond"; pixelSize: 12 } }
            }
            Repeater {
                model: root.now ? root.now.hours : []
                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool here: index === root.now.index
                    readonly property color tone: here || mouse.containsMouse || activeFocus ? root.rub : root.ink
                    Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 24
                    Layout.topMargin: index === 8 ? 5 : 0
                    activeFocusOnTab: true
                    Keys.onReturnPressed: root.read(modelData.key)
                    Accessible.role: Accessible.Button; Accessible.name: modelData[root.langs[0]]
                    Rectangle { visible: row.index === 8; width: parent.width; height: 1; y: -3; color: root.dim; opacity: .5 }
                    Rectangle { visible: row.here; width: 6; height: 6; rotation: 45; x: -13; anchors.verticalCenter: parent.verticalCenter; color: root.rub }
                    Text { anchors.verticalCenter: parent.verticalCenter; text: row.modelData[root.langs[0]]; color: row.tone; font { family: "Scriptorium Textura"; pixelSize: 19 } }
                    Text { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: row.modelData.start; color: row.here ? root.rub : root.dim; font { family: "Scriptorium Garamond"; pixelSize: 15 } }
                    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.read(row.modelData.key) }
                }
            }
            Row {
                Layout.alignment: Qt.AlignHCenter; Layout.topMargin: 6; spacing: 14
                Repeater {
                    model: [["la", "Latine"], ["en", "English"], ["pt", "Português"]]
                    delegate: Text {
                        required property var modelData
                        readonly property bool on: root.langs.includes(modelData[0])
                        text: modelData[1]; color: on ? root.ink : root.dim; opacity: on ? 1 : .6
                        font { family: "Scriptorium Garamond"; pixelSize: 13; underline: on }
                        Accessible.role: Accessible.CheckBox; Accessible.name: text; Accessible.checked: on
                        MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: root.toggle(parent.modelData[0]) }
                    }
                }
            }
        }
    }
}

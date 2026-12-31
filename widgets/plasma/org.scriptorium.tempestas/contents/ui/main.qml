import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    readonly property var inks: Inks { mode: Plasmoid.configuration.theme; palette: Plasmoid.configuration.palette; clear: Plasmoid.configuration.clear }
    property var sky: null
    property string error: ""
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Plasmoid.contextualActions: [PlasmaCore.Action { text: "Transparent"; icon.name: "edit-opacity"; checkable: true; checked: Plasmoid.configuration.clear; onTriggered: Plasmoid.configuration.clear = !Plasmoid.configuration.clear }]
    toolTipMainText: sky ? sky.place + ": " + sky.sky + ", " + sky.temp + "°" : ""; toolTipSubText: sky?.tale ?? ""
    Horae { id: tempestas; tool: "tempestas" }
    function load() { tempestas.ask("", (r, e) => { if (r && !r.error) { sky = r; error = ""; } else { error = r ? r.error : e; if (r?.unset) sky = null; } }); }
    // the town is looked up only when it is changed in the settings
    readonly property string place: Plasmoid.configuration.place
    onPlaceChanged: if (place.trim()) find.place(place.trim()); else load()
    Horae { id: find; function place(p) { const cmd = 'PATH="$HOME/.local/bin:$PATH" tempestas place \'' + p.replace(/'/g, "'\\''") + "'"; waiting[cmd] = () => root.load(); connectSource(cmd); } }
    Timer { interval: root.error && root.place ? 180000 : 1800000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.load() }
    fullRepresentation: Leaf {
        id: sheet
        inks: root.inks; clear: Plasmoid.configuration.clear; paper: Plasmoid.configuration.paper
        ways: [[330, 330], [600, 186]]
        readonly property bool flat: way === 1
        implicitWidth: 330 + rim; implicitHeight: 330 + rim
        Layout.minimumWidth: 150; Layout.minimumHeight: 100; Layout.preferredWidth: implicitWidth; Layout.preferredHeight: implicitHeight
        component Say: Text { style: sheet.halo; styleColor: sheet.glow; color: root.inks.ink; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(15) } }
        component Sky: Kirigami.Icon { property string kind; source: Qt.resolvedUrl("sky/" + kind + "-symbolic.svg"); isMask: true }
        Column {
            visible: !root.sky; anchors.centerIn: parent; width: parent.width - sheet.px(40); spacing: sheet.px(8)
            Sky { kind: "cock"; color: root.inks.ink; width: sheet.px(110); height: width; anchors.horizontalCenter: parent.horizontalCenter }
            Say { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; color: root.inks.rub; font { family: "Scriptorium Textura"; pixelSize: sheet.px(20) } text: "Tempestas" }
            Say { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; text: Plasmoid.configuration.place ? root.error : "The weathercock waits. Name a town in the settings of this widget." }
        }
        GridLayout {
            visible: !!root.sky; anchors { fill: parent; margins: sheet.px(12) } columns: sheet.flat ? 2 : 1; columnSpacing: sheet.px(18); rowSpacing: sheet.px(6)
            ColumnLayout {
                Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.alignment: Qt.AlignVCenter; spacing: sheet.px(2)
                RowLayout {
                    spacing: sheet.px(12); Layout.fillWidth: true
                    Rectangle {      // the woodcut of the day's sky
                        Layout.preferredWidth: sheet.px(92); Layout.preferredHeight: sheet.px(92); color: root.inks.dark ? root.inks.page : root.inks.hue === "vellum" ? root.inks.ink : root.inks.rule; border { width: 1; color: root.inks.rule }
                        Rectangle { anchors { fill: parent; margins: 3 } color: "transparent"; border { width: 1; color: root.inks.dark ? root.inks.rule : root.inks.page } }
                        Sky { kind: root.sky?.kind ?? "clear"; color: root.inks.dark ? root.inks.rub : root.inks.page; anchors { fill: parent; margins: sheet.px(11) } }
                    }
                    ColumnLayout {
                        spacing: 0; Layout.fillWidth: true
                        Say { Layout.fillWidth: true; elide: Text.ElideRight; color: root.inks.rub; text: root.sky?.place ?? ""; font { family: "Scriptorium Textura"; pixelSize: sheet.px(22) } }
                        Say { text: (root.sky?.temp ?? "") + "°"; font.pixelSize: sheet.px(46); lineHeight: .84 }
                        Say { Layout.fillWidth: true; elide: Text.ElideRight; text: root.sky?.sky ?? "" }
                    }
                }
                Say { Layout.fillWidth: true; Layout.topMargin: sheet.px(5); wrapMode: Text.WordWrap; maximumLineCount: 3; elide: Text.ElideRight; text: root.sky?.tale ?? ""; font { italic: true; pixelSize: sheet.px(17) } }
            }
            ColumnLayout {
                Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.alignment: Qt.AlignVCenter; spacing: sheet.px(5)
                Plate { Layout.fillWidth: true; implicitHeight: w; inks: root.inks; rows: false; w: sheet.px(10); visible: sheet.body > 0 }
                RowLayout {
                    Layout.fillWidth: true; spacing: 0
                    Repeater {
                        model: root.sky?.days ?? []
                        ColumnLayout {
                            required property var modelData
                            spacing: 0; Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.maximumWidth: 9999
                            Say { Layout.alignment: Qt.AlignHCenter; text: modelData.day; color: root.inks.dim; font.pixelSize: sheet.px(13) }
                            Sky { kind: modelData.kind; color: root.inks.ink; Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: sheet.px(32); Layout.preferredHeight: sheet.px(32) }
                            Say { Layout.alignment: Qt.AlignHCenter; text: modelData.low + "°  " + modelData.high + "°"; font.pixelSize: sheet.px(14) }
                        }
                    }
                }
                Plate { Layout.fillWidth: true; implicitHeight: w; inks: root.inks; rows: false; w: sheet.px(10); visible: sheet.body > 0 }
                Say { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; color: root.inks.dim; font.pixelSize: sheet.px(13); text: root.sky ? root.sky.wind + "\n" + root.sky.rain + "    " + root.sky.sun : "" }
            }
        }
    }
}

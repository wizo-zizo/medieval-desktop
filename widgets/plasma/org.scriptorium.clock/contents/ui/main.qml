import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    readonly property var inks: Inks { mode: Plasmoid.configuration.theme }
    readonly property color ink: inks.ink
    readonly property color dim: inks.dim
    readonly property color rub: inks.rub
    property date time: new Date()
    property string today: ""
    property int offset: 0          // months from the present one
    property var month: null
    property var info: null
    readonly property string lang: Plasmoid.configuration.language || (info ? info.languages[0] : "la")
    readonly property var letters: ({ la: ["II", "III", "IV", "V", "VI", "S", "D"], en: ["M", "T", "W", "T", "F", "S", "S"], pt: ["2ª", "3ª", "4ª", "5ª", "6ª", "S", "D"] })[lang]
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Horae { id: horae }
    function load() {
        const d = new Date(); d.setDate(1); d.setMonth(d.getMonth() + offset);
        horae.ask("month " + Qt.formatDate(d, "yyyy-MM"), r => month = r);
    }
    onOffsetChanged: load()
    Timer {
        id: tick; running: true; repeat: true; triggeredOnStart: true; interval: 60000
        onTriggered: {
            const n = new Date(); root.time = n; interval = 60000 - (n.getSeconds() * 1000 + n.getMilliseconds()) + 20;
            const d = Qt.formatDate(n, "yyyy-MM-dd");
            if (d !== root.today) { root.today = d; root.load(); horae.ask("now", r => root.info = r); }
        }
    }
    fullRepresentation: Leaf {
        inks: root.inks
        id: sheet
        implicitWidth: 290; implicitHeight: 540
        Layout.minimumWidth: 240; Layout.minimumHeight: 460; Layout.preferredWidth: 290; Layout.preferredHeight: 540
        ColumnLayout {
            anchors { fill: parent; margins: 14 }
            spacing: 4
            Item {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumHeight: 180
                Canvas {          // the dial: painted once, again only if resized
                    id: dial
                    anchors.centerIn: parent; width: Math.min(parent.width, parent.height); height: width
                    Connections { target: root; function onInkChanged() { dial.requestPaint(); hands.requestPaint(); } }
                    onPaint: {
                        const c = getContext("2d"), r = width / 2 - 1; c.reset(); c.translate(width / 2, width / 2);
                        c.strokeStyle = root.ink; c.fillStyle = root.ink; c.lineWidth = 1;
                        for (const q of [1, .735]) { c.beginPath(); c.arc(0, 0, r * q, 0, 2 * Math.PI); c.stroke(); }
                        for (let i = 0; i < 60; i++) { c.save(); c.rotate(i * Math.PI / 30); c.beginPath(); c.moveTo(0, -r); c.lineTo(0, -r * (i % 5 ? .965 : .94)); c.stroke(); c.restore(); }
                        c.font = Math.round(r * .165) + "px 'Scriptorium Garamond'"; c.textAlign = "center"; c.textBaseline = "middle";
                        "XII I II III IV V VI VII VIII IX X XI".split(" ").forEach((n, i) => { c.save(); c.rotate(i * Math.PI / 6); c.fillText(n, 0, -r * .84); c.restore(); });
                    }
                }
                Canvas {          // the hands: repainted once a minute
                    id: hands
                    anchors.fill: dial
                    Connections { target: root; function onTimeChanged() { hands.requestPaint(); } }
                    onPaint: {
                        const c = getContext("2d"), r = width / 2, m = root.time.getMinutes(), h = root.time.getHours() % 12 + m / 60; c.reset(); c.translate(r, r); c.fillStyle = root.ink;
                        const hand = (a, l, w) => { c.save(); c.rotate(a); c.beginPath(); c.moveTo(-w * .35, r * .1); c.lineTo(-w, -l * .6); c.lineTo(0, -l); c.lineTo(w, -l * .6); c.lineTo(w * .35, r * .1); c.closePath(); c.fill(); c.restore(); };
                        hand(h * Math.PI / 6, r * .46, r * .035); hand(m * Math.PI / 30, r * .68, r * .023);
                        c.fillStyle = root.rub; c.beginPath(); c.arc(0, 0, r * .03, 0, 2 * Math.PI); c.fill();
                    }
                }
            }
            Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: root.info ? root.info.date[root.lang] : ""; color: root.ink; elide: Text.ElideRight; font { family: "Scriptorium Garamond"; pixelSize: 15 } }
            Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: root.info ? root.info.title : ""; color: root.rub; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight; font { family: "Scriptorium Garamond"; pixelSize: 14; italic: true } }
            Rectangle { Layout.fillWidth: true; Layout.topMargin: 4; implicitHeight: 1; color: root.dim; opacity: .5 }
            RowLayout {
                Layout.fillWidth: true
                component Turn: Text {
                    property int by; color: ma.containsMouse ? root.rub : root.ink; font { family: "Scriptorium Garamond"; pixelSize: 20 }
                    MouseArea { id: ma; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.offset += parent.by }
                }
                Turn { text: "‹"; by: -1; Accessible.name: "Previous month"; Accessible.role: Accessible.Button }
                Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: root.month ? root.month.names[root.lang] : ""; color: root.ink; font { family: "Scriptorium Textura"; pixelSize: 19 } MouseArea { anchors.fill: parent; onClicked: root.offset = 0 } }
                Turn { text: "›"; by: 1; Accessible.name: "Next month"; Accessible.role: Accessible.Button }
            }
            GridLayout {
                columns: 7; rowSpacing: 0; columnSpacing: 0; Layout.fillWidth: true
                Repeater { model: root.letters; delegate: Text { required property string modelData; required property int index; Layout.fillWidth: true; Layout.preferredWidth: 1; horizontalAlignment: Text.AlignHCenter; text: modelData; color: index === 6 ? root.rub : root.dim; font { family: "Scriptorium Garamond"; pixelSize: 12 } } }
                Repeater {
                    model: root.month ? 42 : 0
                    delegate: Item {
                        id: cell
                        required property int index
                        readonly property var day: root.month?.days[index - root.month.first] ?? null
                        readonly property bool now: !!day && root.offset === 0 && day.n === root.time.getDate()
                        Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.preferredHeight: 23
                        Rectangle { visible: cell.now; anchors.centerIn: parent; width: 25; height: 21; color: "transparent"; border { width: 1; color: root.ink } }
                        Text { anchors.centerIn: parent; text: cell.day ? cell.day.n : ""; color: cell.day?.red ? root.rub : root.ink; font { family: "Scriptorium Garamond"; pixelSize: 15; bold: cell.now } }
                        HoverHandler { id: hover; enabled: !!cell.day }
                        ToolTip.visible: hover.hovered && !!cell.day?.title; ToolTip.delay: 300; ToolTip.text: cell.day ? cell.day.title + (cell.day.rank ? "\n" + cell.day.rank : "") : ""
                    }
                }
            }
        }
    }
}

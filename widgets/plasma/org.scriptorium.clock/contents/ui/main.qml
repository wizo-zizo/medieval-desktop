import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    readonly property var inks: Inks { mode: Plasmoid.configuration.theme; palette: Plasmoid.configuration.palette; clear: Plasmoid.configuration.clear }
    readonly property color ink: inks.ink
    readonly property color dim: inks.dim
    readonly property color rub: inks.rub
    property date time: new Date()
    property string today: ""
    property int offset: 0          // months from the present one
    property var month: null
    property var info: null
    property var picked: null       // a day chosen in the calendar; null is today
    readonly property var shown: picked ?? info
    readonly property bool dialed: Plasmoid.configuration.clock
    readonly property string lang: Plasmoid.configuration.language || (info ? info.languages[0] : "la")
    readonly property var letters: ({ la: ["II", "III", "IV", "V", "VI", "S", "D"], en: ["M", "T", "W", "T", "F", "S", "S"], pt: ["2ª", "3ª", "4ª", "5ª", "6ª", "S", "D"] })[lang]
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Plasmoid.contextualActions: [PlasmaCore.Action {
        text: "Transparent"; icon.name: "edit-opacity"; checkable: true; checked: Plasmoid.configuration.clear
        onTriggered: Plasmoid.configuration.clear = !Plasmoid.configuration.clear
    }]
    Horae { id: horae }
    function load() {
        const d = new Date(); d.setDate(1); d.setMonth(d.getMonth() + offset);
        horae.ask("month " + Qt.formatDate(d, "yyyy-MM"), r => month = r);
    }
    function pick(day) { picked = day && !(offset === 0 && day.n === time.getDate()) ? Object.assign({ month: month.names.la }, day) : null; }
    onOffsetChanged: load()
    Timer {
        id: tick; running: true; repeat: true; triggeredOnStart: true; interval: 60000
        onTriggered: {
            const n = new Date(); root.time = n; interval = 60000 - (n.getSeconds() * 1000 + n.getMilliseconds()) + 20;
            const d = Qt.formatDate(n, "yyyy-MM-dd");
            if (d !== root.today) { root.today = d; root.picked = null; root.load(); horae.ask("now", r => root.info = r); }
        }
    }
    fullRepresentation: Leaf {
        inks: root.inks
        id: sheet
        clear: Plasmoid.configuration.clear; paper: Plasmoid.configuration.paper
        ways: root.dialed ? [[290, 584], [580, 328]] : [[290, 328]]      // the dial above the calendar, or beside it
        readonly property bool flat: way === 1
        readonly property bool loose: flat || !root.dialed      // the calendar has the height to itself
        implicitWidth: 290 + rim; implicitHeight: (root.dialed ? 584 : 328) + rim
        Layout.minimumWidth: 140; Layout.minimumHeight: 150; Layout.preferredWidth: implicitWidth; Layout.preferredHeight: implicitHeight
        GridLayout {
            anchors { fill: parent; margins: sheet.px(14) }
            columns: sheet.flat ? 2 : 1; rowSpacing: sheet.px(4); columnSpacing: sheet.px(18)
            Item {
                visible: root.dialed; Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1
                Canvas {          // the dial: painted once, again only if resized
                    id: dial
                    anchors.centerIn: parent; width: Math.min(parent.width, parent.height); height: width
                    Connections { target: root; function onInkChanged() { dial.requestPaint(); hands.requestPaint(); } }
                    Connections { target: sheet; function onClearChanged() { dial.requestPaint(); } }
                    onPaint: {
                        const c = getContext("2d"), r = width / 2 - 1; c.reset(); c.translate(width / 2, width / 2);
                        for (const under of sheet.clear ? [true, false] : [false]) {
                            c.strokeStyle = c.fillStyle = under ? sheet.glow : root.ink; c.lineWidth = under ? 3 : 1;
                            for (const q of [1, .735]) { c.beginPath(); c.arc(0, 0, r * q, 0, 2 * Math.PI); c.stroke(); }
                            for (let i = 0; i < 60; i++) { c.save(); c.rotate(i * Math.PI / 30); c.beginPath(); c.moveTo(0, -r); c.lineTo(0, -r * (i % 5 ? .965 : .94)); c.stroke(); c.restore(); }
                            c.font = Math.round(r * .165) + "px 'Scriptorium Garamond'"; c.textAlign = "center"; c.textBaseline = "middle";
                            "XII I II III IV V VI VII VIII IX X XI".split(" ").forEach((n, i) => { c.save(); c.rotate(i * Math.PI / 6); if (under) c.strokeText(n, 0, -r * .84); c.fillText(n, 0, -r * .84); c.restore(); });
                        }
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
            ColumnLayout {
            Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.fillHeight: sheet.loose; Layout.maximumHeight: sheet.loose ? sheet.px(400) : -1; Layout.alignment: Qt.AlignVCenter; spacing: sheet.px(4)
            Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: root.shown ? root.shown.date[root.lang] : ""; color: root.ink; elide: Text.ElideRight; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(15) } }
            Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; Layout.preferredHeight: sheet.px(36); horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; text: root.shown ? root.shown.title || ({ la: "Hic dies in libro deest", en: "No texts for this day", pt: "Sem textos para este dia" })[root.lang] : ""; color: root.rub; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(14); italic: true } }
            Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: root.shown ? root.shown.rank : ""; color: root.dim; elide: Text.ElideRight; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(12) } }
            Rectangle { Layout.fillWidth: true; Layout.topMargin: sheet.px(4); implicitHeight: 1; color: root.dim; opacity: .5 }
            RowLayout {
                Layout.fillWidth: true
                component Turn: Text {
                    property int by; color: ma.containsMouse ? root.rub : root.ink; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(20) }
                    MouseArea { id: ma; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.offset += parent.by }
                }
                Turn { text: "‹"; by: -1; Accessible.name: "Previous month"; Accessible.role: Accessible.Button }
                Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: root.month ? root.month.names[root.lang] : ""; color: root.ink; font { family: "Scriptorium Textura"; pixelSize: sheet.px(19) } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.offset = 0; root.picked = null; } } }
                Turn { text: "›"; by: 1; Accessible.name: "Next month"; Accessible.role: Accessible.Button }
            }
            GridLayout {
                columns: 7; rowSpacing: 0; columnSpacing: 0; Layout.fillWidth: true; Layout.fillHeight: sheet.loose
                Repeater { model: root.letters; delegate: Text { style: sheet.halo; styleColor: sheet.glow; required property string modelData; required property int index; Layout.fillWidth: true; Layout.preferredWidth: 1; horizontalAlignment: Text.AlignHCenter; text: modelData; color: index === 6 ? root.rub : root.dim; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(12) } } }
                Repeater {
                    model: root.month ? 42 : 0
                    delegate: Item {
                        id: cell
                        required property int index
                        readonly property var day: root.month?.days[index - root.month.first] ?? null
                        readonly property bool now: !!day && root.offset === 0 && day.n === root.time.getDate()
                        readonly property bool chosen: !!day && !!root.picked && root.picked.n === day.n && root.picked.month === root.month.names.la
                        Layout.fillWidth: true; Layout.fillHeight: sheet.loose; Layout.preferredWidth: 1; Layout.preferredHeight: sheet.px(25)
                        Accessible.role: Accessible.Button; Accessible.name: day ? day.date[root.lang] + ", " + day.title : ""; Accessible.ignored: !day; Accessible.onPressAction: root.pick(day)
                        Rectangle { visible: cell.chosen; anchors.centerIn: parent; width: sheet.px(25); height: width; color: sheet.clear ? "transparent" : root.inks.tint; border { width: 1; color: root.rub } }
                        Rectangle { visible: cell.now; anchors.centerIn: parent; width: sheet.px(25); height: width; color: "transparent"; border { width: 1; color: root.ink } }
                        Text { style: sheet.halo; styleColor: sheet.glow; anchors { centerIn: parent; verticalCenterOffset: -sheet.px(2) } text: cell.day ? cell.day.n : ""; color: cell.day?.red ? root.rub : root.ink; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(15); bold: cell.now } }
                        Rectangle {      // the colour of the day
                            readonly property bool hollow: root.inks.dark && cell.day?.color === "black"
                            visible: !!cell.day?.title; anchors { centerIn: parent; verticalCenterOffset: sheet.px(9) }
                            width: sheet.px(12); height: hollow ? sheet.px(3) : sheet.px(2); color: cell.day ? (root.inks.dark ? cell.day.hexDark : cell.day.hex) : "transparent"; border { width: hollow ? 1 : 0; color: root.inks.rule }
                        }
                        HoverHandler { id: hover; enabled: !!cell.day; cursorShape: Qt.PointingHandCursor }
                        TapHandler { enabled: !!cell.day; onTapped: root.pick(cell.day) }
                        ToolTip.visible: hover.hovered && !!cell.day?.title; ToolTip.delay: 300; ToolTip.text: cell.day ? cell.day.title + (cell.day.rank ? "\n" + cell.day.rank : "") : ""
                    }
                }
            }
            }
        }
    }
}

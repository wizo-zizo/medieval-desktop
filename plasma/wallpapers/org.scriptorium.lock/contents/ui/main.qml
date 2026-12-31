// The scenery of the lock screen: a painting, and a prayer book lying open in front of it at the present hour. The password box and everything that checks it stay KDE's own.
import QtQuick
import org.kde.plasma.plasmoid
WallpaperItem {
    id: root
    property var info: null
    property var month: null
    property var prayer: null       // the text of the hour
    property string reading: ""
    property string today: ""
    property date time: new Date()
    readonly property string lang: info ? info.languages[0] : "la"
    readonly property var letters: ({ la: ["II", "III", "IV", "V", "VI", "S", "D"], en: ["M", "T", "W", "T", "F", "S", "S"], pt: ["2ª", "3ª", "4ª", "5ª", "6ª", "S", "D"] })[lang]
    readonly property bool locked: Qt.application.name.startsWith("kscreenlocker")
    property alias tones: inks
    Inks { id: inks }
    Horae { id: horae }
    Rectangle { anchors.fill: parent; color: inks.page }
    Image {
        anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false
        source: root.configuration.Image; sourceSize { width: root.width * Screen.devicePixelRatio; height: 0 }
    }
    Timer {
        running: true; repeat: true; triggeredOnStart: true; interval: 60000
        onTriggered: {
            const n = new Date(); root.time = n; interval = 60000 - (n.getSeconds() * 1000 + n.getMilliseconds()) + 20;
            if (!root.configuration.ShowFeast || root.info && n.getMinutes() % 5) return;
            horae.ask("now", r => {
                if (!r) return; root.info = r; const day = Qt.formatDate(n, "yyyy-MM-dd"), key = r.hours[r.index].key;
                if (day !== root.today) { root.today = day; horae.ask("month " + day.slice(0, 7), m => root.month = m); }
                if (key + day !== root.reading) { root.reading = key + day; horae.ask("text " + key + " qt -l " + r.languages[0], t => root.prayer = t); }
            });
        }
    }
    // The book lies above the picture and beside the password box, and takes no clicks. KDE blurs the picture while the box is open; laid on the window instead, the pages stay sharp.
    Item {
        id: book
        parent: root.locked && root.Window.window ? root.Window.window.contentItem : root
        z: 1000; enabled: false; anchors.fill: parent
        readonly property bool two: width > height * 1.3
        readonly property real u: two ? Math.min(height / 900, width / 1600) : Math.min(height / 1300, width / 800)
        readonly property real gap: 26 * u
        readonly property real wide: two ? (width - 400 * u) / 2 - gap * 1.6 : width - 2 * gap
        component Page: Rectangle {
            default property alias content: inner.data
            y: book.gap; width: book.wide; height: book.two ? book.height - 2 * book.gap : book.height * .5; color: inks.page; border { width: 1; color: inks.rule }
            Plate { id: edge; anchors { fill: parent; margins: 4 } inks: root.tones; w: 30 * book.u }
            Rectangle { anchors { fill: parent; margins: edge.w + 6 } color: "transparent"; border { width: 1; color: inks.rule } }
            Rectangle { anchors { fill: parent; margins: edge.w + 10 } color: "transparent"; border { width: 1; color: inks.thin } }
            Column { id: inner; anchors { fill: parent; margins: edge.w + 10 + 20 * book.u } spacing: 7 * book.u }
        }
        component Line: Plate { inks: root.tones; rows: false; width: parent.width; height: 14 * book.u; w: 14 * book.u }
        component Say: Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; color: inks.ink; font { family: "Scriptorium Garamond"; pixelSize: 18 * book.u } }
        Page {      // the verso: the time, and the hour of prayer it falls in
            x: book.gap
            Say { text: Qt.formatTime(root.time, Qt.locale().timeFormat(Locale.ShortFormat).replace(/[:.]ss?/, "")); font.pixelSize: 104 * book.u; lineHeight: .82 }
            Say { text: root.info ? root.info.date[root.lang] : Qt.formatDate(root.time, Qt.locale().dateFormat(Locale.LongFormat)); font.pixelSize: 20 * book.u }
            Line { }
            Say { visible: !!root.prayer; text: root.prayer?.title ?? ""; color: inks.rub; font { family: "Scriptorium Textura"; pixelSize: 34 * book.u } }
            Item {
                id: column; width: parent.width; height: parent.height - y; clip: true
                // set solid like an early printed book: no new lines, no editor's notes, and the first letter apart
                readonly property var cut: {
                    if (!root.prayer) return ["", ""];
                    let t = root.prayer.rows.map(r => r[0]).join(" ").replace(/<font color="#6d6152"[^>]*>[^<]*<\/font>/g, "").replace(/<br>/g, " ").replace(/\s+/g, " "), m;
                    while ((m = t.match(/^(?:\s+|<font[^>]*>(?![A-Za-zÀ-žǼ-ǿ]<\/font>)[^<]*<\/font>)/u))) t = t.slice(m[0].length);
                    m = t.match(/^(?:<font[^>]*>)?([A-Za-zÀ-žǼ-ǿ])(?:<\/font>)?/u);
                    return [m ? m[1] : "", (m ? t.slice(m[0].length) : t).slice(0, 4000).replace(/<[^>]*$/, "").replace(/#8e2a1e/g, inks.rub)];
                }
                Initial { id: great; visible: !!root.prayer; inks: root.tones; word: column.cut[0]; width: 118 * book.u; height: width }
                Text {
                    width: parent.width; height: Math.floor(parent.height / (font.pixelSize * 1.3)) * font.pixelSize * 1.3; clip: true; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignJustify; textFormat: Text.StyledText; color: inks.ink; lineHeightMode: Text.FixedHeight; lineHeight: font.pixelSize * 1.3
                    text: column.cut[1]; font { family: "Scriptorium Textura"; pixelSize: 21 * book.u }
                    onLineLaidOut: l => { if (l.y < great.height) { l.x = great.width + 12 * book.u; l.width = width - l.x; } }
                }
            }
        }
        Page {      // the recto: the feast, the hours of the day and the month
            visible: book.two && !!root.info; x: book.width - width - book.gap
            Say { text: root.info?.title ?? ""; color: inks.rub; font { family: "Scriptorium Textura"; pixelSize: 27 * book.u } }
            Say { text: root.info?.rank ?? ""; color: inks.dim; font.italic: true }
            Line { }
            Grid {
                columns: 2; width: parent.width; columnSpacing: 26 * book.u; flow: Grid.TopToBottom; rows: 4
                Repeater {
                    model: root.info ? root.info.hours.slice(0, 8) : []
                    Item {
                        required property var modelData
                        required property int index
                        readonly property bool here: index === root.info.index
                        width: (parent.width - parent.columnSpacing) / 2; height: 35 * book.u
                        Text { anchors.verticalCenter: parent.verticalCenter; text: (parent.here ? "❧ " : "") + modelData[root.lang]; color: parent.here ? inks.rub : inks.ink; font { family: "Scriptorium Textura"; pixelSize: 23 * book.u } }
                        Text { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: modelData.start; color: parent.here ? inks.rub : inks.dim; font { family: "Scriptorium Garamond"; pixelSize: 18 * book.u } }
                    }
                }
            }
            Line { }
            Say { text: root.month?.names[root.lang] ?? ""; font { family: "Scriptorium Textura"; pixelSize: 27 * book.u } }
            Grid {
                id: days
                columns: 7; width: parent.width; readonly property real cell: width / 7; readonly property real tall: Math.min(50 * book.u, (parent.height - y - end.height - 30 * book.u) / 7)
                Repeater { model: root.letters; Text { required property string modelData; required property int index; width: days.cell; height: days.tall; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; text: modelData; color: index === 6 ? inks.rub : inks.dim; font { family: "Scriptorium Garamond"; pixelSize: 17 * book.u } } }
                Repeater {
                    model: root.month ? 42 : 0
                    Item {
                        required property int index
                        readonly property var day: root.month?.days[index - root.month.first] ?? null
                        readonly property bool now: !!day && day.n === root.time.getDate()
                        width: days.cell; height: days.tall
                        Rectangle { visible: parent.now; anchors.centerIn: parent; width: 36 * book.u; height: width; color: inks.rub }
                        Text { anchors { centerIn: parent; verticalCenterOffset: -2 * book.u } text: parent.day?.n ?? ""; color: parent.now ? inks.on : parent.day?.red ? inks.rub : inks.ink; font { family: "Scriptorium Garamond"; pixelSize: 22 * book.u } }
                        Rectangle { visible: !!parent.day?.title && !parent.now; anchors { centerIn: parent; verticalCenterOffset: 14 * book.u } width: 18 * book.u; height: 2.5 * book.u; color: parent.day ? (inks.dark ? parent.day.hexDark : parent.day.hex) : "transparent"; border { width: inks.dark && parent.day?.color === "black" ? 1 : 0; color: inks.rule } }
                    }
                }
            }
            Line { }
            Item {      // the foot of the page, where the old books keep their jokes: a figure, and what it has to say today
                id: end
                width: parent.width; height: 112 * book.u
                readonly property var cast: ["sermon", "hunter", "citole", "revenge", "piper", "hare"]
                Puppet { id: droll; name: end.cast[root.time.getDate() % end.cast.length]; live: stir.running; height: parent.height; width: what ? height * what.w / what.h : height }
                Timer { id: stir; interval: 6000 } Connections { target: root; function onTimeChanged() { stir.restart(); } }      // it moves a little when the minute turns
                Say { anchors { left: droll.right; leftMargin: 14 * book.u; right: parent.right; verticalCenter: parent.verticalCenter } horizontalAlignment: Text.AlignLeft; text: root.info?.quip ?? ""; font { italic: true; pixelSize: 20 * book.u } }
            }
        }
        Ribbon { visible: !!root.info; day: root.info; inks: root.tones; x: book.gap + book.wide - 78 * book.u; y: book.gap - 6 * book.u; width: 17 * book.u; height: 150 * book.u }
    }
}

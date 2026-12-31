import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root
    readonly property var inks: Inks { mode: Plasmoid.configuration.theme; palette: Plasmoid.configuration.palette; clear: Plasmoid.configuration.clear }
    readonly property string lang: Plasmoid.configuration.translation ? " -l " + Plasmoid.configuration.translation : ""
    property var page: null         // the open chapter
    property var books: []
    property string error: ""
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Plasmoid.contextualActions: [
        PlasmaCore.Action { text: "Transparent"; icon.name: "edit-opacity"; checkable: true; checked: Plasmoid.configuration.clear; onTriggered: Plasmoid.configuration.clear = !Plasmoid.configuration.clear },
        PlasmaCore.Action { text: "Passing verses"; icon.name: "document-edit"; checkable: true; checked: Plasmoid.configuration.passing; onTriggered: Plasmoid.configuration.passing = !Plasmoid.configuration.passing },
        PlasmaCore.Action { text: "Show a verse now"; icon.name: "view-refresh"; onTriggered: root.pass() }
    ]
    Horae { id: biblia; tool: "biblia" }
    function open(b, k) { biblia.ask("chapter " + b + " " + k + lang, (r, e) => { error = e; if (!r) return; page = r; Plasmoid.configuration.book = r.book; Plasmoid.configuration.chapter = r.chapter; }); }
    function turn(by) {
        if (!page) return; const k = page.chapter + by, i = books.findIndex(b => b[0] === page.book);
        if (k >= 1 && k <= page.chapters) open(page.book, k); else if (by > 0 && i < books.length - 1) open(books[i + 1][0], 1); else if (by < 0 && i > 0) open(books[i - 1][0], 1);
    }
    function load() { biblia.ask("books" + lang, r => { if (r) books = r.books; }); open(Plasmoid.configuration.book, Plasmoid.configuration.chapter); }
    onLangChanged: load()
    Component.onCompleted: load()

    // the passing verses: drawn over the screen for some seconds, through which clicks go; none over a full-screen window
    function pass() { biblia.ask("verse" + lang, r => { if (!r) return; verse.active = false; verse.said = r; verse.active = true; }); }
    TaskManager.TasksModel { id: tasks; groupMode: TaskManager.TasksModel.GroupDisabled }
    Timer {
        running: Plasmoid.configuration.passing && Plasmoid.configuration.every > 0; repeat: true
        function next() { return Math.round(Plasmoid.configuration.every * 60000 * (.5 + Math.random())); }
        interval: next()
        onTriggered: { interval = next(); if (!tasks.activeTask.valid || !tasks.data(tasks.activeTask, TaskManager.AbstractTasksModel.IsFullScreen)) root.pass(); }
    }
    Loader { id: verse; property var said: null; active: false; sourceComponent: Verse { said: verse.said; inks: root.inks; stay: Plasmoid.configuration.stay; home: root; onGone: Qt.callLater(() => verse.active = false) } }

    fullRepresentation: Leaf {
        id: sheet
        inks: root.inks; clear: Plasmoid.configuration.clear; paper: Plasmoid.configuration.paper
        implicitWidth: 560; implicitHeight: 440
        ways: [[width - rim, height - rim]]       // the letters have their own size, and more paper shows more text
        Layout.minimumWidth: 220; Layout.minimumHeight: 180; Layout.preferredWidth: implicitWidth; Layout.preferredHeight: implicitHeight
        readonly property int size: Plasmoid.configuration.size
        readonly property bool paired: root.page?.translation !== "la"
        readonly property bool aside: width > size * 22         // side by side, or the translation under each verse when narrow
        property bool choosing: false
        property string chosen: ""
        component Say: Text { style: sheet.halo; styleColor: sheet.glow; color: root.inks.ink; font { family: "Scriptorium Garamond"; pixelSize: sheet.size } }
        component Turn: Say { property int by; color: ma.containsMouse ? root.inks.rub : root.inks.ink; font.pixelSize: 24; Accessible.role: Accessible.Button; MouseArea { id: ma; anchors { fill: parent; margins: -6 } hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { sheet.choosing = false; root.turn(parent.by); } } }
        ColumnLayout {
            anchors { fill: parent; margins: 12 } spacing: 5
            RowLayout {
                Layout.fillWidth: true
                Turn { text: "‹"; by: -1; Accessible.name: "Previous chapter" }
                Say {
                    Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; color: head.containsMouse || sheet.choosing ? root.inks.rub : root.inks.ink; font { family: "Scriptorium Textura"; pixelSize: 25 }
                    text: root.page ? root.page.la + (root.page.chapters > 1 ? " " + root.page.chapter : "") : root.error ? "" : "Biblia Sacra"; Accessible.role: Accessible.Button; Accessible.name: "Choose a book"
                    MouseArea { id: head; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { sheet.choosing = !sheet.choosing; sheet.chosen = ""; } }
                }
                Turn { text: "›"; by: 1; Accessible.name: "Next chapter" }
            }
            Plate { Layout.fillWidth: true; implicitHeight: w; inks: root.inks; rows: false; w: 11; visible: sheet.body > 0 }
            Say { visible: !!root.error && !root.page; text: root.error; Layout.fillWidth: true; wrapMode: Text.WordWrap }
            ListView {
                id: list
                visible: !sheet.choosing; Layout.fillWidth: true; Layout.fillHeight: true; clip: true; model: root.page?.verses ?? []; boundsBehavior: Flickable.StopAtBounds; spacing: 4; cacheBuffer: 600; activeFocusOnTab: true
                onModelChanged: positionViewAtBeginning()
                Keys.onPressed: e => { if (e.key === Qt.Key_Right) root.turn(1); else if (e.key === Qt.Key_Left) root.turn(-1); else if (e.key === Qt.Key_Down) flick(0, -900); else if (e.key === Qt.Key_Up) flick(0, 900); else if (e.key === Qt.Key_Space) contentY = Math.min(contentY + height * .9, Math.max(0, contentHeight - height)); else return; e.accepted = true; }
                TapHandler { onTapped: list.forceActiveFocus() }
                // a chapter turned is a leaf turned: it swings in from the spine
                transform: Rotation { id: leafturn; origin { x: 0; y: list.height / 2 } axis { x: 0; y: 1; z: 0 } }
                NumberAnimation { id: turning; target: leafturn; property: "angle"; from: 84; to: 0; duration: 420; easing.type: Easing.OutCubic }
                Connections { target: root; function onPageChanged() { turning.restart(); } }
                delegate: Grid {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool first: index === 0
                    width: list.width; columns: sheet.aside && sheet.paired ? 2 : 1; columnSpacing: 16; rowSpacing: 1; bottomPadding: 1
                    readonly property real half: columns === 2 ? (width - columnSpacing) / 2 : width
                    Item {      // the Latin; the first verse opens with an engraved capital
                        width: row.half; height: Math.max(latin.height, great.visible ? great.height + 4 : 0)
                        Initial { id: great; visible: row.first && !!letter; inks: root.inks; word: row.modelData[1]; width: Math.round(sheet.size * 3.1); height: width }
                        Say {
                            id: latin; width: parent.width; wrapMode: Text.WordWrap; textFormat: Text.StyledText
                            text: (row.first ? "" : "<font color=\"" + root.inks.rub + "\">" + row.modelData[0] + "</font> ") + (great.visible ? row.modelData[1].replace(/^[^A-Za-zÀ-žǼ-ǿ]*[A-Za-zÀ-žǼ-ǿ]/u, "") : row.modelData[1])
                            onLineLaidOut: l => { if (great.visible && l.y < great.height - 4) { l.x = great.width + 7; l.width = width - l.x; } }
                        }
                    }
                    Say { visible: sheet.paired && text; width: row.half; wrapMode: Text.WordWrap; textFormat: Text.StyledText; color: root.inks.dim; text: row.modelData[2] ? "<font color=\"" + root.inks.rub + "\">" + row.modelData[0] + "</font> " + row.modelData[2] : "" }
                }
            }
            Flickable {      // the table of books, then of chapters
                visible: sheet.choosing; Layout.fillWidth: true; Layout.fillHeight: true; clip: true; contentHeight: table.height; boundsBehavior: Flickable.StopAtBounds
                Flow {
                    id: table
                    width: parent.width; spacing: 5
                    component Pick: Rectangle {
                        id: pick
                        property string label
                        property bool here: false
                        signal picked()
                        width: word.width + 14; height: word.height + 6; color: hov.hovered ? root.inks.tint : "transparent"; border { width: 1; color: here ? root.inks.rub : root.inks.thin }
                        Say { id: word; anchors.centerIn: parent; text: pick.label; color: pick.here || hov.hovered ? root.inks.rub : root.inks.ink; font.pixelSize: 15 }
                        HoverHandler { id: hov; cursorShape: Qt.PointingHandCursor } TapHandler { onTapped: pick.picked() } Accessible.role: Accessible.Button; Accessible.name: label
                    }
                    Repeater { model: sheet.choosing && !sheet.chosen ? root.books : []; Pick { required property var modelData; label: modelData[1]; here: root.page?.book === modelData[0]; onPicked: biblia.ask("chapter " + modelData[0] + " 1" + root.lang, r => { if (!r) return; if (r.chapters === 1) { sheet.choosing = false; root.open(r.book, 1); } else { sheet.chosen = r.book; many.model = r.chapters; } }) } }
                    Repeater { id: many; Pick { required property int index; visible: !!sheet.chosen; label: index + 1; here: root.page?.book === sheet.chosen && root.page?.chapter === index + 1; onPicked: { const b = sheet.chosen; sheet.choosing = false; sheet.chosen = ""; root.open(b, index + 1); } } }
                }
            }
        }
    }
}

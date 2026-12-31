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
        PlasmaCore.Action { text: "Remarks among them"; icon.name: "face-smile"; checkable: true; checked: Plasmoid.configuration.remarks; onTriggered: Plasmoid.configuration.remarks = !Plasmoid.configuration.remarks },
        PlasmaCore.Action { text: "Show a verse now"; icon.name: "view-refresh"; onTriggered: root.pass(true) }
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

    // the passing verses: they lie on the desktop for some seconds, under the windows, and clicks go through. While windows cover everything one waits for some room, unless it was asked for.
    function show(r, sure) { if (!r) return; verse.active = false; verse.said = r; verse.sure = !!sure; verse.active = true; }
    function pass(sure) { biblia.ask("verse" + lang, r => show(r, sure)); }
    // one time in three, a remark on what is happening: the hour, the feast, the weather, a battery running low
    Horae { id: titivillus; tool: "titivillus" }
    function remark() { titivillus.ask("" + lang, r => show(r ? { la: r.quip, text: "", ref: "", quip: true } : null)); }
    TaskManager.TasksModel { id: tasks; groupMode: TaskManager.TasksModel.GroupDisabled }
    Timer {      // the first comes a minute after the widget is loaded, so it is seen that they work
        id: pace
        property bool first: true
        running: Plasmoid.configuration.passing && Plasmoid.configuration.every > 0; repeat: true; interval: 60000
        onRunningChanged: { first = true; interval = 60000; }
        onTriggered: {
            interval = Math.max(60000, Math.round(Plasmoid.configuration.every * 60000 * (.6 + .8 * Math.random())));
            if (!tasks.activeTask.valid || !tasks.data(tasks.activeTask, TaskManager.AbstractTasksModel.IsFullScreen)) { if (!first && Plasmoid.configuration.remarks && Math.random() < .34) root.remark(); else root.pass(); }
            first = false;
        }
    }
    // what lies on the screen now, as [x, y, width, height, weight]: a verse looks for a place clear of it
    TaskManager.VirtualDesktopInfo { id: desk }
    function taken() {
        const out = [];
        for (let i = 0; i < tasks.count; i++) {
            const t = tasks.index(i, 0), T = TaskManager.AbstractTasksModel, r = tasks.data(t, T.Geometry), on = tasks.data(t, T.VirtualDesktops) ?? [];
            if (r && !tasks.data(t, T.IsMinimized) && (tasks.data(t, T.IsOnAllVirtualDesktops) || on.some(d => d === desk.currentDesktop))) out.push([r.x, r.y, r.width, r.height, 1]);
        }
        let p = root; while (p && !("cellWidth" in p && "cellHeight" in p)) p = p.parent;      // the desktop's own layout, with all the widgets in it
        for (const c of p?.children ?? []) if ("applet" in c && c.visible) { const g = c.mapToGlobal(0, 0); out.push([g.x, g.y, c.width, c.height, 3]); }
        return out;
    }
    Loader { id: verse; property var said: null; property bool sure: false; active: false; sourceComponent: Verse { said: verse.said; inks: root.inks; stay: Plasmoid.configuration.stay; home: root; taken: root.taken(); sure: verse.sure; onCrowded: { pace.interval = 90000; pace.restart(); } onGone: Qt.callLater(() => verse.active = false) } }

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
                Item { Layout.fillWidth: true }
                component Open: Rectangle {      // the book and the chapter are two things to press, each opening its own table
                    id: open
                    property alias label: name.text
                    property bool on: false
                    signal pressed()
                    implicitWidth: name.implicitWidth + 20; implicitHeight: name.implicitHeight + 4; color: on || over.hovered ? root.inks.tint : "transparent"; border { width: 1; color: on || over.hovered ? root.inks.rub : root.inks.thin }
                    Say { id: name; anchors.centerIn: parent; color: open.on || over.hovered ? root.inks.rub : root.inks.ink; font { family: "Scriptorium Textura"; pixelSize: 21 } }
                    HoverHandler { id: over; cursorShape: Qt.PointingHandCursor } TapHandler { onTapped: open.pressed() } Accessible.role: Accessible.Button; Accessible.name: label
                }
                Open { label: (root.page ? root.page.la : "Biblia Sacra") + " ▾"; on: sheet.choosing && !sheet.chosen; onPressed: { sheet.choosing = !on; sheet.chosen = ""; } }
                Open { visible: (root.page?.chapters ?? 1) > 1; label: (root.page?.chapter ?? "") + " ▾"; on: sheet.choosing && !!sheet.chosen; onPressed: { if (on) { sheet.choosing = false; return; } many.model = root.page.chapters; sheet.chosen = root.page.book; sheet.choosing = true; } }
                Item { Layout.fillWidth: true }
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

import QtQuick
import QtQuick.Layouts
import QtCore
import Qt.labs.folderlistmodel
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.taskmanager as TaskManager
import "drolls/marginalia.js" as M

PlasmoidItem {
    id: root
    readonly property var inks: Inks { mode: Plasmoid.configuration.theme; palette: Plasmoid.configuration.palette; clear: Plasmoid.configuration.clear }
    property var mine: []           // the user's own pictures
    readonly property var cast: Object.keys(M.book).concat(mine)
    property string shown: "sermon"
    property string last
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Plasmoid.contextualActions: [
        PlasmaCore.Action { text: "Transparent"; icon.name: "edit-opacity"; checkable: true; checked: Plasmoid.configuration.clear; onTriggered: Plasmoid.configuration.clear = !Plasmoid.configuration.clear },
        PlasmaCore.Action { text: "Visits"; icon.name: "system-users"; checkable: true; checked: Plasmoid.configuration.visits; onTriggered: Plasmoid.configuration.visits = !Plasmoid.configuration.visits },
        PlasmaCore.Action { text: "Call one now"; icon.name: "view-refresh"; onTriggered: root.call() }
    ]
    Horae { id: horae }
    FolderListModel {
        folder: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/scriptorium/marginalia"; nameFilters: ["*.gif", "*.webp", "*.png", "*.GIF"]; showDirs: false
        onStatusChanged: if (status === FolderListModel.Ready) { const a = []; for (let i = 0; i < count; i++) a.push(String(get(i, "fileUrl"))); root.mine = a; root.next(); }
    }
    function any(from, not) { const a = from.filter(x => x !== not); return (a.length ? a : from)[Math.floor(Math.random() * Math.max(1, a.length))] ?? "sermon"; }
    function next() { const w = Plasmoid.configuration.which; shown = w === "own" ? any(mine, shown) : w ? w : any(cast, shown); }
    Connections { target: Plasmoid.configuration; function onWhichChanged() { root.next(); } }
    Timer { interval: 600000; running: !Plasmoid.configuration.which || Plasmoid.configuration.which === "own"; repeat: true; onTriggered: root.next() }

    function call() {
        const who = any(cast, last); last = who;
        const come = says => { visit.active = false; visit.who = who; visit.says = says; visit.active = true; };
        if (Plasmoid.configuration.speak) horae.ask("quip", r => come(r ? r.quip : "")); else come("");
    }
    TaskManager.TasksModel { id: tasks; groupMode: TaskManager.TasksModel.GroupDisabled }
    Timer {
        running: Plasmoid.configuration.visits; repeat: true
        function next() { return Math.round(Plasmoid.configuration.every * 60000 * (.5 + Math.random())); }
        interval: next()
        onTriggered: { interval = next(); if (!visit.active && (!tasks.activeTask.valid || !tasks.data(tasks.activeTask, TaskManager.AbstractTasksModel.IsFullScreen))) root.call(); }
    }
    Loader {
        id: visit; property string who; property string says; active: false
        sourceComponent: Visit {
            name: visit.who; says: visit.says; inks: root.inks; onGone: Qt.callLater(() => visit.active = false)
            area: { const s = root.Screen, r = Plasmoid.containment?.availableScreenRect ?? null; return r && r.width > 0 ? Qt.rect(s.virtualX + r.x, s.virtualY + r.y, r.width, r.height) : Qt.rect(s.virtualX, s.virtualY, s.width, s.height - 48); }
        }
    }
    fullRepresentation: Leaf {
        inks: root.inks; clear: Plasmoid.configuration.clear; paper: Plasmoid.configuration.paper
        implicitWidth: 400; implicitHeight: 290; ways: [[372, 262]]
        Layout.minimumWidth: 120; Layout.minimumHeight: 100; Layout.preferredWidth: implicitWidth; Layout.preferredHeight: implicitHeight
        Puppet { id: figure; anchors { fill: parent; margins: 10 } name: root.shown; live: over.hovered || stir.running }
        Timer { id: stir; interval: 7000 }      // how long it moves
        Timer { interval: 45000; running: true; repeat: true; onTriggered: stir.restart() }
        Connections { target: root; function onShownChanged() { stir.restart(); } }
        TapHandler { onTapped: root.next() }
        HoverHandler { id: over; cursorShape: Qt.PointingHandCursor }
    }
}

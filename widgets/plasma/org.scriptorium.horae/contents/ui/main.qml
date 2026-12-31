import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    readonly property var inks: Inks { mode: Plasmoid.configuration.theme; palette: Plasmoid.configuration.palette; clear: Plasmoid.configuration.clear }
    readonly property color ink: inks.ink
    readonly property color dim: inks.dim
    readonly property color rub: inks.rub
    property var now: null
    property string error: ""
    property string stamp: ""
    readonly property var langs: Plasmoid.configuration.languages ? Plasmoid.configuration.languages.split(",") : (now ? now.languages : ["la"])
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Plasmoid.contextualActions: [PlasmaCore.Action {
        text: "Transparent"; icon.name: "edit-opacity"; checkable: true; checked: Plasmoid.configuration.clear
        onTriggered: Plasmoid.configuration.clear = !Plasmoid.configuration.clear
    }]
    toolTipMainText: now ? now.hours[now.index][langs[0]] : ""
    toolTipSubText: now ? now.title : ""

    function refresh() { horae.ask("now", (r, e) => { now = r ?? now; error = e; }); }
    function toggle(l) {
        let s = langs.filter(x => x !== l);
        if (s.length === langs.length) s.push(l);
        if (s.length) Plasmoid.configuration.languages = s.join(",");
    }
    Horae { id: horae }
    // the shortcut opens the same sheet above the windows, ready for the arrow keys
    activationTogglesExpanded: false
    Plasmoid.onActivated: chooser.active = !chooser.active
    Loader {
        id: chooser; active: false
        sourceComponent: Chooser { host: root; onClosing: Qt.callLater(() => chooser.active = false) }
    }
    Component.onCompleted: if (!Plasmoid.configuration.keyed) {      // offered once; after that the user's choice stands
        Plasmoid.configuration.keyed = true;
        if (Plasmoid.globalShortcut.toString() === "") Plasmoid.globalShortcut = "Meta+H";
    }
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

    fullRepresentation: Hours { host: root; clear: Plasmoid.configuration.clear; paper: Plasmoid.configuration.paper; onChosen: key => root.read(key) }
}

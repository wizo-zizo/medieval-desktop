import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: root
    readonly property var inks: Inks { mode: Plasmoid.configuration.theme; palette: Plasmoid.configuration.palette; clear: Plasmoid.configuration.clear }
    readonly property color ink: inks.ink
    readonly property color dim: inks.dim
    readonly property color rub: inks.rub
    // Spotify when it is open, otherwise whatever is playing
    property var spotify: null
    readonly property var player: spotify ?? mpris.currentPlayer
    readonly property bool playing: player?.playbackStatus === Mpris.PlaybackStatus.Playing
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Plasmoid.contextualActions: [PlasmaCore.Action {
        text: "Transparent"; icon.name: "edit-opacity"; checkable: true; checked: Plasmoid.configuration.clear
        onTriggered: Plasmoid.configuration.clear = !Plasmoid.configuration.clear
    }]
    toolTipMainText: player?.track ?? ""
    toolTipSubText: player?.artist ?? ""
    Mpris.Mpris2Model { id: mpris }
    Instantiator {
        model: mpris
        delegate: QtObject {
            required property var container
            readonly property bool match: (container?.desktopEntry ?? "").toLowerCase().includes("spotify") || (container?.identity ?? "") === "Spotify"
            Component.onCompleted: if (match) root.spotify = container
            onMatchChanged: if (match) root.spotify = container
            Component.onDestruction: if (root.spotify === container) root.spotify = null
        }
    }
    // a word about the silence while nothing plays
    property string quip: ""
    Horae { id: titivillus; tool: "titivillus" }
    onPlayerChanged: if (!player) titivillus.ask("about silence", r => quip = r ? r.quip : "")
    Component.onCompleted: playerChanged()
    fullRepresentation: Leaf {
        inks: root.inks
        id: sheet
        clear: Plasmoid.configuration.clear; paper: Plasmoid.configuration.paper
        ways: [[420, 176], [214, 372]]           // the picture beside the title, or above it
        readonly property bool tall: way === 1
        readonly property string song: root.player?.track || (root.player ? root.player.identity : "Silentium")
        readonly property bool pictured: art.status === Image.Ready
        implicitWidth: 420 + rim; implicitHeight: 176 + rim
        Layout.minimumWidth: 110; Layout.minimumHeight: 70; Layout.preferredWidth: implicitWidth; Layout.preferredHeight: implicitHeight
        // the position is asked for only while music plays and the widget can be seen
        Timer { interval: 1000; repeat: true; running: root.playing && sheet.visible; triggeredOnStart: true; onTriggered: root.player.updatePosition() }
        ColumnLayout {
            anchors { fill: parent; margins: sheet.px(11) }
            spacing: sheet.px(8)
            GridLayout {
                Layout.fillWidth: true; Layout.fillHeight: true
                columns: sheet.tall ? 1 : 2; columnSpacing: sheet.px(14); rowSpacing: sheet.px(8)
                Rectangle {      // the cover in a printer's double rule, or the title's first letter
                    readonly property real side: sheet.tall ? Math.min(sheet.width - sheet.px(58), sheet.height - sheet.px(210)) : Math.min(sheet.height - sheet.px(116), sheet.width - sheet.px(298))
                    Layout.preferredWidth: side; Layout.preferredHeight: side; Layout.alignment: Qt.AlignCenter
                    color: root.inks.page; border { width: 1; color: root.inks.rule }
                    Initial { visible: !sheet.pictured; anchors { fill: parent; margins: sheet.px(3) } inks: root.inks; word: sheet.song }
                    Rectangle { visible: sheet.pictured; anchors { fill: art; margins: -1 } color: "transparent"; border { width: 1; color: root.inks.thin } }
                    Image { id: art; anchors { fill: parent; margins: sheet.px(4) } source: root.player?.artUrl ?? ""; sourceSize { width: 512; height: 512 } fillMode: Image.PreserveAspectCrop; asynchronous: true }
                }
                ColumnLayout {
                    Layout.fillWidth: true; Layout.alignment: Qt.AlignVCenter; spacing: 0
                    RowLayout {      // beside a cover, the capital opens the title itself
                        spacing: sheet.px(4); Layout.fillWidth: true
                        Initial { visible: sheet.pictured && !!letter && !sheet.tall; inks: root.inks; word: sheet.song; Layout.preferredWidth: sheet.px(30); Layout.preferredHeight: sheet.px(30) }
                        Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; horizontalAlignment: sheet.tall ? Text.AlignHCenter : Text.AlignLeft; text: sheet.pictured && !sheet.tall && /^[A-Za-zÀ-ž]/.test(sheet.song) ? sheet.song.slice(1) : sheet.song; color: root.ink; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: "Scriptorium Textura"; pixelSize: sheet.px(22) } }
                    }
                    RowLayout {
                        spacing: sheet.px(10); Layout.fillWidth: true
                        ColumnLayout {
                            spacing: 0; Layout.fillWidth: true
                            Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; horizontalAlignment: sheet.tall ? Text.AlignHCenter : Text.AlignLeft; text: root.player?.artist ?? ""; color: root.ink; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(16) } }
                            Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; horizontalAlignment: sheet.tall ? Text.AlignHCenter : Text.AlignLeft; text: root.player ? root.player.album : root.quip; wrapMode: root.player ? Text.NoWrap : Text.WordWrap; maximumLineCount: root.player ? 1 : 3; color: root.dim; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(14); italic: true } }
                        }
                        Loader { active: !sheet.tall; visible: active; sourceComponent: marks }
                    }
                }
            }
            Staff {
                Layout.fillWidth: true; Layout.preferredHeight: sheet.px(46)
                inks: root.inks; clear: sheet.clear; glow: sheet.glow; live: root.player?.length > 0
                done: root.player?.length > 0 ? Math.min(1, root.player.position / root.player.length) : 0
                onSought: to => { if (root.player.canSeek) root.player.position = to * root.player.length; }
            }
            Loader { active: sheet.tall; visible: active; Layout.alignment: Qt.AlignHCenter; sourceComponent: marks }
            Component {
                id: marks
                RowLayout {
                    spacing: sheet.px(16)
                    component Mark: Canvas {
                        id: mark
                        property var paths: []
                        property string label
                        property bool able: true
                        signal pressed()
                        width: sheet.px(18); height: sheet.px(16); implicitWidth: width; implicitHeight: height; opacity: able ? 1 : .35
                        activeFocusOnTab: able; Keys.onSpacePressed: pressed(); Accessible.role: Accessible.Button; Accessible.name: label
                        Connections { target: root; function onInkChanged() { mark.requestPaint(); } }
                        Connections { target: sheet; function onClearChanged() { mark.requestPaint(); } }
                        onPathsChanged: requestPaint(); onActiveFocusChanged: requestPaint()
                        onPaint: { const c = getContext("2d"); c.reset(); c.scale(width / 18, height / 16); if (sheet.clear) { c.strokeStyle = sheet.glow; c.lineWidth = 2; for (const p of paths) { c.beginPath(); p.forEach((q, i) => i ? c.lineTo(q[0], q[1]) : c.moveTo(q[0], q[1])); c.closePath(); c.stroke(); } } c.fillStyle = area.containsMouse || activeFocus ? root.rub : root.ink; for (const p of paths) { c.beginPath(); p.forEach((q, i) => i ? c.lineTo(q[0], q[1]) : c.moveTo(q[0], q[1])); c.closePath(); c.fill(); } }
                        MouseArea { id: area; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; enabled: mark.able; cursorShape: Qt.PointingHandCursor; onContainsMouseChanged: mark.requestPaint(); onClicked: mark.pressed() }
                    }
                    Mark { label: "Previous"; able: root.player?.canGoPrevious ?? false; paths: [[[1, 2], [3, 2], [3, 14], [1, 14]], [[4, 8], [15, 2], [15, 14]]]; onPressed: root.player.Previous() }
                    Mark { label: root.playing ? "Pause" : "Play"; able: !!root.player; paths: root.playing ? [[[4, 2], [7, 2], [7, 14], [4, 14]], [[11, 2], [14, 2], [14, 14], [11, 14]]] : [[[4, 1], [16, 8], [4, 15]]]; onPressed: root.player.PlayPause() }
                    Mark { label: "Next"; able: root.player?.canGoNext ?? false; paths: [[[14, 2], [16, 2], [16, 14], [14, 14]], [[13, 8], [2, 2], [2, 14]]]; onPressed: root.player.Next() }
                }
            }
        }
    }
}

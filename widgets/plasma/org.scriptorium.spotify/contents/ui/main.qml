import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: root
    readonly property var inks: Inks { mode: Plasmoid.configuration.theme }
    readonly property color ink: inks.ink
    readonly property color dim: inks.dim
    readonly property color rub: inks.rub
    // Spotify when it is open, otherwise whatever is playing
    property var spotify: null
    readonly property var player: spotify ?? mpris.currentPlayer
    readonly property bool playing: player?.playbackStatus === Mpris.PlaybackStatus.Playing
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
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
    fullRepresentation: Leaf {
        inks: root.inks
        id: sheet
        implicitWidth: 400; implicitHeight: 142
        Layout.minimumWidth: 300; Layout.minimumHeight: 124; Layout.preferredWidth: 400; Layout.preferredHeight: 142
        // the position is asked for only while music plays and the widget can be seen
        Timer { interval: 1000; repeat: true; running: root.playing && sheet.visible; triggeredOnStart: true; onTriggered: root.player.updatePosition() }
        RowLayout {
            anchors { fill: parent; margins: 9 }
            spacing: 14
            Rectangle {
                Layout.fillHeight: true; Layout.preferredWidth: height; color: root.inks.tint; border { width: 1; color: root.inks.rule }
                Text { anchors.centerIn: parent; visible: art.status !== Image.Ready; text: "♪"; color: root.dim; font { family: "Scriptorium Garamond"; pixelSize: 44 } }
                Image { id: art; anchors { fill: parent; margins: 4 } source: root.player?.artUrl ?? ""; sourceSize { width: 256; height: 256 } fillMode: Image.PreserveAspectCrop; asynchronous: true }
            }
            ColumnLayout {
                Layout.fillWidth: true; Layout.fillHeight: true; spacing: 0
                Text { Layout.fillWidth: true; text: root.player?.track || (root.player ? root.player.identity : "Silentium"); color: root.ink; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: "Scriptorium Textura"; pixelSize: 21 } }
                Text { Layout.fillWidth: true; text: root.player?.artist ?? ""; color: root.ink; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: "Scriptorium Garamond"; pixelSize: 16 } }
                Text { Layout.fillWidth: true; text: root.player?.album ?? ""; color: root.dim; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: "Scriptorium Garamond"; pixelSize: 14; italic: true } }
                Item { Layout.fillHeight: true }
                RowLayout {
                    spacing: 16
                    component Mark: Canvas {
                        id: mark
                        property var paths: []
                        property string label
                        property bool able: true
                        signal pressed()
                        width: 18; height: 16; implicitWidth: 18; implicitHeight: 16; opacity: able ? 1 : .35
                        activeFocusOnTab: able; Keys.onSpacePressed: pressed(); Accessible.role: Accessible.Button; Accessible.name: label
                        Connections { target: root; function onInkChanged() { mark.requestPaint(); } }
                        onPathsChanged: requestPaint(); onActiveFocusChanged: requestPaint()
                        onPaint: { const c = getContext("2d"); c.reset(); c.fillStyle = area.containsMouse || activeFocus ? root.rub : root.ink; for (const p of paths) { c.beginPath(); p.forEach((q, i) => i ? c.lineTo(q[0], q[1]) : c.moveTo(q[0], q[1])); c.closePath(); c.fill(); } }
                        MouseArea { id: area; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; enabled: mark.able; cursorShape: Qt.PointingHandCursor; onContainsMouseChanged: mark.requestPaint(); onClicked: mark.pressed() }
                    }
                    Mark { label: "Previous"; able: root.player?.canGoPrevious ?? false; paths: [[[1, 2], [3, 2], [3, 14], [1, 14]], [[4, 8], [15, 2], [15, 14]]]; onPressed: root.player.Previous() }
                    Mark { label: root.playing ? "Pause" : "Play"; able: !!root.player; paths: root.playing ? [[[4, 2], [7, 2], [7, 14], [4, 14]], [[11, 2], [14, 2], [14, 14], [11, 14]]] : [[[4, 1], [16, 8], [4, 15]]]; onPressed: root.player.PlayPause() }
                    Mark { label: "Next"; able: root.player?.canGoNext ?? false; paths: [[[14, 2], [16, 2], [16, 14], [14, 14]], [[13, 8], [2, 2], [2, 14]]]; onPressed: root.player.Next() }
                    Item {
                        Layout.fillWidth: true; implicitHeight: 16
                        readonly property real done: root.player?.length > 0 ? Math.min(1, root.player.position / root.player.length) : 0
                        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 1; color: root.dim }
                        Rectangle { visible: root.player?.length > 0; width: 7; height: 7; rotation: 45; anchors.verticalCenter: parent.verticalCenter; x: parent.done * (parent.width - width); color: root.rub }
                    }
                }
            }
        }
    }
}

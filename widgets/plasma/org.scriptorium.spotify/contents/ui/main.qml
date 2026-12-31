import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: root
    readonly property var inks: Inks { mode: Plasmoid.configuration.theme; clear: Plasmoid.configuration.clear }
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
    fullRepresentation: Leaf {
        inks: root.inks
        id: sheet
        clear: Plasmoid.configuration.clear; paper: Plasmoid.configuration.paper
        ways: [[400, 142], [200, 316]]           // the cover beside the title, or above it
        readonly property bool tall: way === 1
        implicitWidth: 400; implicitHeight: 142
        Layout.minimumWidth: 110; Layout.minimumHeight: 60; Layout.preferredWidth: 400; Layout.preferredHeight: 142
        // the position is asked for only while music plays and the widget can be seen
        Timer { interval: 1000; repeat: true; running: root.playing && sheet.visible; triggeredOnStart: true; onTriggered: root.player.updatePosition() }
        GridLayout {
            anchors { fill: parent; margins: sheet.px(9) }
            columns: sheet.tall ? 1 : 2; columnSpacing: sheet.px(14); rowSpacing: sheet.px(8)
            Rectangle {
                readonly property real side: sheet.tall ? Math.min(sheet.width - sheet.px(26), sheet.height - sheet.px(134)) : Math.min(sheet.height - sheet.px(18) - 8, sheet.width - sheet.px(240))
                Layout.preferredWidth: side; Layout.preferredHeight: side; Layout.alignment: Qt.AlignCenter
                color: sheet.clear ? "transparent" : root.inks.tint; border { width: 1; color: root.inks.rule }
                Text { style: sheet.halo; styleColor: sheet.glow; anchors.centerIn: parent; visible: art.status !== Image.Ready; text: "♪"; color: root.dim; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(44) } }
                Image { id: art; anchors { fill: parent; margins: 4 } source: root.player?.artUrl ?? ""; sourceSize { width: 512; height: 512 } fillMode: Image.PreserveAspectCrop; asynchronous: true }
            }
            ColumnLayout {
                Layout.fillWidth: true; Layout.fillHeight: !sheet.tall; Layout.preferredHeight: sheet.tall ? sheet.px(100) : -1; spacing: 0
                Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; horizontalAlignment: sheet.tall ? Text.AlignHCenter : Text.AlignLeft; text: root.player?.track || (root.player ? root.player.identity : "Silentium"); color: root.ink; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: "Scriptorium Textura"; pixelSize: sheet.px(21) } }
                Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; horizontalAlignment: sheet.tall ? Text.AlignHCenter : Text.AlignLeft; text: root.player?.artist ?? ""; color: root.ink; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(16) } }
                Text { style: sheet.halo; styleColor: sheet.glow; Layout.fillWidth: true; horizontalAlignment: sheet.tall ? Text.AlignHCenter : Text.AlignLeft; text: root.player?.album ?? ""; color: root.dim; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: "Scriptorium Garamond"; pixelSize: sheet.px(14); italic: true } }
                Item { Layout.fillHeight: true }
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
                    Item {
                        Layout.fillWidth: true; implicitHeight: sheet.px(16)
                        readonly property real done: root.player?.length > 0 ? Math.min(1, root.player.position / root.player.length) : 0
                        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 1; color: root.dim }
                        Rectangle { visible: root.player?.length > 0; width: sheet.px(7); height: width; rotation: 45; anchors.verticalCenter: parent.verticalCenter; x: parent.done * (parent.width - width); color: root.rub }
                    }
                }
            }
        }
    }
}

// A verse that passes over the desktop: written word by word, left to dry for a while, and gone again word by word. No paper under it, only the letters.
import QtQuick
import QtQuick.Effects
import org.kde.plasma.core as PlasmaCore
PlasmaCore.Dialog {
    id: win
    required property var said
    required property var inks
    property Item home
    property int stay: 16
    signal gone()
    readonly property rect area: home && home.Screen ? Qt.rect(home.Screen.virtualX, home.Screen.virtualY, home.Screen.width, home.Screen.height) : Qt.rect(0, 0, 1280, 720)
    readonly property var chance: [Math.random(), Math.random()]
    type: PlasmaCore.Dialog.OnScreenDisplay; location: PlasmaCore.Types.Floating; backgroundHints: PlasmaCore.Dialog.NoBackground; outputOnly: true
    flags: Qt.WindowDoesNotAcceptFocus | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    x: area.x + Math.round(area.width * .06 + chance[0] * Math.max(0, area.width * .88 - leaf.width)); y: area.y + Math.round(area.height * .1 + chance[1] * Math.max(0, area.height * .72 - leaf.height))
    visible: true
    mainItem: Item {
        id: leaf
        readonly property int wide: Math.min(620, win.area.width * .5)
        width: wide; height: col.height + 16
        property real pen: 0        // how far the scribe has come, 0 to 1
        property real wash: 0       // how far the ink has gone again
        SequentialAnimation {
            running: true
            PauseAnimation { duration: 150 }
            NumberAnimation { target: leaf; property: "pen"; to: 1; duration: Math.max(1500, win.said.la.length * 26) }
            PauseAnimation { duration: win.stay * 1000 }
            NumberAnimation { target: leaf; property: "wash"; to: 1; duration: 1800; easing.type: Easing.InQuad }
            ScriptAction { script: win.gone() }
        }
        component Words: Flow {
            id: flow
            property string text
            property real from: 0       // which part of the writing time is this text's
            property real to: 1
            property color tone
            property font face
            width: parent.width; spacing: Math.round(face.pixelSize * .24)
            readonly property var words: text.split(" ")
            Repeater {
                model: flow.words
                Item {
                    id: w
                    required property string modelData
                    required property int index
                    readonly property real start: flow.from + (flow.to - flow.from) * index / flow.words.length
                    readonly property real step: (flow.to - flow.from) / flow.words.length
                    width: t.width; height: t.height
                    Item {      // uncovered from left to right, as the pen goes
                        height: t.height; clip: true; width: t.width * Math.max(0, Math.min(1, (leaf.pen - w.start) / w.step))
                        opacity: 1 - Math.max(0, Math.min(1, leaf.wash * 2.2 - 1.2 * w.start))
                        Text { id: t; text: w.modelData; color: flow.tone; font: flow.face; style: Text.Outline; styleColor: "#d8100c08" }
                    }
                }
            }
        }
        Column {
            id: col
            width: parent.width - 16; x: 8; y: 8; spacing: 6
            // bone-coloured letters with a deep shadow round them, so they can be read over any picture
            layer.enabled: true; layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "#120c08"; shadowBlur: .7; shadowOpacity: 1; shadowScale: 1.01; blurMax: 26; autoPaddingEnabled: true }
            Row {
                spacing: 12
                Initial { id: great; inks: win.inks; word: win.said.la; width: 62; height: width; opacity: Math.min(1, leaf.pen * 12) * (1 - leaf.wash) }
                Words { width: col.width - great.width - 12; text: win.said.la.replace(/^[^A-Za-zÀ-žǼ-ǿ]*[A-Za-zÀ-žǼ-ǿ]/u, ""); to: .62; tone: "#fbf5e6"; face: Qt.font({ family: "Scriptorium Textura", pixelSize: 29 }) }
            }
            Words { visible: !!win.said.text; text: win.said.text; from: .62; to: .95; tone: "#f1e6cc"; face: Qt.font({ family: "Scriptorium Garamond", pixelSize: 23, italic: true }) }
            Words { text: "✠ " + win.said.ref; from: .95; to: 1; tone: win.inks.blue ? "#a9c6ff" : "#ff9a80"; face: Qt.font({ family: "Scriptorium Garamond", pixelSize: 21 }) }
        }
    }
}

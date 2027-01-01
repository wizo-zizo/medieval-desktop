// A verse that passes over the desktop: written word by word, left to dry for a while, and gone again word by word. No paper under it, only the letters.
import QtQuick
import QtQuick.Effects
Item {
    id: win
    required property var said
    required property var inks
    property Item home
    property bool sure: false
    readonly property color glow: inks.dark ? "#120c08" : "#fbf6e8"      // by day dark ink with a light edge, by night the other way round
    property int stay: 12
    signal gone()
    signal crowded()        // no room now
    readonly property Item desktop: home?.Window.window?.contentItem ?? null
    readonly property rect area: Qt.rect(home?.Screen.virtualX ?? 0, home?.Screen.virtualY ?? 0, desktop?.width ?? 1280, desktop?.height ?? 720)      // the desktop fills its screen
    property var taken: []
    readonly property var chance: Array.from({ length: 120 }, () => [Math.random(), Math.random()])
    readonly property var spot: {      // clear of the widgets and the windows, if there is such a place
        const w = leaf.width, h = leaf.height, pad = 40; let best = [pad, pad], least = Infinity;
        for (const [a, b] of chance) {
            const x = area.x + pad + a * Math.max(0, area.width - w - 2 * pad), y = area.y + pad + b * Math.max(0, area.height - h - 3 * pad); let cost = Math.min(x - area.x, area.x + area.width - x - w) / area.width * .2;
            for (const [X, Y, W, H, k] of taken) cost += k * Math.max(0, Math.min(x + w + 12, X + W) - Math.max(x - 12, X)) * Math.max(0, Math.min(y + h + 12, Y + H) - Math.max(y - 12, Y)) / (w * h);
            if (cost < least) { least = cost; best = [Math.round(x - area.x), Math.round(y - area.y)]; }
        }
        return best.concat(least < .11);
    }
    Item {
        id: leaf
        parent: win.desktop; z: 900; enabled: false; visible: !!win.desktop; x: win.spot[0]; y: win.spot[1]
        readonly property int wide: Math.min(390, win.area.width / 3)
        width: wide; height: col.height + 16
        property real pen: 0        // how far the scribe has come, 0 to 1
        property real wash: 0       // how far the ink has gone again
        SequentialAnimation {
            running: true
            PauseAnimation { duration: 150 }
            ScriptAction { script: if (!win.spot[2] && !win.sure) { win.crowded(); win.gone(); } }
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
                        Text { id: t; text: w.modelData; color: flow.tone; font: flow.face; style: Text.Outline; styleColor: Qt.alpha(win.glow, .85) }
                    }
                }
            }
        }
        Column {
            id: col
            width: parent.width - 16; x: 8; y: 8; spacing: 3
            // the letters keep a soft edge, so they can be read over any picture
            layer.enabled: true; layer.effect: MultiEffect { shadowEnabled: true; shadowColor: win.glow; shadowBlur: .5; shadowOpacity: 1; shadowScale: 1.01; blurMax: 16; autoPaddingEnabled: true }
            Row {
                spacing: 8
                Initial { id: great; inks: win.inks; word: win.said.la; width: 40; height: width; opacity: Math.min(1, leaf.pen * 12) * (1 - leaf.wash) }
                Words { width: col.width - great.width - 8; text: win.said.la.replace(/^[^A-Za-zÀ-žǼ-ǿ]*[A-Za-zÀ-žǼ-ǿ]/u, ""); to: win.said.quip ? .95 : .62; tone: win.inks.dark ? "#fbf5e6" : win.inks.ink; face: Qt.font({ family: win.said.quip ? "Scriptorium Garamond" : "Scriptorium Textura", pixelSize: 19, italic: !!win.said.quip }) }
            }
            Words { visible: !!win.said.text; text: win.said.text; from: .62; to: .95; tone: win.inks.dark ? "#f4ead2" : win.inks.ink; face: Qt.font({ family: "Scriptorium Garamond", pixelSize: 16, italic: true }) }
            Words { visible: !!win.said.ref; text: "✠ " + win.said.ref; from: .95; to: 1; tone: win.inks.dark ? ({ vellum: "#ffa68f", marian: "#e8cf86", lent: "#dcb6ea", requiem: "#d5dce5" })[win.inks.hue] : win.inks.rub; face: Qt.font({ family: "Scriptorium Garamond", pixelSize: 15 }) }
        }
    }
}

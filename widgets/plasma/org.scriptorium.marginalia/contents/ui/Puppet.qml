// A figure cut from the margin of a book, its parts turning on their pins ten times a second, as a paper puppet is moved by hand. Or a picture of your own.
import QtQuick
import "drolls/marginalia.js" as M
Item {
    id: puppet
    property string name                    // one from marginalia.js, or the address of a file
    readonly property var what: M.book[name] ?? null
    readonly property bool own: !!name && !what
    property bool live: true
    property bool hop: false                // it walks
    property real t: 0
    readonly property real fit: what ? Math.min(width / what.w, height / what.h) : 1
    Timer { interval: 100; repeat: true; running: puppet.live && puppet.visible && !!puppet.what; onTriggered: puppet.t += .1 }
    function turn(p) { return p.turn * Math.sin(2 * Math.PI * (t / p.time + p.begin)); }
    Item {
        visible: !!puppet.what; width: puppet.what?.w ?? 0; height: puppet.what?.h ?? 0; scale: puppet.fit; transformOrigin: Item.TopLeft
        x: (puppet.width - width * scale) / 2; y: puppet.height - height * scale - (puppet.hop ? Math.abs(Math.sin(puppet.t * 3.5)) * 9 : 0)
        rotation: puppet.hop ? Math.sin(puppet.t * 3.5) * 1.6 : 0
        Image { source: puppet.what ? "drolls/" + puppet.name + "/0.png" : ""; smooth: true; mipmap: true }
        Repeater {
            model: puppet.what?.parts ?? []
            Image {
                required property var modelData
                readonly property var on: modelData.on !== undefined ? puppet.what.parts[modelData.on] : null
                source: "drolls/" + puppet.name + "/" + modelData.f; x: modelData.x; y: modelData.y; smooth: true; mipmap: true
                transform: [
                    Rotation { origin { x: modelData.px - modelData.x; y: modelData.py - modelData.y } angle: puppet.turn(modelData) },
                    Translate { x: modelData.along * (Math.sin(2 * Math.PI * (puppet.t / modelData.time + modelData.begin)) + 1) / 2 },
                    Rotation { origin { x: on ? on.px - modelData.x : 0; y: on ? on.py - modelData.y : 0 } angle: on ? puppet.turn(on) : 0 }      // hung on another part, it goes along with it
                ]
            }
        }
    }
    AnimatedImage { visible: puppet.own; anchors.fill: parent; source: puppet.own ? puppet.name : ""; fillMode: Image.PreserveAspectFit; verticalAlignment: Image.AlignBottom; playing: puppet.live && puppet.visible; cache: false; smooth: true }
}

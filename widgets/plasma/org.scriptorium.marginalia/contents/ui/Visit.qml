// A visit: the figure stands up from the foot of the screen like a leaf of a pop-up book, or walks across it, says its piece on a scroll and goes. Clicks go through it.
import QtQuick
import org.kde.plasma.core as PlasmaCore
PlasmaCore.Dialog {
    id: win
    required property string name
    required property var inks
    required property rect area             // the free part of the screen
    property string says
    signal gone()
    type: PlasmaCore.Dialog.OnScreenDisplay; location: PlasmaCore.Types.Floating; backgroundHints: PlasmaCore.Dialog.NoBackground; outputOnly: true
    flags: Qt.WindowDoesNotAcceptFocus | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    x: area.x; y: area.y + area.height - stage.height; visible: true
    mainItem: Item {
        id: stage
        width: win.area.width; height: Math.min(420, win.area.height)
        readonly property string way: figure.what?.way ?? "rise"
        readonly property bool walks: way !== "rise"
        Puppet {
            id: figure
            name: win.name; hop: stage.walks && going.running
            width: what ? what.w * what.scale : 300; height: what ? what.h * what.scale : 300; y: stage.height - height
            x: stage.walks ? 0 : Math.round(60 + Math.random() * Math.max(0, stage.width - width - 380))
            property real up: stage.walks ? 0 : 90          // degrees from upright
            transform: Rotation { origin { x: figure.width / 2; y: figure.height } axis { x: 1; y: 0; z: 0 } angle: -figure.up }
        }
        Item {      // the scroll it speaks from: it unrolls from the side of the mouth
            id: scroll
            property real open: 0
            readonly property var mouth: figure.what ? [figure.what.mouth[0] * figure.what.scale, figure.what.mouth[1] * figure.what.scale] : [figure.width, 30]
            readonly property bool sinister: stage.way === "left"
            visible: open > 0 && !!win.says; width: words.width + 44; height: words.height + 20
            x: sinister ? figure.x + mouth[0] - width * open - 8 : figure.x + mouth[0] + 26; y: Math.max(2, figure.y + mouth[1] - height - 12)
            Item {
                clip: true; height: parent.height; width: parent.width * scroll.open; x: 0
                Canvas {
                    width: scroll.width; height: scroll.height; x: scroll.sinister ? parent.width - width : 0
                    onPaint: {
                        const c = getContext("2d"), w = width, h = height, i = win.inks; c.reset(); c.fillStyle = i.p.page; c.strokeStyle = i.p.rule; c.lineWidth = 1.4;
                        c.beginPath(); c.moveTo(3, 5); c.bezierCurveTo(w * .3, -1, w * .66, 10, w - 14, 3); c.lineTo(w - 5, h * .3); c.lineTo(w - 13, h * .5); c.lineTo(w - 3, h - 6); c.bezierCurveTo(w * .66, h - 11, w * .3, h + 3, 9, h - 5); c.lineTo(12, h * .5); c.closePath(); c.fill(); c.stroke();
                    }
                }
                Text { id: words; x: (scroll.sinister ? parent.width - scroll.width : 0) + 22; y: 10; width: Math.min(implicitWidth, 300); text: win.says; wrapMode: Text.WordWrap; color: win.inks.ink; font { family: "Scriptorium Garamond"; pixelSize: 19 } }
            }
        }
        SequentialAnimation {      // stands up, speaks, lies down
            running: !stage.walks
            NumberAnimation { target: figure; property: "up"; to: 0; duration: 700; easing.type: Easing.OutBack }
            PauseAnimation { duration: 900 }
            NumberAnimation { target: scroll; property: "open"; to: 1; duration: 700; easing.type: Easing.OutCubic }
            PauseAnimation { duration: 9000 + win.says.length * 30 }
            NumberAnimation { target: scroll; property: "open"; to: 0; duration: 450; easing.type: Easing.InCubic }
            PauseAnimation { duration: 500 }
            NumberAnimation { target: figure; property: "up"; to: 90; duration: 480; easing.type: Easing.InCubic }
            ScriptAction { script: win.gone() }
        }
        SequentialAnimation {      // comes in at one side, stops to speak, leaves at the other
            id: walk
            readonly property bool sinister: stage.way === "left"
            readonly property real stop: stage.width * (sinister ? .55 : .38)
            running: stage.walks
            ParallelAnimation { id: going; NumberAnimation { target: figure; property: "x"; from: walk.sinister ? stage.width + 10 : -figure.width - 10; to: walk.stop; duration: 7000 } }
            NumberAnimation { target: scroll; property: "open"; to: 1; duration: 700; easing.type: Easing.OutCubic }
            PauseAnimation { duration: 7000 + win.says.length * 30 }
            NumberAnimation { target: scroll; property: "open"; to: 0; duration: 450 }
            ScriptAction { script: figure.hop = true }
            NumberAnimation { target: figure; property: "x"; to: walk.sinister ? -figure.width - 10 : stage.width + 10; duration: 7500 }
            ScriptAction { script: win.gone() }
        }
    }
}

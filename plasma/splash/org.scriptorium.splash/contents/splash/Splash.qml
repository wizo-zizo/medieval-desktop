// Login: a closed book lies on the desk and opens at the Creation, the same spread as the boot menu.
import QtQuick
import QtQuick.Window
Rectangle {
    id: root
    property int stage
    property real turn: 0           // 0 shut, 1 open
    color: inks.dark ? Qt.darker(inks.page, 1.7) : inks.p.strong
    property alias tones: inks
    Inks { id: inks }
    onStageChanged: if (stage >= 1 && turn === 0) opening.start()
    NumberAnimation { id: opening; target: root; property: "turn"; from: 0; to: 1; duration: 1500; easing.type: Easing.InOutCubic }
    Item {      // the desk: a border of foliage all round, so no part of the screen is bare
        anchors.fill: parent
        Repeater { model: Math.ceil(root.height / (46 * book.u)); Plate { required property int index; inks: root.tones; rows: false; w: 46 * book.u; height: w; width: root.width; y: index * w } }
        Rectangle { anchors.fill: parent; color: root.color; opacity: .62 }
    }
    Puppet {      // while the book opens, the goose piper crosses the desk
        name: "piper"; hop: true; height: 150 * book.u; width: what ? height * what.w / what.h : height; y: root.height - height - 6 * book.u
        NumberAnimation on x { from: root.width; to: -200 * book.u; duration: 11000 }
    }
    Item {
        id: book
        readonly property real u: Math.min(root.width / 1600, root.height / 900)
        readonly property real cut: .552           // where the gutter of the spread is
        width: 1360 * u; height: width * 9 / 16; anchors.verticalCenter: parent.verticalCenter
        readonly property real spine: width * cut
        readonly property real shut: (root.width - (width - spine)) / 2 - spine       // shut, only the right half lies there, in the middle
        x: shut + (((root.width - width) / 2) - shut) * root.turn
        component Half: Item {
            property bool verso: false
            clip: true; x: verso ? 0 : book.spine; width: verso ? book.spine : book.width - book.spine; height: book.height
            Image { x: -parent.x; width: book.width; height: book.height; source: "pages/" + inks.look + "-16x9.jpg"; sourceSize.width: book.width * Screen.devicePixelRatio; smooth: true }
        }
        Rectangle { x: book.spine; y: -10 * book.u; width: book.width - book.spine + 12 * book.u; height: book.height + 20 * book.u; color: inks.p.rule }      // the back board
        Half { }
        Item {      // the inside: the page on the left, once the cover has passed the upright
            anchors.fill: parent; visible: root.turn > .5
            transform: Rotation { origin { x: book.spine; y: book.height / 2 } axis { x: 0; y: 1; z: 0 } angle: (1 - root.turn) * 180 }
            Rectangle { x: -12 * book.u; y: -10 * book.u; width: book.spine + 12 * book.u; height: book.height + 20 * book.u; color: inks.p.rule }
            Half { verso: true }
            Column {      // in the box where the boot menu has its entries
                x: book.spine * .085; width: book.spine * .83; y: book.height * .52; spacing: 14 * book.u
                component Say: Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: inks.ink; font { family: "Scriptorium Textura"; pixelSize: 37 * book.u } }
                Say { text: "℣. Deus, in adjutorium meum intende." ; color: inks.rub }
                Say { text: "℟. Domine, ad adjuvandum me festina." }
                Item { width: 1; height: 6 * book.u }
                Row {      // a flower for every step of the login
                    anchors.horizontalCenter: parent.horizontalCenter; spacing: 12 * book.u
                    Repeater { model: 6; Image { required property int index; source: "plates/" + inks.look + "-rosette.png"; width: 52 * book.u; height: width; mipmap: true; opacity: index < root.stage ? 1 : .22; Behavior on opacity { NumberAnimation { duration: 260 } } } }
                }
                Say { text: "Incipit"; font { family: "Scriptorium Garamond"; pixelSize: 24 * book.u; italic: true } color: inks.dim }
            }
        }
        Item {      // the cover
            x: book.spine; y: -10 * book.u; width: book.width - book.spine + 12 * book.u; height: book.height + 20 * book.u; visible: root.turn <= .5
            transform: Rotation { origin { x: 0; y: book.height / 2 } axis { x: 0; y: 1; z: 0 } angle: -root.turn * 180 }
            Rectangle { anchors.fill: parent; color: inks.page; border { width: 2; color: inks.rule } }
            Plate { id: outer; anchors { fill: parent; margins: 6 * book.u } inks: root.tones; w: 44 * book.u }
            Plate { id: middle; anchors { fill: parent; margins: 62 * book.u } inks: root.tones; w: 26 * book.u }
            Plate { anchors { fill: parent; margins: 100 * book.u } inks: root.tones; w: 44 * book.u }
            Rectangle { anchors { fill: parent; margins: 150 * book.u } color: inks.rub; border { width: 2; color: inks.rule }
                Rectangle { anchors { fill: parent; margins: 6 * book.u } color: "transparent"; border { width: 1; color: inks.on } }
                Column {
                    anchors.centerIn: parent; spacing: 6 * book.u
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Biblia"; color: inks.on; font { family: "Scriptorium Textura"; pixelSize: 74 * book.u } }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Sacra"; color: inks.on; font { family: "Scriptorium Textura"; pixelSize: 74 * book.u } }
                }
            }
        }
    }
}

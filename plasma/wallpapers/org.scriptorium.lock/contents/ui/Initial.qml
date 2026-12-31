// One of Goudy's engraved capitals. The font holds the dark ground; the letter and its leaves are the paper.
import QtQuick
Rectangle {
    id: box
    property var inks
    property string word
    readonly property string letter: { const c = word.normalize("NFD").replace(/[^A-Za-z]/g, "").charAt(0).toUpperCase(); return /^[A-Za-z\u00c0-\u017f]/.test(word.replace(/^[^A-Za-zÀ-žǼ-ǿ]+/u, "")) ? c : ""; }
    color: letter && inks.dark ? inks.rule : inks.page      // on the dark side the leaves are printed, not the ground
    Text { visible: !!box.letter; anchors.centerIn: parent; text: box.letter; color: box.inks.dark ? box.inks.page : box.inks.hue === "vellum" ? box.inks.ink : box.inks.rule; font { family: "Scriptorium Initials"; pixelSize: box.width } }
    Text { visible: !box.letter; anchors.centerIn: parent; text: "❧"; color: box.inks.rub; font { family: "Scriptorium Garamond"; pixelSize: box.width * .6 } }
    Rectangle { anchors.fill: parent; color: "transparent"; border { width: 1; color: box.inks.rule } }
}

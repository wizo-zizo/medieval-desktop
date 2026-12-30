// A sheet of paper with a printer's double rule.
import QtQuick
Rectangle {
    required property var inks
    default property alias content: inner.data
    color: inks.page
    border { width: 1; color: inks.rule }
    Rectangle { anchors.fill: parent; anchors.margins: 3; color: "transparent"; border { width: 1; color: inks.dark ? "#51483b" : inks.dim } }
    Item { id: inner; anchors.fill: parent; anchors.margins: 4 }
}

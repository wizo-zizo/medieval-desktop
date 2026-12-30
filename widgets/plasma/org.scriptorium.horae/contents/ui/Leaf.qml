// A sheet of paper with a printer's double rule.
import QtQuick
Rectangle {
    default property alias content: inner.data
    color: "#efe7d4"
    border { width: 1; color: "#1d1714" }
    Rectangle { anchors.fill: parent; anchors.margins: 3; color: "transparent"; border { width: 1; color: "#6d6152" } }
    Item { id: inner; anchors.fill: parent; anchors.margins: 4 }
}

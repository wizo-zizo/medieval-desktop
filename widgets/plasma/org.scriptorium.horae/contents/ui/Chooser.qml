// The hours above every window, opened by the widget's shortcut. Escape or a click elsewhere closes it.
import QtQuick
Window {
    id: win
    required property var host
    property bool seen: false
    width: 290; height: 400; x: Screen.virtualX + (Screen.width - width) / 2; y: Screen.virtualY + (Screen.height - height) / 2
    flags: Qt.Dialog | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    visible: true; color: host.inks.page; title: "Horae"
    Component.onCompleted: { requestActivate(); sheet.start(); }
    onActiveChanged: { if (active) { seen = true; sheet.start(); } else if (seen) close(); }
    Shortcut { sequences: [StandardKey.Cancel]; onActivated: win.close() }
    Hours { id: sheet; anchors.fill: parent; host: win.host; focus: true; onChosen: key => { win.host.read(key); win.close(); } }
}

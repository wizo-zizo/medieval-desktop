import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
Kirigami.FormLayout {
    property alias cfg_Image: path.text
    property string cfg_ImageDefault
    property alias cfg_ShowFeast: feast.checked
    property bool cfg_ShowFeastDefault
    Row { Kirigami.FormData.label: "Picture:"; spacing: 6; TextField { id: path; width: 320 } Button { text: "Choose…"; onClicked: dialog.open() } }
    CheckBox { id: feast; text: "Show the hour and the feast" }
    FileDialog { id: dialog; onAccepted: path.text = selectedFile }
}

import QtQuick
import QtQuick.Controls
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
KCM.SimpleKCM {
    property string cfg_theme
    property string cfg_themeDefault
    property alias cfg_clear: clear.checked
    property bool cfg_clearDefault
    property alias cfg_paper: paper.value
    property int cfg_paperDefault
    Kirigami.FormLayout {
        ComboBox {
            Kirigami.FormData.label: "Colours:"
            textRole: "text"; valueRole: "value"
            model: [{ text: "Follow the desktop", value: "auto" }, { text: "Light", value: "light" }, { text: "Dark", value: "dark" }]
            Component.onCompleted: currentIndex = Math.max(0, indexOfValue(cfg_theme))
            onActivated: cfg_theme = currentValue
        }
        CheckBox { id: clear; Kirigami.FormData.label: "Paper:"; text: "Transparent" }
        Slider { id: paper; enabled: clear.checked; from: 0; to: 95; stepSize: 5; Kirigami.FormData.label: "Paper left: " + value + "%" }
    }
}

import QtQuick
import QtQuick.Controls
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
KCM.SimpleKCM {
    property string cfg_theme
    property string cfg_themeDefault
    property string cfg_palette
    property string cfg_paletteDefault
    property alias cfg_clear: clear.checked
    property bool cfg_clearDefault
    property alias cfg_paper: paper.value
    property int cfg_paperDefault
    property alias cfg_clock: clock.checked
    property bool cfg_clockDefault
    Kirigami.FormLayout {
        ComboBox {
            Kirigami.FormData.label: "Colours:"
            textRole: "text"; valueRole: "value"
            model: [{ text: "Follow the desktop", value: "auto" }, { text: "Light", value: "light" }, { text: "Dark", value: "dark" }]
            Component.onCompleted: currentIndex = Math.max(0, indexOfValue(cfg_theme))
            onActivated: cfg_theme = currentValue
        }
        ComboBox {
            Kirigami.FormData.label: "Theme:"
            textRole: "text"; valueRole: "value"
            model: [{ text: "Follow the desktop", value: "auto" }, { text: "Vellum, black and red", value: "vellum" }, { text: "Marian, blue and gold", value: "marian" }, { text: "Lent, violet and ashes", value: "lent" }, { text: "Requiem, black and silver", value: "requiem" }]
            Component.onCompleted: currentIndex = Math.max(0, indexOfValue(cfg_palette))
            onActivated: cfg_palette = currentValue
        }
        CheckBox { id: clear; Kirigami.FormData.label: "Paper:"; text: "Transparent" }
        Slider { id: paper; enabled: clear.checked; from: 0; to: 95; stepSize: 5; Kirigami.FormData.label: "Paper left: " + value + "%" }
        CheckBox { id: clock; Kirigami.FormData.label: "Clock:"; text: "Show the clock above the calendar" }
    }
}

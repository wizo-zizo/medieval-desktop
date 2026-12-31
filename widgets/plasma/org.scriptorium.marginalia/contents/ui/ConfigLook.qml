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
    property alias cfg_visits: visits.checked
    property bool cfg_visitsDefault
    property alias cfg_every: every.value
    property int cfg_everyDefault
    property alias cfg_speak: speak.checked
    property bool cfg_speakDefault
    property string cfg_which
    property string cfg_whichDefault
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
            model: [{ text: "Follow the desktop", value: "auto" }, { text: "Vellum, black and red", value: "vellum" }, { text: "Marian, blue and gold", value: "marian" }]
            Component.onCompleted: currentIndex = Math.max(0, indexOfValue(cfg_palette))
            onActivated: cfg_palette = currentValue
        }
        CheckBox { id: clear; Kirigami.FormData.label: "Paper:"; text: "Transparent" }
        Slider { id: paper; enabled: clear.checked; from: 0; to: 95; stepSize: 5; Kirigami.FormData.label: "Paper left: " + value + "%" }
        ComboBox {
            Kirigami.FormData.label: "In the widget:"
            textRole: "text"; valueRole: "value"
            model: [{ text: "By turns", value: "" }, { text: "Reynard preaching to the geese", value: "sermon" }, { text: "The archer", value: "archer" }, { text: "The thresher", value: "thresher" }, { text: "The hare with a crossbow", value: "hare" }, { text: "The hare out hunting", value: "hunter" }, { text: "The hare with his catch", value: "revenge" }, { text: "The goose piper", value: "piper" }, { text: "The lion with a citole", value: "citole" }, { text: "My own, from ~/.config/scriptorium/marginalia", value: "own" }]
            Component.onCompleted: currentIndex = Math.max(0, indexOfValue(cfg_which))
            onActivated: cfg_which = currentValue
        }
        CheckBox { id: visits; Kirigami.FormData.label: "Visits:"; text: "Let them come out on the screen now and then" }
        SpinBox { id: every; enabled: visits.checked; from: 1; to: 600; Kirigami.FormData.label: "About every (minutes):" }
        CheckBox { id: speak; text: "Let them speak" }
    }
}

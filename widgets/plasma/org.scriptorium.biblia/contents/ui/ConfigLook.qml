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
    property string cfg_translation
    property string cfg_translationDefault
    property string cfg_book
    property string cfg_bookDefault
    property int cfg_chapter
    property int cfg_chapterDefault
    property alias cfg_size: size.value
    property int cfg_sizeDefault
    property alias cfg_passing: passing.checked
    property bool cfg_passingDefault
    property alias cfg_every: every.value
    property int cfg_everyDefault
    property alias cfg_stay: stay.value
    property int cfg_stayDefault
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
        ComboBox {
            Kirigami.FormData.label: "Beside the Latin:"
            textRole: "text"; valueRole: "value"
            model: [{ text: "As in the hours widget", value: "" }, { text: "English, Douay-Rheims", value: "en" }, { text: "Português, Figueiredo", value: "pt" }, { text: "Nothing, the Latin alone", value: "la" }]
            Component.onCompleted: currentIndex = Math.max(0, indexOfValue(cfg_translation))
            onActivated: cfg_translation = currentValue
        }
        SpinBox { id: size; from: 11; to: 30; Kirigami.FormData.label: "Letters:" }
        CheckBox { id: passing; Kirigami.FormData.label: "Passing verses:"; text: "Let a verse appear on the screen now and then" }
        SpinBox { id: every; enabled: passing.checked; from: 1; to: 600; Kirigami.FormData.label: "About every (minutes):" }
        SpinBox { id: stay; enabled: passing.checked; from: 5; to: 120; Kirigami.FormData.label: "Stays (seconds):" }
    }
}

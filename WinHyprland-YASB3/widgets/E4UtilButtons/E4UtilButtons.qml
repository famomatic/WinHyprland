// end4 UtilButtons: 화면 캡처(Windows 캡처 도구), 마이크 끄기, 다크 모드. GPL-3.0
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property string screenshotCommand: 'start "" ms-screenclip:'
        property bool showScreenshot: true
        property bool showMic: true
        property bool showDarkMode: true
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    AudioInput { id: mic }
    WindowsTheme { id: winTheme }
    Process { id: shot; shell: true; command: root.settings.screenshotCommand }

    implicitWidth: group.implicitWidth
    implicitHeight: group.implicitHeight

    component UtilButton: RippleButton {
        id: ub
        property string icon
        property bool active: false
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
        implicitWidth: 26
        implicitHeight: 26
        buttonRadius: Appearance.rounding.full
        colBackgroundHover: Appearance.colors.colLayer1Hover
        MaterialSymbol {
            anchors.centerIn: parent
            text: ub.icon
            fill: ub.active ? 1 : 0
            iconSize: Appearance.font.pixelSize.large
            color: Appearance.colors.colOnLayer1
        }
    }

    BarGroup {
        id: group
        padding: 5
        spacing: 2
        UtilButton {
            visible: root.settings.showScreenshot
            icon: "screenshot_region"
            tooltip: "화면 캡처"
            onClicked: shot.run()
        }
        UtilButton {
            visible: root.settings.showMic && mic.available
            icon: mic.muted ? "mic_off" : "mic"
            active: !mic.muted
            tooltip: mic.muted ? "마이크 켜기" : "마이크 끄기"
            onClicked: mic.toggleMute()
        }
        UtilButton {
            visible: root.settings.showDarkMode
            icon: Config.store.darkMode ? "light_mode" : "dark_mode"
            tooltip: Config.store.darkMode ? "밝은 모드" : "어두운 모드"
            onClicked: {
                Config.store.darkMode = !Config.store.darkMode
                winTheme.setDark(Config.store.darkMode)
            }
        }
    }
}

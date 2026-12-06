// %USERPROFILE%\.config\yasb\themes\end4.qml
// end4-pC (illogical-impulse) 색을 YASB 기본 위젯(트레이, 팝업, 메뉴)에도 입히는 테마. GPL-3.0
// 색은 end4\Config.qml 의 seedColor / darkMode 에서 자동으로 만들어진다. 직접 바꾸지 말고 설정을 바꾼다.

import QtQuick
import Yasb.Themes
import "../end4"

Theme {
    colors {
        text: Appearance.colors.colOnLayer1
        textSecondary: Appearance.colors.colSubtext
        textTertiary: Appearance.colors.colOutline
        textDisabled: Appearance.colors.colOutlineVariant
        textOnAccent: Appearance.colors.colOnPrimary

        background: Appearance.colors.colLayer0Base
        backgroundSecondary: Appearance.colors.colLayer1
        card: Appearance.colors.colLayer2
        cardBorder: Qt.alpha(Appearance.colors.colOutlineVariant, 0.5)
        border: Qt.alpha(Appearance.colors.colOutlineVariant, 0.6)
        divider: Qt.alpha(Appearance.colors.colOnLayer1, 0.08)

        hover: Appearance.colors.colLayer1Hover
        pressed: Appearance.colors.colLayer1Active
        selected: Appearance.colors.colSecondaryContainer

        control: Appearance.colors.colLayer2
        controlHover: Appearance.colors.colLayer2Hover
        controlPressed: Appearance.colors.colLayer2Active
        controlBorder: Qt.alpha(Appearance.colors.colOnLayer1, 0.06)

        smoke: Appearance.colors.colScrim

        accent: Appearance.colors.colPrimary
        success: "#a6e3a1"
        warning: "#f9e2af"
        critical: Appearance.colors.colError
    }

    bar {
        background: Appearance.colors.colLayer0
        border: "transparent"
        font.family: Appearance.font.family.main
        font.pixelSize: Appearance.font.pixelSize.small
        iconFont.pixelSize: 15
    }

    popup {
        background: Appearance.colors.colLayer0
        border: Qt.alpha(Appearance.colors.colOutlineVariant, 0.6)
        radius: Appearance.rounding.normal
        gap: 8
        openDuration: Appearance.animation.elementMoveEnter.duration
        closeDuration: Appearance.animation.elementMoveExit.duration
        font.family: Appearance.font.family.main
    }

    menu {
        background: Appearance.colors.colLayer1Base
        border: Qt.alpha(Appearance.colors.colOutlineVariant, 0.6)
        radius: Appearance.rounding.small
        font.family: Appearance.font.family.main
        font.pixelSize: 13
    }
}

// %USERPROFILE%\.config\yasb\themes\catppuccin-mocha.qml
// WinHyprland - Catppuccin Mocha, 반투명 + 블러용 테마 (YASB 3)
//
// 색상표
//   crust #11111b  mantle #181825  base #1e1e2e  surface0 #313244  surface1 #45475a
//   overlay0 #6c7086  subtext0 #a6adc8  text #cdd6f4
//   mauve #cba6f7  lavender #b4befe  blue #89b4fa  teal #94e2d5  green #a6e3a1
//   yellow #f9e2af  peach #fab387  red #f38ba8  pink #f5c2e7
//
// 투명도를 바꾸려면 Qt.alpha(색, 불투명도)의 두 번째 숫자를 바꾼다 (0 = 투명, 1 = 불투명).

import QtQuick
import Yasb.Themes

Theme {
    colors {
        text: "#cdd6f4"
        textSecondary: "#a6adc8"
        textTertiary: "#7f849c"
        textDisabled: "#585b70"
        textOnAccent: "#11111b"

        background: "#1e1e2e"
        backgroundSecondary: Qt.alpha("#11111b", 0.35)
        card: Qt.alpha("#45475a", 0.30)
        cardBorder: Qt.alpha("#6c7086", 0.20)
        border: Qt.alpha("#cba6f7", 0.35)
        divider: Qt.alpha("#cdd6f4", 0.08)

        hover: Qt.alpha("#cdd6f4", 0.08)
        pressed: Qt.alpha("#cdd6f4", 0.05)
        selected: Qt.alpha("#cba6f7", 0.22)

        control: Qt.alpha("#45475a", 0.45)
        controlHover: Qt.alpha("#585b70", 0.55)
        controlPressed: Qt.alpha("#45475a", 0.30)
        controlBorder: Qt.alpha("#cdd6f4", 0.06)

        smoke: Qt.alpha("#11111b", 0.45)

        accent: "#cba6f7"
        success: "#a6e3a1"
        warning: "#f9e2af"
        critical: "#f38ba8"
    }

    bar {
        // 바의 섬(island) 색. 블러(config.yaml의 backdrop: true)가 비쳐 보이도록 반투명
        background: Qt.alpha("#11111b", 0.55)
        border: Qt.alpha("#cba6f7", 0.35)
        // 바 글자: 공백과 숫자 폭이 같은 Nerd Font (한글은 Windows가 맑은 고딕으로 대신 그림)
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 13
        font.weight: Font.DemiBold
        // 위젯 아이콘은 YASB 기본(Segoe Fluent Icons)을 그대로 쓴다
        iconFont.pixelSize: 15
    }

    popup {
        // 팝업 배경. 낮출수록 더 투명한 유리 느낌
        background: Qt.alpha("#1e1e2e", 0.50)
        border: Qt.alpha("#cba6f7", 0.28)
        radius: 16
        gap: 8
        openDuration: 200
        closeDuration: 140
        font.family: "Segoe UI Variable Text"
    }

    menu {
        background: Qt.alpha("#1e1e2e", 0.92)
        border: Qt.alpha("#cba6f7", 0.28)
        radius: 10
        font.family: "Segoe UI Variable Text"
        font.pixelSize: 13
    }
}

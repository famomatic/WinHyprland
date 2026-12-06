// %USERPROFILE%\.config\yasb\widgets\MediaControls\MediaControls.qml
// WinHyprland - 바에 넣는 이전 / 재생·정지 / 다음 버튼 (YASB 3 위젯)
// 재생 중인 미디어가 없으면 숨는다.

import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes

Item {
    id: root

    component Settings: QtObject {
        required property Theme theme

        property int iconSize: 13
        property int buttonSize: 24
        property int spacing: 2
        property color iconColor: theme.colors.text
        property color accent: theme.colors.accent
        property color accentText: theme.colors.textOnAccent
        // Segoe Fluent Icons (YASB 기본 미디어 위젯과 같은 아이콘)
        property string previousIcon: "\uf8ac"
        property string playIcon: "\uf5b0"
        property string pauseIcon: "\uf8ae"
        property string nextIcon: "\uf8ad"
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }

    NowPlaying { id: player }

    readonly property bool shown: player.available && (player.title !== "" || player.playing)

    implicitWidth: shown ? row.implicitWidth : 0
    implicitHeight: row.implicitHeight
    visible: shown

    component Btn: Item {
        id: b
        property string glyph
        property bool primary: false
        property bool active: true
        signal clicked

        width: root.settings.buttonSize
        height: root.settings.buttonSize
        opacity: active ? 1 : 0.35

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: b.primary ? root.settings.accent
                : area.containsMouse ? Qt.alpha("#cdd6f4", 0.14) : "transparent"
            Behavior on color { ColorAnimation { duration: 120 } }
        }
        Text {
            anchors.centerIn: parent
            text: b.glyph
            color: b.primary ? root.settings.accentText : root.settings.iconColor
            font.family: root.theme.bar.iconFont.family
            font.pixelSize: root.settings.iconSize
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            enabled: b.active
            cursorShape: Qt.PointingHandCursor
            onClicked: b.clicked()
        }
    }

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.settings.spacing

        Btn {
            glyph: root.settings.previousIcon
            active: player.canPrevious
            onClicked: player.previous()
        }
        Btn {
            glyph: player.playing ? root.settings.pauseIcon : root.settings.playIcon
            primary: true
            active: player.canPlayPause
            onClicked: player.playPause()
        }
        Btn {
            glyph: root.settings.nextIcon
            active: player.canNext
            onClicked: player.next()
        }
    }
}

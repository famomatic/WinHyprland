// end4 OsdValueIndicator (E4Osd 전용, 같은 폴더에 둬서 end4 목록이 바뀌어도 바로 읽힌다): 둥근 알약 안에 아이콘 원 | 진행 막대 | 숫자. GPL-3.0
import QtQuick
import "../../end4"

Item {
    id: root
    property real value: 0      // 0 ~ 1
    property string icon: "volume_up"
    property string name: ""
    property bool muted: false

    implicitWidth: Appearance.sizes.osdWidth + 120
    implicitHeight: 52

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Appearance.colors.colUiBackground
        border.width: 1
        border.color: ColorUtils.transparentize(Appearance.colors.colLayer0Border, 0.4)

        Rectangle {
            id: iconBg
            x: 6; y: 6
            width: 40; height: parent.height - 12
            radius: height / 2
            color: Appearance.colors.colSecondaryContainer
            MaterialSymbol {
                anchors.centerIn: parent
                text: root.icon
                fill: 1
                iconSize: 24
                color: Appearance.colors.colOnSecondaryContainer
            }
        }
        StyledSlider {
            id: bar
            anchors.verticalCenter: parent.verticalCenter
            x: iconBg.x + iconBg.width + 10
            width: valueBg.x - x - 10
            trackHeight: 14
            showPercent: false
            value: root.muted ? 0 : root.value
            enabled: false
        }
        Rectangle {
            id: valueBg
            anchors.right: parent.right
            anchors.rightMargin: 6
            y: 6
            width: 46; height: parent.height - 12
            radius: height / 2
            color: Appearance.colors.colTertiaryContainer
            StyledText {
                anchors.centerIn: parent
                text: root.muted ? "-" : Math.round(root.value * 100)
                font.pixelSize: Appearance.font.pixelSize.normal
                font.features: { "tnum": 1 }
                color: Appearance.colors.colOnTertiaryContainer
            }
        }
    }
}

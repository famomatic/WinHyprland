// end4 StyledSlider: Material 3 Expressive 슬라이더. 채운 부분 | 세로 손잡이 | 남은 부분, 끝에 점. GPL-3.0
// value 는 0~1. 끌면 moved(v) 신호가 나온다 (value 는 바깥에서 다시 넣어 준다).
import QtQuick

Item {
    id: root
    property real value: 0
    property real trackHeight: 16
    property string icon: ""
    property real stepWheel: 0.05
    property bool showPercent: true
    property color highlightColor: Appearance.colors.colPrimary
    property color trackColor: Appearance.colors.colSecondaryContainer
    property color handleColor: Appearance.colors.colPrimary
    readonly property bool pressed: mouse.pressed
    signal moved(real v)

    property real dragValue: 0
    readonly property real target: Math.max(0, Math.min(1, pressed ? dragValue : value))
    property real pos: target
    Behavior on pos { enabled: !root.pressed; NumberAnimation { duration: 250; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animationCurves.expressiveEffects } }

    readonly property real trackRadius: Math.min(trackHeight / 2, trackHeight >= 36 ? 12 : trackHeight / 2)
    readonly property real handleW: pressed ? 2 : 4
    // 얇은 막대(재생 위치 등)는 손잡이도 낮게: 아래 버튼을 덮지 않도록
    readonly property real handleH: trackHeight < 10 ? trackHeight + 12 : Math.max(trackHeight + 14, 28)
    readonly property real gap: 4
    readonly property real px: pos * width

    implicitWidth: 200
    implicitHeight: handleH

    // 채운 부분
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: 0
        height: root.trackHeight
        width: Math.max(0, root.px - root.gap - root.handleW / 2)
        visible: width > 0.5
        color: root.highlightColor
        topLeftRadius: root.trackRadius; bottomLeftRadius: root.trackRadius
        topRightRadius: Appearance.rounding.unsharpen; bottomRightRadius: Appearance.rounding.unsharpen
    }
    // 남은 부분
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: root.px + root.handleW / 2 + root.gap
        height: root.trackHeight
        width: Math.max(0, root.width - x)
        visible: width > 0.5
        color: root.trackColor
        topLeftRadius: Appearance.rounding.unsharpen; bottomLeftRadius: Appearance.rounding.unsharpen
        topRightRadius: root.trackRadius; bottomRightRadius: root.trackRadius
        // 끝 점
        Rectangle {
            width: 4; height: 4; radius: 2
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: Math.max(4, root.trackHeight / 2 - 2)
            visible: parent.width > root.trackHeight
            color: Appearance.colors.colOnSecondaryContainer
        }
    }
    // 손잡이
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(root.width - width, root.px - width / 2))
        width: root.handleW
        height: root.handleH
        radius: width / 2
        color: root.handleColor
        Behavior on width { NumberAnimation { duration: 150 } }

        // 끄는 동안 위에 퍼센트
        Rectangle {
            visible: root.showPercent && root.pressed
            anchors.bottom: parent.top
            anchors.bottomMargin: 6
            anchors.horizontalCenter: parent.horizontalCenter
            width: pct.implicitWidth + 14
            height: pct.implicitHeight + 6
            radius: height / 2
            color: Appearance.colors.colTooltip
            StyledText {
                id: pct
                anchors.centerIn: parent
                text: Math.round(root.target * 100) + "%"
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colOnTooltip
            }
        }
    }
    // 트랙 안 아이콘
    MaterialSymbol {
        visible: root.icon !== ""
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(8, (root.trackHeight - iconSize) / 2 + 2)
        text: root.icon
        fill: 1
        iconSize: Math.min(20, root.trackHeight - 10)
        color: root.px > x + iconSize ? Appearance.colors.colOnPrimary : Appearance.colors.colOnSecondaryContainer
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        function apply(mx) {
            root.dragValue = Math.max(0, Math.min(1, mx / root.width))
            root.moved(root.dragValue)
        }
        onPressed: (e) => apply(e.x)
        onPositionChanged: (e) => { if (pressed) apply(e.x) }
        onWheel: (w) => {
            const v = Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? root.stepWheel : -root.stepWheel)))
            root.moved(v)
        }
    }
}

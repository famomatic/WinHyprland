// end4 RippleButton: 누른 자리에서 물결이 퍼지는 Material 버튼. GPL-3.0
// contentItem 대신 기본 자식으로 내용을 넣는다. onClicked / altAction(우클릭) / middleClickAction
import QtQuick

Item {
    id: root
    default property alias content: contentHolder.data
    property bool toggled: false
    property bool enabled_: true
    property real buttonRadius: Appearance.rounding.small
    property real buttonRadiusPressed: buttonRadius
    property color colBackground: "transparent"
    property color colBackgroundHover: Appearance.colors.colLayer1Hover
    property color colBackgroundToggled: Appearance.colors.colPrimary
    property color colBackgroundToggledHover: Appearance.colors.colPrimaryHover
    property color colRipple: Appearance.colors.colLayer1Active
    property color colRippleToggled: Appearance.colors.colPrimaryActive
    property var altAction
    property var middleClickAction
    property string tooltip: ""
    readonly property bool hovered: mouse.containsMouse
    readonly property bool down: mouse.pressed
    property real lastPressX: 0
    property real lastPressY: 0
    signal clicked()

    implicitWidth: contentHolder.childrenRect.width
    implicitHeight: 30
    opacity: enabled_ ? 1 : 0.4

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: root.down ? root.buttonRadiusPressed : root.buttonRadius
        color: root.toggled ? (root.hovered ? root.colBackgroundToggledHover : root.colBackgroundToggled)
                            : (root.hovered ? root.colBackgroundHover : root.colBackground)
        clip: true
        Behavior on color { ColorAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveFast.bezierCurve } }
        Behavior on radius { NumberAnimation { duration: Appearance.animation.clickBounce.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.clickBounce.bezierCurve } }

        // 물결 (둥근 모서리 밖은 layer 마스크 대신 radius 큰 원 + clip 으로 대신한다)
        Rectangle {
            id: ripple
            property real cx: 0
            property real cy: 0
            property real r: 0
            x: cx - r; y: cy - r
            width: r * 2; height: r * 2; radius: r
            color: root.toggled ? root.colRippleToggled : root.colRipple
            opacity: 0
        }
    }

    ParallelAnimation {
        id: rippleIn
        NumberAnimation { target: ripple; property: "r"; from: 0; duration: 900; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animationCurves.standardDecel
            to: Math.sqrt(root.width * root.width + root.height * root.height) }
        NumberAnimation { target: ripple; property: "opacity"; to: 1; duration: 80 }
    }
    NumberAnimation { id: rippleOut; target: ripple; property: "opacity"; to: 0; duration: 500; easing.type: Easing.OutCubic }

    Item { id: contentHolder; anchors.fill: parent }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled_
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onPressed: (e) => {
            root.lastPressX = e.x; root.lastPressY = e.y
            if (e.button !== Qt.LeftButton) return
            ripple.cx = e.x; ripple.cy = e.y
            rippleOut.stop(); rippleIn.restart()
        }
        onReleased: rippleOut.restart()
        onCanceled: rippleOut.restart()
        onClicked: (e) => {
            if (e.button === Qt.RightButton) { if (root.altAction) root.altAction(e); return }
            if (e.button === Qt.MiddleButton) { if (root.middleClickAction) root.middleClickAction(); return }
            root.clicked()
        }
    }

    StyledToolTip { text: root.tooltip; shown: root.tooltip !== "" && mouse.containsMouse && !mouse.pressed }
}

// end4 StyledSwitch: Material 3 스위치. checked 를 바깥에서 넣고, toggled() 신호로 바꾼다. GPL-3.0
import QtQuick

Item {
    id: root
    property bool checked: false
    signal toggled()
    implicitWidth: 52
    implicitHeight: 32

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Appearance.colors.colPrimary : Appearance.colors.colSurfaceContainerHighest
        border.width: root.checked ? 0 : 2
        border.color: Appearance.colors.colOutline
        Behavior on color { ColorAnimation { duration: 150 } }
        Rectangle {
            property real d: mouse.pressed ? 28 : (root.checked ? 24 : 16)
            width: d; height: d; radius: d / 2
            anchors.verticalCenter: parent.verticalCenter
            x: root.checked ? parent.width - d - 4 : (mouse.pressed ? 2 : 8)
            color: root.checked ? Appearance.colors.colOnPrimary : Appearance.colors.colOutline
            Behavior on x { NumberAnimation { duration: Appearance.animation.elementMoveFast.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMove.bezierCurve } }
            Behavior on d { NumberAnimation { duration: 150 } }
        }
    }
    MouseArea { id: mouse; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggled() }
}

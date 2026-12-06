// end4 BarGroup: 바 안의 둥근 묶음 (위아래 4px 여백, 알약 모양). GPL-3.0
import QtQuick

Item {
    id: root
    default property alias items: row.data
    property real padding: 5
    property real spacing: 4
    property color color: Appearance.getColorFromName(Config.store.barGroupColor)
    property bool paintBackground: true
    property real startRadius: height / 2
    property real endRadius: height / 2

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: Appearance.sizes.baseBarHeight
    Behavior on implicitWidth { NumberAnimation { duration: Appearance.animation.elementResize.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementResize.bezierCurve } }

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 4
        anchors.bottomMargin: 4
        color: root.paintBackground ? root.color : "transparent"
        topLeftRadius: root.startRadius; bottomLeftRadius: root.startRadius
        topRightRadius: root.endRadius; bottomRightRadius: root.endRadius
        Behavior on color { ColorAnimation { duration: 200 } }
    }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: root.spacing
    }
}

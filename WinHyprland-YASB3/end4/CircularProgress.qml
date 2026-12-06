// end4 ClippedOutlineCircularProgress / FilledCircularProgress 의 Shapes 버전. GPL-3.0
import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property real value: 0              // 0 ~ 1
    property real lineWidth: 2
    property real implicitSize: 20
    property bool filled: false
    property color colPrimary: Appearance.colors.colOnSecondaryContainer
    property color colSecondary: Appearance.colors.colSecondaryContainer
    default property alias content: inner.data
    implicitWidth: implicitSize
    implicitHeight: implicitSize

    property real shown: Math.max(0, Math.min(1, value))
    Behavior on shown { NumberAnimation { duration: 600; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animationCurves.standardDecel } }

    readonly property real rr: (Math.min(width, height) - lineWidth) / 2

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        // 바탕 원 (filled 일 때는 채운 원판)
        ShapePath {
            strokeColor: root.filled ? "transparent" : root.colSecondary
            strokeWidth: root.lineWidth
            fillColor: root.filled ? root.colSecondary : "transparent"
            PathAngleArc { centerX: root.width / 2; centerY: root.height / 2; radiusX: root.rr; radiusY: root.rr; startAngle: 0; sweepAngle: 360 }
        }
        // 값 호
        ShapePath {
            strokeColor: root.colPrimary
            strokeWidth: root.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: root.width / 2; centerY: root.height / 2; radiusX: root.rr; radiusY: root.rr; startAngle: -90; sweepAngle: 360 * root.shown }
        }
    }
    Item { id: inner; anchors.fill: parent }
}

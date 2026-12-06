// Material 모양 하나를 색으로 채워 그린다 (Shapes.js). GPL-3.0
import QtQuick
import "../../end4"
import QtQuick.Shapes
import "Shapes.js" as Shapes

Item {
    id: si
    property string shape: "Circle"
    property color color: "white"
    // 가장자리를 매끈하게 하는 자체 레이어. 다른 효과의 마스크로 쓸 때는 끄고 바깥 레이어에서 매끈하게 한다
    // (레이어 안의 레이어는 마스크로 쓰면 그려지지 않는 경우가 있다)
    property bool ownLayer: true
    Shape {
        anchors.fill: parent
        layer.enabled: si.ownLayer; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
        layer.samples: 4
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: si.color
            PathPolyline { path: Shapes.points(si.shape, Math.max(1, si.width), Math.max(1, si.height)) }
        }
    }
}

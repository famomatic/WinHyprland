// end4 RoundCorner: 화면 모서리를 둥글게 보이게 하는 오목한 조각. GPL-3.0
// Shape 대신 "두꺼운 테두리의 둥근 사각형을 잘라 보기" 방식으로 그린다 (Shape 를 쓴 판은 YASB 를 멈추게 했다).
// (left / top 은 Item 의 고정 속성(앵커)이라 이름으로 쓸 수 없다)
// corner: 0 왼쪽 위, 1 오른쪽 위, 2 왼쪽 아래, 3 오른쪽 아래
import QtQuick

Item {
    id: root
    property int corner: 0
    property color color: "#000000"
    property real size: 23
    implicitWidth: size
    implicitHeight: size
    clip: true

    readonly property bool isLeft: corner === 0 || corner === 2
    readonly property bool isTop: corner === 0 || corner === 1
    // 테두리 두께: 모서리 바깥을 채울 만큼
    readonly property real b: size

    Rectangle {
        width: (root.size + root.b) * 2
        height: width
        radius: root.size + root.b
        color: "transparent"
        border.width: root.b
        border.color: root.color
        antialiasing: true
        // 안쪽 둥근 모서리가 이 조각의 모서리와 맞도록 놓는다
        x: root.isLeft ? -root.b : root.size - width + root.b
        y: root.isTop ? -root.b : root.size - height + root.b
    }
}

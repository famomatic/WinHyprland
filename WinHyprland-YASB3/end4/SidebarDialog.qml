// end4 사이드바 안 대화 상자: 뒤를 어둡게 하고 아래에서 카드가 올라온다. GPL-3.0
// 안에 넣은 내용은 content 영역(카드 안, 제목 아래)에 배치된다.
import QtQuick

Item {
    id: root
    property bool shown: false
    property string title: ""
    property bool showSwitch: false
    property bool switchChecked: false
    signal switchToggled()
    signal closed()
    default property alias content: body.data
    property real cardHeight: parent ? parent.height * 0.62 : 400

    anchors.fill: parent
    visible: opacity > 0
    opacity: shown ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Appearance.animation.elementMoveFast.duration } }
    z: 50

    Rectangle {
        anchors.fill: parent
        radius: Appearance.rounding.large
        color: Appearance.colors.colScrim
        MouseArea { anchors.fill: parent; onClicked: root.closed() }
    }
    Rectangle {
        id: card
        x: 12
        width: parent.width - 24
        height: root.cardHeight
        y: root.shown ? parent.height - height - 12 : parent.height
        Behavior on y { NumberAnimation { duration: Appearance.animation.elementMove.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve } }
        radius: Appearance.rounding.large
        color: Appearance.colors.colSurfaceContainerHigh
        MouseArea { anchors.fill: parent }   // 뒤로 클릭이 새지 않게

        StyledText {
            id: titleText
            x: 20; y: 18
            text: root.title
            font.pixelSize: Appearance.font.pixelSize.huge
            color: Appearance.colors.colOnSurface
        }
        StyledSwitch {
            visible: root.showSwitch
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: titleText.verticalCenter
            checked: root.switchChecked
            onToggled: root.switchToggled()
        }
        Item {
            id: body
            x: 12
            y: titleText.y + titleText.height + 12
            width: parent.width - 24
            height: parent.height - y - doneBtn.height - 22
        }
        RippleButton {
            id: doneBtn
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
            implicitWidth: doneText.implicitWidth + 32
            implicitHeight: 38
            buttonRadius: 19
            colBackgroundHover: Appearance.colors.colLayer3Hover
            onClicked: root.closed()
            StyledText { id: doneText; anchors.centerIn: parent; text: "완료"; font.weight: Font.DemiBold; color: Appearance.colors.colPrimary }
        }
    }
}

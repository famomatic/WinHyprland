// end4 StyledText. animateChange 가 true 면 글자가 바뀔 때 위로 빠지고 아래에서 올라온다. GPL-3.0
import QtQuick

Text {
    id: root
    property bool animateChange: false
    property real animationDistanceY: 6
    readonly property bool shouldUseNumberFont: /^[\d:.,% ]+$/.test(root.text)

    // 배율로 키운 바탕화면 위젯 창에서는 Native 글자가 흐려지므로 Qt 글자(거리장)로 그린다
    renderType: root.Window.window && String(root.Window.window.title).indexOf("end4 Desktop") === 0 && GlobalStates.deskScale !== 1 ? Text.QtRendering : Text.NativeRendering
    verticalAlignment: Text.AlignVCenter
    font.family: shouldUseNumberFont ? Appearance.font.family.numbers : Appearance.font.family.main
    font.pixelSize: Appearance.font.pixelSize.small
    color: Appearance.m3colors.m3onBackground
    linkColor: Appearance.m3colors.m3primary

    Behavior on text {
        enabled: root.animateChange
        SequentialAnimation {
            alwaysRunToEnd: true
            ParallelAnimation {
                NumberAnimation { target: root; property: "anchors.verticalCenterOffset"; to: -root.animationDistanceY; duration: 120; easing.type: Easing.InSine }
                NumberAnimation { target: root; property: "opacity"; to: 0; duration: 120; easing.type: Easing.InSine }
            }
            PropertyAction {}
            PropertyAction { target: root; property: "anchors.verticalCenterOffset"; value: root.animationDistanceY }
            ParallelAnimation {
                NumberAnimation { target: root; property: "anchors.verticalCenterOffset"; to: 0; duration: 150; easing.type: Easing.OutSine }
                NumberAnimation { target: root; property: "opacity"; to: 1; duration: 150; easing.type: Easing.OutSine }
            }
        }
    }
}

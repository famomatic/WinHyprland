// end4 MaterialSymbol: Material Symbols Rounded 아이콘. text 에 아이콘 이름(예: "wifi")을 넣는다. GPL-3.0
// 이름은 Icons.qml 에서 코드포인트로 바꿔 그린다. 아이콘 글꼴이 없으면 영어 이름이 바를 망가뜨리지 않도록 비워 둔다.
import QtQuick

Item {
    id: root
    property string text: ""
    property real iconSize: Appearance.font.pixelSize.small
    property real fill: 0
    property color color: Appearance.m3colors.m3onBackground
    property alias font: label.font

    implicitWidth: iconSize
    implicitHeight: iconSize

    Text {
        id: label
        anchors.centerIn: parent
        visible: Appearance.hasIconFont
        text: Icons.glyph(root.text)
        color: root.color
        // 배율로 키운 바탕화면 위젯 창에서는 Native 글자가 흐려지므로 Qt 글자(거리장)로 그린다
        renderType: label.Window.window && String(label.Window.window.title).indexOf("end4 Desktop") === 0 && GlobalStates.deskScale !== 1 ? Text.QtRendering : Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        font.family: Appearance.font.family.iconMaterial
        font.pixelSize: root.iconSize
        font.hintingPreference: Font.PreferNoHinting
        font.variableAxes: ({ "FILL": root.fill >= 0.5 ? 1 : 0, "opsz": Math.max(20, Math.min(48, root.iconSize)) })
    }

    Behavior on fill { NumberAnimation { duration: Appearance.animation.elementMoveFast.duration } }
}

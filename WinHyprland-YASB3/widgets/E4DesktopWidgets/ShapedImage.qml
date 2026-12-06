// 그림을 Material 모양으로 오려 그린다. 그림이 없으면 바탕색 모양만. GPL-3.0
import QtQuick
import QtQuick.Effects
import "../../end4"

Item {
    id: sh
    property string shape: "Circle"
    property string source: ""
    property color fallback: Appearance.colors.colPrimaryContainer
    property int decodeWidth: 600
    readonly property bool ready: img.status === Image.Ready

    ShapeItem { anchors.fill: parent; shape: sh.shape; color: sh.fallback; visible: !sh.ready }
    Item {
        id: art
        anchors.fill: parent
        visible: false
        layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
        Image {
            id: img
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            sourceSize.width: sh.decodeWidth
            source: sh.source
        }
    }
    Item {
        id: mask
        anchors.fill: parent
        visible: false
        layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
        layer.samples: 4
        // 원은 둥근 사각형으로 (가장 확실한 마스크), 그 밖의 모양은 Shape 로
        Rectangle { anchors.fill: parent; radius: width / 2; visible: sh.shape === "Circle" || sh.shape === "" }
        ShapeItem { anchors.fill: parent; shape: sh.shape; ownLayer: false; visible: !(sh.shape === "Circle" || sh.shape === "") }
    }
    MultiEffect {
        anchors.fill: parent
        source: art
        visible: sh.ready
        maskEnabled: true
        maskSource: mask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
}

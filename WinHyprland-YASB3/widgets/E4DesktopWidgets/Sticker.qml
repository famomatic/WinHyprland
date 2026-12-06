// end4-pC 배경 스티커: 배경이 투명한 그림에 테두리(같은 모양으로 번진 띠)를 두른다. GPL-3.0
// 그림을 끌어다 놓으면 바뀐다. 휠: 크기, Ctrl+휠: 기울기, 두 번 클릭: 기울기 처음으로.
import QtQuick
import QtQuick.Effects
import "../../end4"

Item {
    id: root
    readonly property string path: Config.store.desktopStickerPath
    readonly property int size: Config.store.desktopStickerSize
    readonly property real angle: Config.store.desktopStickerRotation
    readonly property color outline: Config.store.desktopStickerOutlineColor
    readonly property int outlineWidth: Config.store.desktopStickerOutlineWidth
    readonly property real pad: outlineWidth + 8
    implicitWidth: size + pad * 2
    implicitHeight: size + pad * 2
    readonly property string url: path === "" ? "" : "file:///" + String(path).replace(/\\/g, "/")

    Item {
        anchors.fill: parent
        rotation: root.angle
        Image {
            id: pic
            x: root.pad; y: root.pad
            width: root.size; height: root.size
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            sourceSize.width: 512
            source: root.url
            visible: false
            layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
        }
        // 테두리: 그림의 투명 가장자리를 따라 번지는 띠 (그림자를 크게 키워 흐림 없이)
        MultiEffect {
            x: pic.x; y: pic.y; width: pic.width; height: pic.height
            source: pic
            visible: root.path !== "" && pic.status === Image.Ready
            shadowEnabled: root.outlineWidth > 0
            shadowBlur: 0.12
            shadowColor: root.outline
            shadowOpacity: 1
            shadowScale: 1 + root.outlineWidth * 2 / Math.max(1, root.size)
        }
        MaterialSymbol {
            anchors.centerIn: parent
            visible: root.path === "" || pic.status === Image.Error
            text: drop.hover ? "download" : "image"
            fill: drop.hover ? 1 : 0
            iconSize: root.size / 3
            color: drop.hover ? Appearance.colors.colPrimary : Appearance.colors.colOnPrimaryContainer
        }
    }
    ImageDrop { id: drop; anchors.fill: parent; exts: ["png", "svg", "webp", "gif"]; onPicked: (p) => Config.store.desktopStickerPath = p }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        enabled: !Config.store.desktopWidgetsLocked
        onWheel: (w) => {
            if (w.modifiers & Qt.ControlModifier) Config.store.desktopStickerRotation = Math.max(-180, Math.min(180, Config.store.desktopStickerRotation + (w.angleDelta.y > 0 ? 3 : -3)))
            else Config.store.desktopStickerSize = Math.max(60, Math.min(800, Config.store.desktopStickerSize + (w.angleDelta.y > 0 ? 10 : -10)))
        }
    }
    TapHandler { acceptedButtons: Qt.LeftButton; onDoubleTapped: Config.store.desktopStickerRotation = 0 }
}

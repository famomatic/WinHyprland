// end4-pC 배경 시계 "pixel": 굵은 숫자 네 개를 겹쳐 놓고, 겹치는 곳은 뒤 숫자를 테두리만큼 파내 틈을 만든다. GPL-3.0
// 원본 PixelClock 의 배치 값을 그대로 쓴다. 가로 420x150, 세로 276x264. scaleBy 로 키운다.
import QtQuick
import QtQuick.Effects
import "../../end4"

Item {
    id: root
    property bool vertical: false
    property real scaleBy: 1
    property color tintSoft: Appearance.colors.colPrimaryContainer
    property color tintBold: Appearance.colors.colPrimary
    property date now: new Date()
    Timer { interval: 1000; running: root.visible; repeat: true; onTriggered: root.now = new Date() }

    implicitWidth: (vertical ? 276 : 420) * scaleBy
    implicitHeight: (vertical ? 264 : 150) * scaleBy
    readonly property real w: implicitWidth
    readonly property real h: implicitHeight

    readonly property string hh: Qt.formatTime(now, Config.store.clock24h ? "HH" : "hh")
    readonly property string mm: Qt.formatTime(now, "mm")
    readonly property var digits: [hh[0], hh[1], mm[0], mm[1]]
    readonly property string family: Appearance.hasFont("Google Sans Flex") ? "Google Sans Flex" : Appearance.font.family.main

    readonly property real tileW: vertical ? w * 0.66 : w * 0.327
    readonly property real tileH: vertical ? h * 0.66 : h * 0.9
    readonly property real glyphSize: vertical ? h * 0.66 : h * 0.85
    readonly property real fringe: vertical ? w * 0.026 : h * 0.03
    readonly property var pos: vertical
        ? [[0, h * -0.04], [w * 0.30, h * -0.04], [0, h * 0.42], [w * 0.30, h * 0.42]]
        : [[0, h * 0.05], [w * 0.163, h * 0.05], [w * 0.50, h * 0.05], [w * 0.653, h * 0.05]]
    // 왼쪽 위·오른쪽 아래는 옅은 색, 나머지는 진한 색
    readonly property var soft: [true, false, false, true]

    // 숫자 i 를 파낼 자리: 뒤에 그려지는 숫자들의 테두리 고리 (16점 + 가운데)
    function punches(i) {
        const out = []
        for (let j = i + 1; j < 4; j++)
            for (let k = 0; k <= 16; k++) {
                const a = k / 16 * Math.PI * 2
                const r = k === 16 ? 0 : root.fringe
                out.push({ d: j, x: root.pos[j][0] + r * Math.cos(a), y: root.pos[j][1] + r * Math.sin(a) })
            }
        return out
    }

    // 유리 바탕이면 숫자 모양으로 흐린 배경화면을 오려 보여 준다 (원본 blurWidgets)
    readonly property bool glass: Config.store.desktopBlurWidgets || Config.store.desktopGlass
    Component { id: shadowFx; MultiEffect { shadowEnabled: true; shadowColor: Appearance.colors.colShadow; shadowBlur: 0.5; shadowVerticalOffset: 3; shadowOpacity: 0.45 } }
    Item {
        id: glassBox
        anchors.fill: parent
        visible: false
        layer.enabled: root.glass; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
        Loader { anchors.fill: parent; active: root.glass; sourceComponent: Glass { radius: 0 } }
    }
    MultiEffect {
        anchors.fill: parent
        visible: root.glass
        source: glassBox
        maskEnabled: true
        maskSource: glyphs
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
    Item {
        id: glyphs
        anchors.fill: parent
        // 유리 바탕이면 흐린 배경화면 위에 숫자 색을 55% 로 얹는다 (원본: 흐린 배경 + 색 0.55)
        opacity: root.glass ? 0.55 : 1
        layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
        layer.effect: root.glass ? null : shadowFx
        Repeater {
            model: 4
            delegate: Item {
                id: g
                required property int index
                readonly property bool last: index === 3
                width: root.w; height: root.h
                Item {
                    id: src
                    anchors.fill: parent
                    visible: g.last
                    layer.enabled: !g.last; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
                    Text {
                        x: root.pos[g.index][0]; y: root.pos[g.index][1]
                        width: root.tileW; height: root.tileH
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: root.digits[g.index] || ""
                        font.family: root.family
                        font.weight: Font.Black
                        font.pixelSize: root.glyphSize
                        color: root.soft[g.index] ? root.tintSoft : root.tintBold
                    }
                }
                Item {
                    id: mask
                    anchors.fill: parent
                    visible: false
                    layer.enabled: !g.last; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
                    Repeater {
                        model: g.last ? [] : root.punches(g.index)
                        delegate: Text {
                            required property var modelData
                            x: modelData.x; y: modelData.y
                            width: root.tileW; height: root.tileH
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: root.digits[modelData.d] || ""
                            font.family: root.family
                            font.weight: Font.Black
                            font.pixelSize: root.glyphSize
                            color: "white"
                        }
                    }
                }
                MultiEffect {
                    anchors.fill: parent
                    visible: !g.last
                    source: src
                    maskEnabled: true
                    maskInverted: true
                    maskSource: mask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1
                }
            }
        }
        // 콜론 (가로일 때만)
        Column {
            visible: !root.vertical
            x: root.pos[1][0] + root.tileW + (root.pos[2][0] - (root.pos[1][0] + root.tileW)) / 2 - root.w * 0.03
            y: root.pos[0][1] + root.tileH / 2 - height / 2
            spacing: root.h * 0.04
            Repeater {
                model: 2
                delegate: Rectangle { width: root.h * 0.2; height: width; radius: width / 2; color: root.tintBold }
            }
        }
    }
}

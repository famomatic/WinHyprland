// %USERPROFILE%\.config\yasb\layouts\hypr.qml
// WinHyprland - 바 바탕은 투명, 왼쪽/미디어/가운데/오른쪽이 각자 떠 있는 둥근 알약 (Waybar 스타일)
//
// pad    : 알약 안쪽 좌우 여백
// 알약 색과 테두리는 테마(themes\catppuccin-mocha.qml)의 bar.background / bar.border 를 쓴다.

import QtQuick
import QtQuick.Effects
import Yasb
import Yasb.Bar

BarBase {
    id: root

    readonly property int pad: 12
    // 알약 사이 간격
    readonly property int gap: 8

    color: "transparent"
    radius: 0
    padding: 0
    spacing: 10

    // 블러는 세 알약 뒤에만
    backdropShapes: [leftPill, mediaPill, centerPill, rightPill]
        .filter(p => p.visible)
        .map(p => ({ x: p.x, y: p.y, width: p.width, height: p.height, radius: p.radius }))

    // ---------- 왼쪽
    Rectangle {
        id: leftPill
        x: 0
        width: leftSlot.width + root.pad * 2
        height: root.height
        radius: height / 2
        color: root.theme.bar.background
        border.width: 1
        border.color: root.theme.bar.border
        visible: leftSlot.widgets.length > 0

        WidgetSlot {
            id: leftSlot
            bar: root
            name: "left"
            x: root.pad
            height: parent.height
        }
    }

    // ---------- 미디어 (왼쪽 알약 바로 옆, 흐린 앨범 아트 배경)
    NowPlaying { id: nowPlaying }

    Rectangle {
        id: mediaPill
        x: leftPill.visible ? leftPill.x + leftPill.width + root.gap : 0
        width: mediaSlot.width + root.pad * 2
        height: root.height
        radius: height / 2
        color: root.theme.bar.background
        border.width: 1
        border.color: root.theme.bar.border
        visible: mediaSlot.width > 0

        // 흐린 앨범 아트
        Item {
            id: art
            anchors.fill: parent
            anchors.margins: 1
            visible: nowPlaying.thumbnail !== ""
            opacity: 0.55
            layer.enabled: visible
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: artMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }

            Image {
                anchors.centerIn: parent
                width: parent.width + 80
                height: width
                source: nowPlaying.thumbnail
                sourceSize: Qt.size(128, 128)
                fillMode: Image.PreserveAspectCrop
                layer.enabled: true
                layer.effect: MultiEffect {
                    blurEnabled: true
                    blur: 1
                    blurMax: 40
                    saturation: 0.2
                }
            }
            // 글자가 잘 읽히도록 살짝 어둡게
            Rectangle {
                anchors.fill: parent
                color: Qt.alpha("#11111b", 0.35)
            }
        }
        Rectangle {
            id: artMask
            anchors.fill: art
            radius: height / 2
            visible: false
            layer.enabled: true
        }

        WidgetSlot {
            id: mediaSlot
            bar: root
            name: "media"
            x: root.pad
            height: parent.height
        }
    }

    // ---------- 가운데
    Rectangle {
        id: centerPill
        x: Math.round((root.width - width) / 2)
        width: centerSlot.width + root.pad * 2
        height: root.height
        radius: height / 2
        color: root.theme.bar.background
        border.width: 1
        border.color: root.theme.bar.border
        visible: centerSlot.widgets.length > 0

        WidgetSlot {
            id: centerSlot
            bar: root
            name: "center"
            x: root.pad
            height: parent.height
        }
    }

    // ---------- 오른쪽
    Rectangle {
        id: rightPill
        x: root.width - width
        width: rightSlot.width + root.pad * 2
        height: root.height
        radius: height / 2
        color: root.theme.bar.background
        border.width: 1
        border.color: root.theme.bar.border
        visible: rightSlot.widgets.length > 0

        WidgetSlot {
            id: rightSlot
            bar: root
            name: "right"
            x: root.pad
            height: parent.height
        }
    }

    // ---------- 화면에 안 보이는 위젯 자리 (알림 팝업처럼 바에 그릴 것이 없는 위젯)
    WidgetSlot {
        bar: root
        name: "hidden"
        width: 0
        height: root.height
        clip: true
    }
}

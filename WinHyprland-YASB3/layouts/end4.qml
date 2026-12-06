// %USERPROFILE%\.config\yasb\layouts\end4.qml
// end4-pC (illogical-impulse) 상단 바 배치. GPL-3.0
//   왼쪽: left 슬롯 / 가운데: center 슬롯 (화면 정중앙) / 오른쪽: right 슬롯
// 바 모양은 end4\settings.ini 의 barStyle 로 고른다.
//   hug     : 화면 위에 붙은 바 (end4 기본). config.yaml 의 margin 은 0
//   float   : 둥근 모서리로 떠 있는 바
//   islands : 바탕 없이 묶음(알약)만

import QtQuick
import Yasb
import Yasb.Bar
import "../end4"

BarBase {
    id: root

    readonly property string style: Config.store.barStyle
    readonly property bool showBg: Config.store.barShowBackground && style !== "islands"
    readonly property real sidePad: style === "hug" ? 6 : 4

    color: "transparent"
    radius: 0
    padding: 0
    // 묶음 사이 간격
    spacing: 4

    // 블러 영역: 바 전체, 또는 islands 면 각 슬롯
    backdropShapes: showBg
        ? [{ x: 0, y: 0, width: width, height: height, radius: bg.radius }]
        : [leftSlot, centerSlot, rightSlot].filter(s => s.width > 0)
            .map(s => ({ x: s.x, y: s.y + 4, width: s.width, height: s.height - 8, radius: (s.height - 8) / 2 }))

    Rectangle {
        id: bg
        anchors.fill: parent
        visible: root.showBg
        color: Appearance.colors.colLayer0
        radius: root.style === "float" ? Appearance.rounding.windowRounding : 0
        border.width: root.style === "float" ? 1 : 0
        border.color: Appearance.colors.colLayer0Border
        Behavior on color { ColorAnimation { duration: 300 } }
    }

    WidgetSlot {
        id: leftSlot
        bar: root
        name: "left"
        x: root.sidePad
        height: parent.height
    }

    WidgetSlot {
        id: centerSlot
        bar: root
        name: "center"
        x: Math.round((parent.width - width) / 2)
        height: parent.height
    }

    WidgetSlot {
        id: rightSlot
        bar: root
        name: "right"
        x: parent.width - width - root.sidePad
        height: parent.height
    }

    // 화면에 안 보이는 위젯 (알림 토스트 등)
    WidgetSlot {
        bar: root
        name: "hidden"
        width: 0
        height: parent.height
        clip: true
    }
}

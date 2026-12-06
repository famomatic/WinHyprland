// end4 바 위젯 팝업 (ClockWidgetPopup, ResourcesPopup 등): 바 위젯에 마우스를 잠깐 올리면 아래에 뜨는 카드. GPL-3.0
// 위젯마다 같은 파일을 하나씩 둔다 (end4 공통 목록이 바뀌면 YASB 를 다시 켜야 해서, 위젯 폴더에 두면 그런 일이 없다).
// 사용: HoverPopup { bar: root.bar; anchorItem: root; hovered: myHover.hovered; <내용> }
import QtQuick
import "../../end4"

Item {
    id: root
    property var bar
    property Item anchorItem: parent
    property bool hovered: false
    property bool enabled_: true
    default property alias content: body.data
    readonly property bool want: enabled_ && (hovered || cardHover.hovered)

    width: 0; height: 0

    onWantChanged: {
        if (want) { hideTimer.stop(); if (!win.shown) showTimer.restart() }
        else { showTimer.stop(); hideTimer.restart() }
    }
    Timer { id: showTimer; interval: 400; onTriggered: if (root.want) root.openNow() }
    Timer { id: hideTimer; interval: 250; onTriggered: if (!root.want) { win.shown = false; closeTimer.restart() } }
    Timer { id: closeTimer; interval: 220; onTriggered: if (!win.shown) win.visible = false }

    function openNow() {
        const a = root.anchorItem
        const s = a.Screen
        const cx = a.mapToGlobal(a.width / 2, 0).x
        win.x = Math.round(Math.max(s.virtualX + 6, Math.min(cx - win.width / 2, s.virtualX + s.width - win.width - 6)))
        win.y = Math.round(root.bar.mapToGlobal(0, root.bar.height).y + 2)
        closeTimer.stop()
        win.visible = true
        win.shown = true
    }

    Window {
        id: win
        property bool shown: false
        visible: false
        transientParent: null
        title: "end4 Bar Popup"
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
            | Qt.WindowDoesNotAcceptFocus
        width: card.width + 16
        height: card.height + 16

        Rectangle {
            id: card
            x: 8
            y: win.shown ? 8 : 0
            opacity: win.shown ? 1 : 0
            width: body.childrenRect.width + 28
            height: body.childrenRect.height + 24
            radius: Appearance.rounding.normal
            color: Appearance.colors.colLayer0Base
            border.width: 1
            border.color: Appearance.colors.colLayer0Border
            Behavior on y { NumberAnimation { duration: Appearance.animation.elementMoveEnter.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve } }
            Behavior on opacity { NumberAnimation { duration: 150 } }
            HoverHandler { id: cardHover }
            Item {
                id: body
                x: 14; y: 12
                width: childrenRect.width
                height: childrenRect.height
            }
        }
    }
}

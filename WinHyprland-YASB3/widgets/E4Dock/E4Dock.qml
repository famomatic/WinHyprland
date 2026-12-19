// end4 Dock 의 YASB 이식본: 화면 아래 가운데에 떠 있는 독. GPL-3.0
//   - 고정 앱과 열린 앱 (작업 표시줄과 같은 목록, YASB TaskbarApps)
//   - 아이콘 아래 점: 열린 창 수, 지금 창이면 길고 primary 색
//   - 왼쪽 클릭: 열기 / 창 전환 (창이 여럿이면 차례로), 가운데 클릭: 새로 열기, 오른쪽 클릭: 메뉴(창 목록, 고정, 모두 닫기)
//   - 아이콘에 마우스를 올리면 창 미리보기: 골라서 누르면 그 창, 가운데 클릭이나 X 로 닫기
//   - 맨 왼쪽 핀 버튼: 독 고정. 고정을 풀면 화면 맨 아래에 마우스를 댈 때만 올라온다
//   - 맨 오른쪽 버튼: Windows 검색
// 모든 모니터에 뜨고, 전체 화면 게임 중(바가 숨을 때)에는 사라진다.
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        // true 면 이 모니터에 있는 창만 보여 준다
        property bool onlyThisScreen: false
        property string appsCommand: 'start "" ms-search:'
        property int hideDelay: 500
        property int bottomGap: 6
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool barShown: root.Window.window ? root.Window.window.visible : false
    readonly property bool enabledHere: Config.store.dockEnable && barShown
    readonly property real iconSize: Config.store.dockIconSize
    readonly property real cell: iconSize + 14

    TaskbarApps {
        id: taskbar
        screenName: root.settings.onlyThisScreen ? root.bar.screenName : ""
        onlyVisible: true
    }
    Process { id: runner; shell: true; command: root.settings.appsCommand }

    // 보이기 상태
    property bool revealed: Config.store.dockPinned
    readonly property bool keep: Config.store.dockPinned || dockHover.hovered || menu.visible || preview.visible
    onKeepChanged: { if (keep) { hideTimer.stop(); revealed = true } else hideTimer.restart() }
    Timer { id: hideTimer; interval: root.settings.hideDelay; onTriggered: if (!root.keep) root.revealed = false }

    function place() {
        const s = root.Screen
        dockWin.x = Math.round(s.virtualX + (s.width - dockWin.width) / 2)
        dockWin.y = Math.round(s.virtualY + s.height - dockWin.height)
        trigger.width = Math.max(400, dockWin.width)
        trigger.x = Math.round(s.virtualX + (s.width - trigger.width) / 2)
        if (trigger.height !== 6) trigger.height = 6
        trigger.y = Math.round(s.virtualY + s.height - 6)
        // 화면 테두리(end4 Frame)가 맨 아래 8px 를 같이 덮는다. 위에 있어야 마우스를 받는다
        if (trigger.visible) trigger.raise()
        // 독 본체도 같다. TOPMOST 표시만 있고 실제 순서는 일반 창 밑으로 밀려 있을 수 있어 다시 맨 위로 올린다
        if (dockWin.visible) dockWin.raise()
    }
    Component.onCompleted: Qt.callLater(place)
    // 설정 다시 읽기(테마·프리셋 적용) 뒤에는 화면 정보가 늦게 들어오므로 몇 번 더 자리를 잡는다
    onEnabledHereChanged: placeTimer.restart()
    onRevealedChanged: place()
    Timer { id: placeTimer; interval: 300; onTriggered: root.place() }
    // 숨은 동안 감지 띠가 제자리에 있는지 가끔 확인
    Timer { interval: 10000; repeat: true; running: trigger.visible; onTriggered: { const s = root.Screen; if (trigger.y !== Math.round(s.virtualY + s.height - 6) || trigger.height !== 6) root.place(); else trigger.raise() } }
    Timer { interval: 1500; running: true; onTriggered: root.place() }
    Timer { interval: 4000; running: true; onTriggered: root.place() }

    // 창 여러 개인 앱: 지금 창 다음 것으로
    function clickApp(app) {
        const w = app.windows || []
        if (w.length === 0) { taskbar.launch(app.id); return }
        if (w.length === 1) { taskbar.activate(w[0].hwnd); return }
        let i = w.findIndex(x => x.active)
        taskbar.focus(w[(i + 1) % w.length].hwnd)
    }

    // ---------------------------------------------------------------- 맨 아래 감지 띠 (독이 숨어 있을 때만)
    Window {
        id: trigger
        visible: root.enabledHere && !root.revealed
        transientParent: null
        title: "end4 Dock trigger"
        height: 6
        width: 400
        // 완전히 투명하면 마우스가 통과하므로 거의 투명한 색
        color: Qt.rgba(0, 0, 0, 0.01)
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
            | Qt.WindowDoesNotAcceptFocus
        // 다시 보일 때마다, 그리고 Windows 가 크기를 바꿔 버리면 자리를 다시 잡는다 (화면 맨 아래 줄까지 덮도록)
        onVisibleChanged: if (visible) { root.place(); trigger.raise() }
        onHeightChanged: if (height !== 6) placeTimer.restart()
        onYChanged: if (visible) placeTimer.restart()
        function reveal() { root.revealed = true; if (!root.keep) hideTimer.restart() }
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            onEntered: trigger.reveal()
            onPositionChanged: trigger.reveal()
            onPressed: trigger.reveal()
        }
    }

    // ---------------------------------------------------------------- 독
    Window {
        id: dockWin
        visible: root.enabledHere && (root.revealed || slideBox.y < dockWin.height)
        transientParent: null
        title: "end4 Dock"
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
            | Qt.WindowDoesNotAcceptFocus
        width: body.width + 20
        height: body.height + root.settings.bottomGap + 10
        onWidthChanged: root.place()
        onHeightChanged: root.place()

        Item {
            id: slideBox
            width: parent.width
            height: parent.height
            y: root.revealed ? 0 : dockWin.height
            Behavior on y { NumberAnimation { duration: Appearance.animation.elementMove.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: root.revealed ? Appearance.animation.elementMoveEnter.bezierCurve : Appearance.animation.elementMoveExit.bezierCurve } }

            HoverHandler { id: dockHover }

            Rectangle {
                id: body
                x: 10; y: 10
                width: row.implicitWidth + 16
                height: root.cell + 16
                radius: Appearance.rounding.large
                color: Appearance.colors.colLayer0
                border.width: 1
                border.color: Appearance.colors.colLayer0Border
                Behavior on width { NumberAnimation { duration: Appearance.animation.elementResize.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementResize.bezierCurve } }

                Row {
                    id: row
                    anchors.centerIn: parent
                    spacing: 2

                    // 고정 버튼
                    RippleButton {
                        anchors.verticalCenter: parent.verticalCenter
                        implicitWidth: root.cell * 0.7; implicitHeight: root.cell
                        buttonRadius: Appearance.rounding.normal
                        toggled: Config.store.dockPinned
                        colBackgroundToggled: Appearance.colors.colSecondaryContainer
                        colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                        colBackgroundHover: Appearance.colors.colLayer0Hover
                        tooltip: Config.store.dockPinned ? "독 고정 풀기" : "독 고정"
                        onClicked: Config.store.dockPinned = !Config.store.dockPinned
                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: "keep"; fill: Config.store.dockPinned ? 1 : 0; iconSize: 20
                            color: Config.store.dockPinned ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer0
                        }
                    }
                    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 1; height: root.cell * 0.6; color: Appearance.colors.colOutlineVariant }

                    // 앱들
                    Repeater {
                        model: taskbar.apps
                        delegate: RippleButton {
                            id: appBtn
                            required property var modelData
                            readonly property var wins: modelData.windows || []
                            readonly property bool active: wins.some(w => w.active)
                            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                            implicitWidth: root.cell; implicitHeight: root.cell
                            buttonRadius: Appearance.rounding.normal
                            colBackgroundHover: Appearance.colors.colLayer0Hover
                            colRipple: Appearance.colors.colLayer0Active
                            tooltip: modelData.name || (wins.length ? wins[0].title : "")
                            onClicked: { preview.hide(); root.clickApp(modelData) }
                            onHoveredChanged: {
                                if (hovered && appBtn.wins.length > 0) preview.want(appBtn)
                                else preview.leave(appBtn)
                            }
                            middleClickAction: () => taskbar.launch(appBtn.modelData.id)
                            altAction: () => menu.openFor(appBtn)

                            Image {
                                anchors.centerIn: parent
                                anchors.verticalCenterOffset: -2
                                width: root.iconSize; height: root.iconSize
                                sourceSize: Qt.size(root.iconSize * 2, root.iconSize * 2)
                                source: appBtn.modelData.icon || ""
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                                mipmap: true
                            }
                            // 열린 창 표시
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 2
                                spacing: 3
                                Repeater {
                                    model: Math.min(3, appBtn.wins.length)
                                    delegate: Rectangle {
                                        required property int index
                                        readonly property bool isActive: appBtn.active && index === 0
                                        width: isActive ? 12 : 5
                                        height: 4; radius: 2
                                        color: isActive ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer0
                                        opacity: isActive ? 1 : 0.45
                                        Behavior on width { NumberAnimation { duration: 200 } }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 1; height: root.cell * 0.6; color: Appearance.colors.colOutlineVariant }
                    // 앱 찾기
                    RippleButton {
                        anchors.verticalCenter: parent.verticalCenter
                        implicitWidth: root.cell * 0.7; implicitHeight: root.cell
                        buttonRadius: Appearance.rounding.normal
                        colBackgroundHover: Appearance.colors.colLayer0Hover
                        tooltip: "앱 찾기"
                        onClicked: runner.run()
                        MaterialSymbol { anchors.centerIn: parent; text: "apps"; iconSize: 22; color: Appearance.colors.colOnLayer0 }
                    }
                }
            }
        }
    }

    // ---------------------------------------------------------------- 오른쪽 클릭 메뉴
    BackdropPopup {
        id: menu
        property var app: ({})
        readonly property var wins: app.windows || []
        property real reveal: 0
        title: "end4 Dock menu"
        anchor: root
        theme: root.theme
        backdropItem: menuSurface
        width: 280
        height: menuCol.implicitHeight + 16
        font.family: Appearance.font.family.main
        enter: NumberAnimation { target: menu; property: "reveal"; to: 1; duration: 200; easing.type: Easing.OutCubic }
        exit: NumberAnimation { target: menu; property: "reveal"; to: 0; duration: 120; easing.type: Easing.InCubic }
        onVisibleChanged: if (!visible) reveal = 0

        function openFor(btn) {
            app = btn.modelData
            const p = btn.mapToGlobal(btn.width / 2, 0)
            const s = root.Screen
            x = Math.round(Math.max(s.virtualX + 6, Math.min(p.x - width / 2, s.virtualX + s.width - width - 6)))
            y = Math.round(p.y - height - 14)
            open()
        }

        Rectangle {
            id: menuSurface
            width: parent.width
            height: parent.height
            opacity: menu.reveal
            y: (1 - menu.reveal) * 10
            radius: Appearance.rounding.normal
            color: Appearance.colors.colLayer0Base
            border.width: 1
            border.color: Appearance.colors.colLayer0Border

            Column {
                id: menuCol
                x: 8; y: 8
                width: parent.width - 16
                spacing: 2

                StyledText {
                    leftPadding: 8; topPadding: 4; bottomPadding: 4
                    width: parent.width
                    elide: Text.ElideRight
                    text: menu.app.name || (menu.wins.length ? menu.wins[0].title : "")
                    font.weight: Font.DemiBold
                    color: Appearance.colors.colOnLayer0
                }
                // 창 목록
                Repeater {
                    model: menu.wins
                    delegate: RippleButton {
                        id: winBtn
                        required property var modelData
                        width: menuCol.width; implicitHeight: 34
                        buttonRadius: Appearance.rounding.small
                        colBackgroundHover: Appearance.colors.colLayer1Hover
                        onClicked: { menu.close(); taskbar.focus(modelData.hwnd) }
                        MaterialSymbol { x: 8; anchors.verticalCenter: parent.verticalCenter; text: "web_asset"; iconSize: 18
                            color: winBtn.modelData.active ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1 }
                        StyledText { x: 34; width: parent.width - 42; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight
                            text: winBtn.modelData.title; font.pixelSize: Appearance.font.pixelSize.smaller + 1; color: Appearance.colors.colOnLayer1 }
                    }
                }
                Rectangle { visible: menu.wins.length > 0; width: parent.width; height: 1; color: Appearance.colors.colOutlineVariant }
                Repeater {
                    model: [
                        { i: "open_in_new", t: "새로 열기", a: "launch", show: true },
                        { i: menu.app.pinned ? "keep_off" : "keep", t: menu.app.pinned ? "독에서 고정 풀기" : "독에 고정", a: "pin", show: menu.app.pinned || menu.wins.length > 0 },
                        { i: "close", t: menu.wins.length > 1 ? "창 " + menu.wins.length + "개 모두 닫기" : "닫기", a: "close", show: menu.wins.length > 0 }
                    ]
                    delegate: RippleButton {
                        id: actBtn
                        required property var modelData
                        visible: modelData.show
                        width: menuCol.width; implicitHeight: visible ? 34 : 0
                        buttonRadius: Appearance.rounding.small
                        colBackgroundHover: Appearance.colors.colLayer1Hover
                        onClicked: {
                            const a = modelData.a, app = menu.app
                            menu.close()
                            if (a === "launch") taskbar.launch(app.id)
                            else if (a === "pin") { if (app.pinned) taskbar.unpin(app.id); else taskbar.pin(app.id) }
                            else if (a === "close") for (const w of (app.windows || [])) taskbar.close(w.hwnd)
                        }
                        MaterialSymbol { x: 8; anchors.verticalCenter: parent.verticalCenter; text: actBtn.modelData.i; iconSize: 18; color: Appearance.colors.colOnLayer1 }
                        StyledText { x: 34; anchors.verticalCenter: parent.verticalCenter; text: actBtn.modelData.t; font.pixelSize: Appearance.font.pixelSize.smaller + 1; color: Appearance.colors.colOnLayer1 }
                    }
                }
            }
        }
    }

    // ---------------------------------------------------------------- 창 미리보기 (아이콘에 마우스를 올리면)
    // 창이 여럿이면 하나씩 미리보기로 보여 주고, 누르면 그 창으로. 가운데 클릭이나 X 로 닫기
    Window {
        id: preview
        property var app: ({})
        property Item btn: null
        property Item pendingBtn: null
        readonly property var wins: app.windows || []
        visible: false
        transientParent: null
        title: "end4 Dock preview"
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint | Qt.WindowDoesNotAcceptFocus
        width: pCard.width + 16
        height: pCard.height + 16

        function want(b) { pendingBtn = b; hideT.stop(); if (visible) showNow(); else showT.restart() }
        function leave(b) { if (pendingBtn === b) pendingBtn = null; showT.stop(); hideT.restart() }
        function hide() { showT.stop(); visible = false }
        function showNow() {
            if (!pendingBtn) return
            btn = pendingBtn
            app = btn.modelData
            const p = btn.mapToGlobal(btn.width / 2, 0)
            const s = root.Screen
            Qt.callLater(() => {
                preview.x = Math.round(Math.max(s.virtualX + 6, Math.min(p.x - preview.width / 2, s.virtualX + s.width - preview.width - 6)))
                preview.y = Math.round(p.y - preview.height - 6)
            })
            visible = true
        }
        Timer { id: showT; interval: 350; onTriggered: preview.showNow() }
        Timer { id: hideT; interval: 350; onTriggered: if (!pHover.hovered && !preview.pendingBtn) preview.visible = false }

        Rectangle {
            id: pCard
            x: 8; y: 8
            width: pRow.implicitWidth + 16
            height: pRow.implicitHeight + 16
            radius: Appearance.rounding.normal
            color: Appearance.colors.colLayer0Base
            border.width: 1
            border.color: Appearance.colors.colLayer0Border
            HoverHandler { id: pHover; onHoveredChanged: if (!hovered) hideT.restart(); else hideT.stop() }
            Row {
                id: pRow
                x: 8; y: 8
                spacing: 8
                Repeater {
                    model: preview.wins
                    delegate: Rectangle {
                        id: wcard
                        required property var modelData
                        width: 220; height: 160
                        radius: Appearance.rounding.small
                        color: wMouse.containsMouse ? Appearance.colors.colLayer1Hover : (modelData.active ? Appearance.colors.colSecondaryContainer : Appearance.colors.colLayer1)
                        StyledText {
                            x: 10; y: 8; width: parent.width - 46
                            elide: Text.ElideRight
                            text: wcard.modelData.title
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            color: Appearance.colors.colOnLayer1
                        }
                        WindowThumbnail {
                            x: 8; y: 34
                            width: parent.width - 16; height: parent.height - 42
                            hwnd: wcard.modelData.hwnd
                            visible: preview.visible
                        }
                        MouseArea {
                            id: wMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            onClicked: (e) => {
                                if (e.button === Qt.MiddleButton) taskbar.close(wcard.modelData.hwnd)
                                else { preview.hide(); taskbar.focus(wcard.modelData.hwnd) }
                            }
                        }
                        RippleButton {
                            anchors.right: parent.right; anchors.rightMargin: 4
                            y: 4
                            implicitWidth: 26; implicitHeight: 26; buttonRadius: 13
                            colBackgroundHover: Appearance.colors.colErrorContainer
                            tooltip: "창 닫기"
                            onClicked: taskbar.close(wcard.modelData.hwnd)
                            MaterialSymbol { anchors.centerIn: parent; text: "close"; iconSize: 16; color: Appearance.colors.colOnLayer1 }
                        }
                    }
                }
            }
        }
    }
}

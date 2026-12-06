// end4 SessionScreen 의 YASB 이식본: 화면 전체를 덮는 전원 메뉴. GPL-3.0
// 사이드바의 전원 버튼이나 단축키(기본 Ctrl+Alt+End)로 연다.
// 방향키로 고르고 Enter, Esc 나 빈 곳을 누르면 닫힌다.
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property string hotkey: "ctrl+alt+end"
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0

    PowerSession { id: session }
    Process { id: runner; shell: true }

    readonly property var actions: {
        const list = [
            { i: "lock", t: "잠금", a: "lock" },
            { i: "dark_mode", t: "절전", a: "sleep" },
            { i: "bedtime", t: "화면 보호기", a: "fakesleep" },
            { i: "logout", t: "로그아웃", a: "signout" },
            { i: "browse_activity", t: "작업 관리자", a: "taskmgr" }
        ]
        list.push({ i: "power_settings_new", t: "시스템 종료", a: "shutdown" })
        list.push({ i: "restart_alt", t: "다시 시작", a: "restart" })
        return list
    }
    property int current: -1
    readonly property int columns: 4

    Instantiator {
        model: root.primary && root.settings.hotkey !== "" ? 1 : 0
        delegate: Hotkey {
            keys: root.settings.hotkey
            onActivated: root.open()
        }
    }
    Connections {
        target: GlobalStates
        function onSessionRequested(screenName) {
            if (screenName === "" ? root.primary : screenName === root.bar.screenName) root.open()
        }
    }

    function open() {
        const s = root.Screen
        win.x = s.virtualX; win.y = s.virtualY
        win.width = s.width; win.height = s.height
        current = -1
        win.visible = true
        win.shown = true
        win.requestActivate()
        keys.forceActiveFocus()
    }
    function close() {
        win.shown = false
        closeTimer.restart()
    }
    function run(a) {
        close()
        if (a === "taskmgr") { runner.command = "taskmgr"; runner.run() }
        // 메뉴가 닫히는 애니메이션이 끝난 뒤 대기 화면을 띄운다
        else if (a === "fakesleep") fakeTimer.restart()
        else session.run(a)
    }
    Timer { id: fakeTimer; interval: 350; onTriggered: GlobalStates.idleLockNowRequested() }
    Timer { id: closeTimer; interval: 220; onTriggered: if (!win.shown) win.visible = false }

    Window {
        id: win
        property bool shown: false
        visible: false
        transientParent: null
        title: "end4 Session"
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
        onActiveChanged: if (!active && shown) root.close()

        Rectangle {
            anchors.fill: parent
            color: ColorUtils.transparentize(Appearance.m3colors.m3background, Appearance.m3colors.darkmode ? 0.05 : 0.12)
            opacity: win.shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
            MouseArea { anchors.fill: parent; onClicked: root.close() }
        }

        Item {
            id: keys
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: root.close()
            Keys.onPressed: (e) => {
                const n = root.actions.length
                let c = root.current < 0 ? 0 : root.current
                if (e.key === Qt.Key_Right) c = (c + 1) % n
                else if (e.key === Qt.Key_Left) c = (c - 1 + n) % n
                else if (e.key === Qt.Key_Down) c = Math.min(n - 1, c + root.columns)
                else if (e.key === Qt.Key_Up) c = Math.max(0, c - root.columns)
                else if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && root.current >= 0) { root.run(root.actions[root.current].a); e.accepted = true; return }
                else return
                root.current = c
                e.accepted = true
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 15
            opacity: win.shown ? 1 : 0
            scale: win.shown ? 1 : 0.94
            Behavior on opacity { NumberAnimation { duration: 200 } }
            Behavior on scale { NumberAnimation { duration: Appearance.animation.elementMoveEnter.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve } }

            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "세션"
                    font.pixelSize: Appearance.font.pixelSize.title + 8
                    font.weight: Font.DemiBold
                    color: Appearance.colors.colOnLayer0
                }
                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    horizontalAlignment: Text.AlignHCenter
                    text: "방향키로 고르고 Enter\nEsc 나 빈 곳을 누르면 취소"
                    font.pixelSize: Appearance.font.pixelSize.normal
                    color: Appearance.colors.colSubtext
                }
            }
            Grid {
                anchors.horizontalCenter: parent.horizontalCenter
                columns: root.columns
                spacing: 15
                Repeater {
                    model: root.actions
                    delegate: SessionButton {
                        id: sb
                        required property var modelData
                        required property int index
                        icon: modelData.i
                        label: modelData.t
                        selected: root.current === index
                        onHoveredChanged: if (hovered) root.current = index
                        onClicked: root.run(modelData.a)
                    }
                }
            }
            // 고른 버튼 이름
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: subtitle.implicitWidth + 24
                height: subtitle.implicitHeight + 12
                radius: Appearance.rounding.normal
                color: Appearance.colors.colTooltip
                opacity: root.current >= 0 ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 150 } }
                StyledText {
                    id: subtitle
                    anchors.centerIn: parent
                    text: root.current >= 0 ? root.actions[root.current].t : ""
                    color: Appearance.colors.colOnTooltip
                }
            }
        }
    }
}

// end4 Workspaces: 창이 있는 칸은 이어진 알약 배경, 지금 칸은 primary 색 표시가 늘어났다 줄며 미끄러진다. GPL-3.0
// 누르면 allws.exe 로 모든 모니터를 그 번호로 바꾼다 (Astur workspace_mode = per_monitor 기준).
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        // 칸 수. 설정 앱(Config.store.workspacesShown)을 따른다
        property int shown: Config.store.workspacesShown
        property real buttonWidth: 26
        // 연결 전환 도우미. 비우면 이 모니터만 바꾼다
        property string allwsPath: "%APPDATA%\\Astur\\allws.exe"
        property string offlineLabel: "Astur 꺼짐"
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    readonly property real bw: settings.buttonWidth
    readonly property int count: settings.shown

    GlazewmWorkspaceList {
        id: wsList
        screenName: root.bar.screenName
        monitorExclusive: true
    }
    Process { id: runner; shell: true }

    function numberOf(ws) {
        const m = String(ws.displayName || ws.name).match(/(\d+)\s*$/)
        return m ? parseInt(m[1]) : -1
    }
    // 번호 -> 작업공간 정보
    readonly property var byNumber: {
        const map = {}
        for (const ws of wsList.workspaces) {
            const n = numberOf(ws)
            if (n > 0) map[n] = ws
        }
        return map
    }
    readonly property int activeNumber: {
        let shown = -1
        for (const k in byNumber) {
            const ws = byNumber[k]
            if (ws.focused) return parseInt(k)
            if (ws.displayed) shown = parseInt(k)
        }
        return shown
    }
    function occupied(n) { return !!byNumber[n] && byNumber[n].windowCount > 0 }

    function activate(n) {
        if (settings.allwsPath !== "") {
            runner.command = settings.allwsPath + ' ' + n
            runner.run()
        } else if (byNumber[n]) {
            wsList.activateWorkspace(byNumber[n].name)
        }
    }

    implicitWidth: group.implicitWidth
    implicitHeight: group.implicitHeight

    BarGroup {
        id: group
        padding: 4
        spacing: 0

        Item {
            width: wsList.connected ? root.bw * root.count : offline.implicitWidth + 12
            height: root.bw

            StyledText {
                id: offline
                anchors.centerIn: parent
                visible: !wsList.connected
                text: root.settings.offlineLabel
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.smaller
            }

            // 1) 창이 있는 칸: 이웃과 이어지는 배경
            Repeater {
                model: wsList.connected ? root.count : 0
                delegate: Rectangle {
                    required property int index
                    readonly property int n: index + 1
                    readonly property bool occ: root.occupied(n)
                    readonly property bool prevOcc: n > 1 && root.occupied(n - 1)
                    readonly property bool nextOcc: n < root.count && root.occupied(n + 1)
                    x: index * root.bw
                    width: root.bw
                    height: root.bw
                    color: Appearance.colors.colSecondaryContainer
                    opacity: occ ? 1 : 0
                    topLeftRadius: prevOcc ? 0 : root.bw / 2
                    bottomLeftRadius: prevOcc ? 0 : root.bw / 2
                    topRightRadius: nextOcc ? 0 : root.bw / 2
                    bottomRightRadius: nextOcc ? 0 : root.bw / 2
                    Behavior on opacity { NumberAnimation { duration: Appearance.animation.elementMoveFast.duration } }
                    Behavior on topLeftRadius { NumberAnimation { duration: 200 } }
                    Behavior on bottomLeftRadius { NumberAnimation { duration: 200 } }
                    Behavior on topRightRadius { NumberAnimation { duration: 200 } }
                    Behavior on bottomRightRadius { NumberAnimation { duration: 200 } }
                }
            }

            // 2) 지금 칸 표시: 앞쪽 끝은 빠르게, 뒤쪽 끝은 늦게 따라와 늘어났다 줄어든다 (end4 AnimatedTabIndexPair)
            Rectangle {
                id: indicator
                visible: wsList.connected && root.activeNumber > 0
                property real idx1: Math.max(0, root.activeNumber - 1)
                property real idx2: Math.max(0, root.activeNumber - 1)
                Behavior on idx1 { NumberAnimation { duration: 180; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animationCurves.expressiveEffects } }
                Behavior on idx2 { NumberAnimation { duration: 450; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animationCurves.expressiveDefaultSpatial } }
                readonly property real margin: 2
                x: Math.min(idx1, idx2) * root.bw + margin
                y: margin
                width: Math.abs(idx1 - idx2) * root.bw + root.bw - margin * 2
                height: root.bw - margin * 2
                radius: height / 2
                color: Appearance.colors.colPrimary
            }

            // 3) 번호
            Repeater {
                model: wsList.connected ? root.count : 0
                delegate: Item {
                    required property int index
                    readonly property int n: index + 1
                    readonly property bool active: n === root.activeNumber
                    x: index * root.bw
                    width: root.bw
                    height: root.bw
                    StyledText {
                        anchors.centerIn: parent
                        text: parent.n
                        font.pixelSize: Appearance.font.pixelSize.small - (parent.n >= 10 ? 2 : 0)
                        font.features: { "tnum": 1 }
                        color: parent.active ? Appearance.colors.colOnPrimary
                             : root.occupied(parent.n) ? Appearance.colors.colOnSecondaryContainer
                             : Appearance.colors.colOnLayer1Inactive
                        Behavior on color { ColorAnimation { duration: Appearance.animation.elementMoveFast.duration } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activate(parent.n)
                    }
                }
            }

            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: (e) => {
                    const cur = root.activeNumber > 0 ? root.activeNumber : 1
                    const next = e.angleDelta.y < 0 ? Math.min(root.count, cur + 1) : Math.max(1, cur - 1)
                    if (next !== cur) root.activate(next)
                }
            }
        }
    }
}

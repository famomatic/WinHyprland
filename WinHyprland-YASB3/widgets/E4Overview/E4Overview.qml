// end4 Overview 의 YASB 이식본: 워크스페이스 한눈에 보기 + 검색(앱, 계산기, 웹 검색 등 YASB Quick Launch). GPL-3.0
// 바 맨 왼쪽 버튼 오른쪽 클릭이나 단축키(기본 Ctrl+Alt+W)로 연다.
//   - 아무것도 안 치면 워크스페이스 칸들이 보인다. 칸을 누르면 모든 모니터가 그 번호로, 창 미리보기를 누르면 그 창으로
//   - 글자를 치면 검색 결과. 위아래 화살표로 고르고 Enter. Esc 나 빈 곳을 누르면 닫힌다
import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property string hotkey: "ctrl+alt+w"
        property string allwsPath: "%APPDATA%\\Astur\\allws.exe"
        property int rows: 2
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0

    GlazewmWorkspaceList {
        id: wsList
        screenName: root.bar.screenName
        monitorExclusive: true
        appIcons: ({ enabledPopulated: true, enabledActive: true, enabledFocused: true, maxIcons: 0 })
    }
    TaskbarApps { id: taskbar }
    Process { id: runner; shell: true }
    QuickLaunchSearch {
        id: search
        maxResults: 40
        onCloseRequested: root.close()
        onQueryRequested: (text) => { field.text = text; field.cursorPosition = text.length }
    }

    readonly property int count: Config.store.workspacesShown
    function numberOf(ws) { const m = String(ws.displayName || ws.name).match(/(\d+)\s*$/); return m ? parseInt(m[1]) : -1 }
    readonly property var byNumber: {
        const map = {}
        for (const ws of wsList.workspaces) { const n = numberOf(ws); if (n > 0) map[n] = ws }
        return map
    }

    Instantiator {
        model: root.primary && root.settings.hotkey !== "" ? 1 : 0
        delegate: Hotkey { keys: root.settings.hotkey; onActivated: root.toggle() }
    }
    Connections {
        target: GlobalStates
        function onOverviewRequested(screenName) { if (screenName === root.bar.screenName) root.toggle() }
    }

    property int selected: 0
    function toggle() { if (win.shown) close(); else open() }
    function open() {
        const s = root.Screen
        win.x = s.virtualX; win.y = s.virtualY; win.width = s.width; win.height = s.height
        field.text = ""
        selected = 0
        win.visible = true
        win.shown = true
        search.activate(win)
        field.forceActiveFocus()
    }
    function close() {
        if (!win.shown) return
        win.shown = false
        search.deactivate()
        closeTimer.restart()
    }
    Timer { id: closeTimer; interval: 220; onTriggered: if (!win.shown) win.visible = false }
    function goWorkspace(n, hwnd) {
        close()
        runner.command = root.settings.allwsPath + " " + n
        runner.run()
        if (hwnd) { focusTimer.hwnd = hwnd; focusTimer.restart() }
    }
    Timer { id: focusTimer; property int hwnd: 0; interval: 300; onTriggered: taskbar.focus(hwnd) }

    Window {
        id: win
        property bool shown: false
        visible: false
        transientParent: null
        title: "end4 Overview"
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
        onActiveChanged: if (!active && shown) root.close()

        Rectangle {
            anchors.fill: parent
            color: Appearance.colors.colScrim
            opacity: win.shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
            MouseArea { anchors.fill: parent; onClicked: root.close() }
        }

        Column {
            id: content
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(win.height * 0.08)
            spacing: 18
            opacity: win.shown ? 1 : 0
            scale: win.shown ? 1 : 0.96
            Behavior on opacity { NumberAnimation { duration: 200 } }
            Behavior on scale { NumberAnimation { duration: Appearance.animation.elementMoveEnter.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve } }

            // ---------------------------------------- 검색창
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 560; height: 52
                radius: 26
                color: Appearance.colors.colLayer0Base
                border.width: 1
                border.color: Appearance.colors.colLayer0Border
                MaterialSymbol { x: 18; anchors.verticalCenter: parent.verticalCenter; text: "search"; iconSize: 24; color: Appearance.colors.colOnLayer0 }
                TextField {
                    id: field
                    x: 52; width: parent.width - 70
                    anchors.verticalCenter: parent.verticalCenter
                    placeholderText: "검색: 앱, 파일, 계산, 웹..."
                    placeholderTextColor: Appearance.colors.colSubtext
                    color: Appearance.colors.colOnLayer0
                    font.family: Appearance.font.family.main
                    font.pixelSize: Appearance.font.pixelSize.large
                    background: null
                    onTextChanged: { root.selected = 0; if (text !== "") search.search(text) }
                    Keys.onEscapePressed: root.close()
                    Keys.onDownPressed: root.selected = Math.min(root.selected + 1, Math.max(0, results.count - 1))
                    Keys.onUpPressed: root.selected = Math.max(0, root.selected - 1)
                    onAccepted: { if (text !== "" && results.count > 0) search.execute(root.selected) }
                }
            }

            // ---------------------------------------- 검색 결과
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: field.text !== ""
                width: 560
                height: visible ? 460 : 0
                radius: Appearance.rounding.large
                color: Appearance.colors.colLayer0Base
                border.width: 1
                border.color: Appearance.colors.colLayer0Border
                ListView {
                    id: results
                    anchors.fill: parent
                    anchors.margins: 8
                    clip: true
                    model: search.results
                    currentIndex: root.selected
                    highlightMoveDuration: 120
                    highlight: Rectangle { radius: Appearance.rounding.small; color: Appearance.colors.colSecondaryContainer }
                    delegate: Item {
                        id: row
                        required property int index
                        required property string title
                        required property string description
                        required property string icon
                        required property string iconText
                        required property bool separator
                        width: results.width
                        height: separator ? 28 : 52
                        StyledText {
                            visible: row.separator
                            x: 12; anchors.verticalCenter: parent.verticalCenter
                            text: row.title
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            font.weight: Font.DemiBold
                            color: Appearance.colors.colSubtext
                        }
                        Item {
                            visible: !row.separator
                            anchors.fill: parent
                            Image { id: rIcon; x: 12; anchors.verticalCenter: parent.verticalCenter; width: 30; height: 30; sourceSize: Qt.size(60, 60); source: row.icon; visible: row.icon !== "" }
                            StyledText { x: 12; width: 30; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment: Text.AlignHCenter; visible: row.icon === ""; text: row.iconText; font.pixelSize: 22; color: Appearance.colors.colOnLayer0 }
                            Column {
                                x: 54; width: parent.width - 66
                                anchors.verticalCenter: parent.verticalCenter
                                StyledText { width: parent.width; elide: Text.ElideRight; text: row.title; color: Appearance.colors.colOnLayer0 }
                                StyledText { width: parent.width; elide: Text.ElideRight; visible: text !== ""; text: row.description; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: root.selected = row.index
                                onClicked: search.execute(row.index)
                            }
                        }
                    }
                }
                StyledText {
                    anchors.centerIn: parent
                    visible: results.count === 0
                    text: search.loading ? "찾는 중..." : "결과 없음"
                    color: Appearance.colors.colSubtext
                }
            }

            // ---------------------------------------- 워크스페이스
            Grid {
                id: grid
                visible: field.text === ""
                anchors.horizontalCenter: parent.horizontalCenter
                columns: Math.ceil(root.count / root.settings.rows)
                spacing: 12
                readonly property real tileW: Math.min(260, (win.width * 0.9 - spacing * (columns - 1)) / columns)
                readonly property real tileH: tileW * win.height / Math.max(1, win.width)
                Repeater {
                    model: root.count
                    delegate: Rectangle {
                        id: tile
                        required property int index
                        readonly property int n: index + 1
                        readonly property var ws: root.byNumber[n] || null
                        readonly property var wins: ws && ws.icons ? ws.icons : []
                        readonly property bool active: ws ? (ws.focused || ws.displayed) : false
                        width: grid.tileW
                        height: grid.tileH
                        radius: Appearance.rounding.normal
                        color: tileMouse.containsMouse ? Appearance.colors.colLayer1Hover : Appearance.colors.colLayer0Base
                        border.width: active ? 2 : 1
                        border.color: active ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border
                        clip: true
                        MouseArea { id: tileMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.goWorkspace(tile.n, 0) }
                        StyledText {
                            anchors.centerIn: parent
                            visible: tile.wins.length === 0
                            text: tile.n
                            font.pixelSize: Math.round(grid.tileH * 0.35)
                            font.weight: Font.DemiBold
                            color: Appearance.colors.colOutlineVariant
                        }
                        // 창 미리보기
                        Flow {
                            x: 8; y: 8
                            width: parent.width - 16
                            height: parent.height - 16
                            spacing: 6
                            readonly property int per: Math.max(1, Math.ceil(Math.sqrt(tile.wins.length)))
                            readonly property real cellW: (width - spacing * (per - 1)) / per
                            readonly property real cellH: (height - spacing * (Math.ceil(tile.wins.length / per) - 1)) / Math.max(1, Math.ceil(tile.wins.length / per))
                            Repeater {
                                model: tile.wins
                                delegate: Rectangle {
                                    id: wcell
                                    required property var modelData
                                    width: parent.cellW
                                    height: parent.cellH
                                    radius: Appearance.rounding.verysmall
                                    color: Appearance.colors.colLayer2
                                    clip: true
                                    WindowThumbnail {
                                        id: thumb
                                        anchors.fill: parent
                                        anchors.margins: 2
                                        hwnd: wcell.modelData.hwnd
                                        visible: win.shown
                                    }
                                    Image {
                                        anchors.centerIn: parent
                                        width: Math.min(32, parent.width * 0.5); height: width
                                        sourceSize: Qt.size(64, 64)
                                        source: wcell.modelData.source || ""
                                        opacity: thumb.sourceWidth > 0 ? 0.0 : 1
                                    }
                                    Image {
                                        anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 4
                                        width: 18; height: 18
                                        sourceSize: Qt.size(36, 36)
                                        source: wcell.modelData.source || ""
                                        visible: thumb.sourceWidth > 0
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.goWorkspace(tile.n, wcell.modelData.hwnd)
                                        ToolTip.visible: containsMouse
                                        ToolTip.text: wcell.modelData.title
                                        ToolTip.delay: 400
                                    }
                                }
                            }
                        }
                        Rectangle {
                            anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 6
                            width: 22; height: 22; radius: 11
                            visible: tile.wins.length > 0
                            color: tile.active ? Appearance.colors.colPrimary : Appearance.colors.colSecondaryContainer
                            StyledText { anchors.centerIn: parent; text: tile.n; font.pixelSize: 12; font.weight: Font.DemiBold
                                color: tile.active ? Appearance.colors.colOnPrimary : Appearance.colors.colOnSecondaryContainer }
                        }
                    }
                }
            }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: field.text === "" && !wsList.connected
                text: "Astur 에 연결되지 않아 워크스페이스를 볼 수 없어요"
                color: Appearance.colors.colOnLayer0
            }
        }
    }
}

// end4 Overlay 의 YASB 이식본: 게임 바처럼 화면 위에 띄우는 위젯 모음 + 조준점. GPL-3.0
// 단축키(기본 Ctrl+Alt+G)로 켜고 끈다. 패널은 끌어서 옮기면 위치가 저장된다.
//   패널: 시계, 시스템 사용량, 미디어, 메모, 조준점 설정 (녹화는 Windows 게임 바 Win+Alt+R)
// 조준점은 오버레이를 닫아도 화면 가운데에 남는다 (마우스는 통과).
//   ※ 안티치트가 있는 게임(발로란트 등)에서는 조준점 같은 겹침 프로그램을 쓰지 않는다. 기본은 꺼짐.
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
        property string hotkey: "ctrl+alt+g"
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0

    Instantiator {
        model: root.primary && root.settings.hotkey !== "" ? 1 : 0
        delegate: Hotkey { keys: root.settings.hotkey; onActivated: root.toggle() }
    }

    // 오버레이가 닫혀 있는 동안은 드물게만 읽는다 (모니터마다 하나씩 계속 도는 것을 막는다)
    CpuMonitor { id: cpu; updateInterval: win.shown ? 1500 : 15000 }
    MemoryMonitor { id: mem; updateInterval: win.shown ? 2000 : 15000 }
    GpuMonitor { id: gpu; updateInterval: win.shown ? 1500 : 15000 }
    NowPlaying { id: nowPlaying; positionInterval: win.shown ? 1000 : 10000 }

    readonly property var saved: { try { return JSON.parse(Config.store.overlayJson) } catch (e) { return ({}) } }
    function posOf(key, dx, dy) { return saved[key] || { x: dx, y: dy } }
    function savePos(key, x, y) { const s = Object.assign({}, saved); s[key] = { x: Math.round(x), y: Math.round(y) }; Config.store.overlayJson = JSON.stringify(s) }

    property date now: new Date()
    Timer { interval: 1000; running: win.shown; repeat: true; onTriggered: root.now = new Date() }

    function toggle() {
        if (win.shown) { win.shown = false; closeTimer.restart(); return }
        const s = root.Screen
        win.x = s.virtualX; win.y = s.virtualY; win.width = s.width; win.height = s.height
        root.now = new Date()
        win.visible = true
        win.shown = true
        win.requestActivate()
    }
    Timer { id: closeTimer; interval: 220; onTriggered: if (!win.shown) win.visible = false }

    // ---------------------------------------------------------------- 조준점 (마우스 통과)
    Window {
        id: cross
        visible: root.primary && Config.store.crosshair
        transientParent: null
        title: "end4 Crosshair"
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
            | Qt.WindowDoesNotAcceptFocus | Qt.WindowTransparentForInput
        readonly property int span: (Config.store.crosshairSize + Config.store.crosshairGap) * 2 + 4
        width: span; height: span
        x: root.Screen.virtualX + Math.round((root.Screen.width - span) / 2)
        y: root.Screen.virtualY + Math.round((root.Screen.height - span) / 2)
        Item {
            anchors.fill: parent
            readonly property int t: Config.store.crosshairThickness
            readonly property int l: Config.store.crosshairSize
            readonly property int g: Config.store.crosshairGap
            readonly property color c: Config.store.crosshairColor
            readonly property real cx: width / 2
            Rectangle { x: parent.cx - parent.g - parent.l; y: parent.cx - parent.t / 2; width: parent.l; height: parent.t; color: parent.c }
            Rectangle { x: parent.cx + parent.g; y: parent.cx - parent.t / 2; width: parent.l; height: parent.t; color: parent.c }
            Rectangle { x: parent.cx - parent.t / 2; y: parent.cx - parent.g - parent.l; width: parent.t; height: parent.l; color: parent.c }
            Rectangle { x: parent.cx - parent.t / 2; y: parent.cx + parent.g; width: parent.t; height: parent.l; color: parent.c }
            Rectangle { visible: Config.store.crosshairDot; x: parent.cx - parent.t / 2; y: parent.cx - parent.t / 2; width: parent.t; height: parent.t; color: parent.c }
        }
    }

    // ---------------------------------------------------------------- 오버레이
    component Panel: Rectangle {
        id: panel
        property string key
        property string title
        property string icon
        property real defX: 100
        property real defY: 100
        default property alias content: body.data
        width: Math.max(220, body.childrenRect.width + 28)
        height: body.childrenRect.height + 58
        radius: Appearance.rounding.normal
        color: Appearance.colors.colLayer0Base
        border.width: 1
        border.color: Appearance.colors.colLayer0Border
        signal moved(real x, real y)
        Rectangle {
            id: head
            width: parent.width; height: 36
            color: "transparent"
            Row {
                x: 12; anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: panel.icon; fill: 1; iconSize: 18; color: Appearance.colors.colPrimary }
                StyledText { anchors.verticalCenter: parent.verticalCenter; text: panel.title; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
            }
            MaterialSymbol { anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter; text: "drag_indicator"; iconSize: 18; color: Appearance.colors.colSubtext }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.SizeAllCursor
                drag.target: panel
                onReleased: panel.moved(panel.x, panel.y)
            }
        }
        Item { id: body; x: 14; y: 44; width: childrenRect.width; height: childrenRect.height }
    }

    Window {
        id: win
        property bool shown: false
        visible: false
        transientParent: null
        title: "end4 Overlay"
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint

        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: root.toggle()
            opacity: win.shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }

            Rectangle {
                anchors.fill: parent
                color: ColorUtils.transparentize("#000000", 0.6)
                MouseArea { anchors.fill: parent; onClicked: root.toggle() }
            }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 24
                text: "오버레이 • 패널 머리를 끌어 옮기기 • Esc 나 빈 곳을 누르면 닫힘 • 녹화는 Win+Alt+R (Windows 게임 바)"
                color: "#ffffff"
                opacity: 0.8
            }

            Panel {
                key: "clock"; title: "시계"; icon: "schedule"
                x: root.posOf("clock", 60, 80).x; y: root.posOf("clock", 60, 80).y
                onMoved: (x, y) => root.savePos("clock", x, y)
                Column {
                    StyledText { text: Qt.formatTime(root.now, "HH:mm:ss"); font.pixelSize: 44; font.weight: Font.Bold; font.features: { "tnum": 1 }; color: Appearance.colors.colPrimary }
                    StyledText { text: root.now.toLocaleDateString(Qt.locale("ko_KR"), "M월 d일 dddd"); color: Appearance.colors.colOnLayer0 }
                }
            }
            Panel {
                key: "resources"; title: "시스템"; icon: "memory"
                x: root.posOf("resources", 60, 260).x; y: root.posOf("resources", 60, 260).y
                onMoved: (x, y) => root.savePos("resources", x, y)
                Row {
                    spacing: 18
                    Repeater {
                        model: [
                            { t: "CPU", v: (cpu.data && cpu.data.percent) ? cpu.data.percent.total : 0 },
                            { t: "RAM", v: (mem.data && mem.data.virtual) ? mem.data.virtual.percent : 0 },
                            { t: "GPU", v: gpu.available && gpu.data ? (gpu.data.utilization || 0) : -1 }
                        ].filter(x => x.v >= 0)
                        delegate: Column {
                            id: rc
                            required property var modelData
                            spacing: 4
                            CircularProgress {
                                anchors.horizontalCenter: parent.horizontalCenter
                                implicitSize: 58; lineWidth: 6
                                value: rc.modelData.v / 100
                                colPrimary: rc.modelData.v >= 80 ? Appearance.colors.colError : Appearance.colors.colPrimary
                                colSecondary: Appearance.colors.colSecondaryContainer
                                StyledText { anchors.centerIn: parent; text: Math.round(rc.modelData.v); font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
                            }
                            StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: rc.modelData.t; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
                        }
                    }
                    Column {
                        visible: gpu.available && gpu.data && gpu.data.temp > 0
                        anchors.verticalCenter: parent.verticalCenter
                        StyledText { text: gpu.data ? gpu.data.temp + "°C" : ""; font.pixelSize: Appearance.font.pixelSize.huge; color: Appearance.colors.colOnLayer0 }
                        StyledText { text: "GPU 온도"; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
                    }
                }
            }
            Panel {
                key: "media"; title: "미디어"; icon: "music_note"
                visible: nowPlaying.available && nowPlaying.title !== ""
                x: root.posOf("media", 60, 440).x; y: root.posOf("media", 60, 440).y
                onMoved: (x, y) => root.savePos("media", x, y)
                MediaCard { width: 380; player: nowPlaying }
            }
            Panel {
                key: "notes"; title: "메모 (바탕화면 메모와 같음)"; icon: "sticky_note_2"
                x: root.posOf("notes", win.width - 400, 80).x; y: root.posOf("notes", win.width - 400, 80).y
                onMoved: (x, y) => root.savePos("notes", x, y)
                Rectangle {
                    width: 320; height: 220
                    radius: Appearance.rounding.small
                    color: Appearance.colors.colLayer1
                    ScrollView {
                        anchors.fill: parent; anchors.margins: 8
                        TextArea {
                            id: notes
                            text: Config.store.desktopNotesText
                            wrapMode: TextEdit.Wrap
                            color: Appearance.colors.colOnLayer1
                            font.family: Appearance.font.family.main
                            background: null
                            onTextChanged: notesSave.restart()
                        }
                    }
                    Timer { id: notesSave; interval: 800; onTriggered: Config.store.desktopNotesText = notes.text }
                }
            }
            Panel {
                key: "crosshair"; title: "조준점"; icon: "gps_fixed"
                x: root.posOf("crosshair", win.width - 400, 380).x; y: root.posOf("crosshair", win.width - 400, 380).y
                onMoved: (x, y) => root.savePos("crosshair", x, y)
                Column {
                    spacing: 8
                    width: 300
                    Row {
                        spacing: 10
                        StyledSwitch { checked: Config.store.crosshair; onToggled: Config.store.crosshair = !Config.store.crosshair }
                        StyledText { anchors.verticalCenter: parent.verticalCenter; text: "화면 가운데 조준점"; color: Appearance.colors.colOnLayer0 }
                    }
                    StyledText { width: parent.width; wrapMode: Text.Wrap; text: "안티치트가 있는 게임(발로란트 등)에서는 쓰지 마세요."; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colError }
                    Row {
                        spacing: 6
                        Repeater {
                            model: ["#00ff88", "#ffffff", "#ff4d4d", "#ffd400", "#00d0ff", "#ff5cf0"]
                            delegate: Rectangle {
                                required property string modelData
                                width: 24; height: 24; radius: 12; color: modelData
                                border.width: Config.store.crosshairColor === modelData ? 3 : 1
                                border.color: Appearance.colors.colOnLayer0
                                MouseArea { anchors.fill: parent; onClicked: Config.store.crosshairColor = parent.modelData }
                            }
                        }
                    }
                    Repeater {
                        model: [{ k: "crosshairSize", t: "길이", from: 2, to: 30 }, { k: "crosshairGap", t: "간격", from: 0, to: 20 }, { k: "crosshairThickness", t: "두께", from: 1, to: 8 }]
                        delegate: Row {
                            id: cr
                            required property var modelData
                            spacing: 8
                            StyledText { width: 40; anchors.verticalCenter: parent.verticalCenter; text: cr.modelData.t; color: Appearance.colors.colOnLayer0 }
                            StyledSlider {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 200; trackHeight: 10; showPercent: false
                                value: (Config.store[cr.modelData.k] - cr.modelData.from) / (cr.modelData.to - cr.modelData.from)
                                onMoved: (v) => Config.store[cr.modelData.k] = Math.round(cr.modelData.from + v * (cr.modelData.to - cr.modelData.from))
                            }
                            StyledText { anchors.verticalCenter: parent.verticalCenter; text: Config.store[cr.modelData.k]; color: Appearance.colors.colOnLayer0 }
                        }
                    }
                    Row {
                        spacing: 10
                        StyledSwitch { checked: Config.store.crosshairDot; onToggled: Config.store.crosshairDot = !Config.store.crosshairDot }
                        StyledText { anchors.verticalCenter: parent.verticalCenter; text: "가운데 점"; color: Appearance.colors.colOnLayer0 }
                    }
                }
            }
        }
    }
}

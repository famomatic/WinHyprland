// end4 Lock 화면을 흉내 낸 "가짜 대기 잠금 화면". GPL-3.0
// 일정 시간(idleLockMinutes) 입력이 없으면 모든 모니터에 end4 잠금 화면을 띄운다.
// 키보드나 마우스를 건드리면 곧바로 진짜 Windows 잠금(Win+L 과 같음)으로 넘기고 사라진다.
//   - 진짜 잠금이 아니므로 알림 내용은 보여 주지 않는다. Windows 자동 잠금 설정은 그대로 두는 것을 권한다
//   - 바가 숨어 있을 때(전체 화면 게임·영상), 음악·영상 재생 중(idleLockSkipMedia)에는 띄우지 않는다
//   - 입력 감지는 helpers\idlewatch.exe 가 한다 (%APPDATA%\Astur\idlewatch.exe 로 빌드). 없으면 이 기능은 쉰다
import QtQuick
import QtQuick.Effects
import QtCore
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property string helperPath: Environment.value("APPDATA") + "\\Astur\\idlewatch.exe"
        // 띄운 직후 이 시간 동안은 입력을 무시한다 (띄우는 순간의 마우스 흔들림 등)
        property int graceMs: 1500
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0
    readonly property bool barShown: root.Window.window ? root.Window.window.visible : false

    PowerSession { id: session }
    NowPlaying { id: nowPlaying; positionInterval: 5000 }

    // ---------------------------------------------------------------- 입력 감시 (주 모니터 하나만)
    property real idleMs: 0
    property real lastIdleMs: 0
    property bool helperOk: false
    property bool shownByMe: false      // 주 모니터가 띄운 상태
    property bool previewing: false
    property real shownAt: 0
    property bool sessionLocked: false

    Process {
        id: watcher
        command: root.primary && Config.store.idleLock && FileStore.exists(root.settings.helperPath) ? [root.settings.helperPath, "1000"] : ""
        shell: false
        format: "lines"
        // run() 은 끝날 때까지 줄마다 received 를 보낸다 (start() 는 출력을 주지 않는다)
        Component.onCompleted: Qt.callLater(root.startWatcher)
        onFinished: if (Config.store.idleLock) restartTimer.restart()
        onFailed: if (Config.store.idleLock) restartTimer.restart()
        // 한 줄: "입력 없던 밀리초,잠김(0/1)"
        onReceived: (value) => {
            const parts = String(value).split(",")
            const v = parseFloat(parts[0])
            if (isNaN(v)) return
            root.helperOk = true
            root.lastIdleMs = root.idleMs
            root.idleMs = v
            root.sessionLocked = parts[1] === "1"
            root.tick()
        }
    }
    function startWatcher() { if (watcher.command !== "" && !watcher.running) watcher.run() }
    // 설정 앱에서 켜고 끄면 도우미도 켜고 끈다
    Connections {
        target: Config.store
        function onIdleLockChanged() { if (Config.store.idleLock) Qt.callLater(root.startWatcher); else if (watcher.running) watcher.kill() }
    }
    // 도우미가 끝나 버리면 5초 뒤 다시 켠다
    Timer { id: restartTimer; interval: 5000; onTriggered: root.startWatcher() }

    function tick() {
        const limit = Config.store.idleLockMinutes * 60000
        if (sessionLocked) {
            // Windows 가 스스로 잠갔다 (자동 잠금 등): 다시 잠그지 않도록 조용히 닫는다
            if (shownByMe) { shownByMe = false; GlobalStates.idleLockChanged(false, true) }
            return
        }
        if (shownByMe) {
            // 입력이 있었다 = idle 이 줄었다
            if (Date.now() - shownAt > settings.graceMs && idleMs < lastIdleMs) userTouched()
            return
        }
        if (!Config.store.idleLock || idleMs < limit) return
        if (!barShown) return                                   // 전체 화면
        if (Config.store.idleLockSkipMedia && nowPlaying.playing) return
        show(false)
    }
    function show(preview) {
        shownByMe = true
        GlobalStates.idleLockChanged(true, preview)
    }
    function userTouched() {
        const wasPreview = previewing
        shownByMe = false
        if (!wasPreview) session.run("lock")
        GlobalStates.idleLockChanged(false, wasPreview)
    }
    Connections {
        target: GlobalStates
        function onIdleLockPreviewRequested() { if (root.primary) root.show(true) }
        function onIdleLockNowRequested() { if (root.primary && !root.shownByMe) root.show(false) }
        function onIdleLockChanged(shown, preview) {
            root.previewing = shown && preview
            if (shown) root.openOverlay()
            else root.closeOverlay()
        }
        function onIdleLockInput() { if (root.primary && root.shownByMe) root.userTouched() }
    }
    // 미리보기는 idlewatch 가 없어도 클릭으로 닫힌다
    function overlayInput() {
        if (Date.now() - shownAt < settings.graceMs) return
        GlobalStates.idleLockInput()
    }

    // ---------------------------------------------------------------- 화면 (모니터마다)
    property date now: new Date()
    Timer { interval: 1000; running: win.visible; repeat: true; onTriggered: root.now = new Date() }
    function openOverlay() {
        const s = root.Screen
        win.x = s.virtualX; win.y = s.virtualY; win.width = s.width; win.height = s.height
        root.now = new Date()
        win.visible = true
        win.shown = true
        shownAt = Date.now()
    }
    function closeOverlay() {
        win.shown = false
        closeTimer.restart()
    }
    Timer { id: closeTimer; interval: 400; onTriggered: if (!win.shown) win.visible = false }

    Window {
        id: win
        property bool shown: false
        visible: false
        transientParent: null
        title: "end4 Lock"
        color: "black"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
            | Qt.WindowDoesNotAcceptFocus

        Item {
            anchors.fill: parent
            opacity: win.shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }

            // 흐린 배경화면
            Item {
                id: wall
                anchors.fill: parent
                visible: false
                layer.enabled: true; layer.smooth: true
                Image {
                    id: wallImg
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    cache: false
                    asynchronous: true
                    sourceSize.width: 1280
                    source: !win.visible ? "" : Config.store.lockWallpaper !== "" ? "file:///" + String(Config.store.lockWallpaper).replace(/\\/g, "/")
                        : GlobalStates.wallUrl
                }
            }
            MultiEffect {
                anchors.fill: parent
                source: wall
                autoPaddingEnabled: false
                blurEnabled: true; blur: 1; blurMax: 64
                brightness: -0.15
                scale: win.shown ? 1 : 1.06
                Behavior on scale { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
            }
            Rectangle { anchors.fill: parent; color: ColorUtils.transparentize(Appearance.m3colors.m3background, 0.55) }

            // 가운데 모양 배경화면 (end4-pC centeredWallpaper): 잠금 화면에서는 단색 바탕 가운데에 그림을 모양으로 오려 보여 준다
            Rectangle {
                anchors.fill: parent
                visible: Config.store.bgCentered
                color: lockPal.get(Config.store.bgCenteredColor, Appearance.colors.colPrimaryContainer)
                NamedColors { id: lockPal }
                ShapedImage {
                    id: lockShape
                    anchors.centerIn: parent
                    width: Math.min(parent.width, parent.height, Config.store.bgCenteredSize)
                    height: width
                    decodeWidth: 1600
                    shape: Config.store.bgCenteredShape
                    fallback: Appearance.colors.colPrimary
                    source: !win.visible || !Config.store.bgCentered ? ""
                        : Config.store.bgCenteredImage !== "" ? "file:///" + String(Config.store.bgCenteredImage).replace(/\\/g, "/")
                        : GlobalStates.wallUrl
                    // 원본처럼 처음에 살짝 커졌다가 돌아온다
                    scale: win.shown ? 1 : 1.12
                    Behavior on scale { NumberAnimation { duration: 800; easing.type: Easing.OutBack } }
                }
            }

            // 바탕화면 시계 모양을 잠금 화면에도 (원본 styleLocked)
            ClockWidget {
                visible: Config.store.desktopClockStyleLocked !== ""
                style: Config.store.desktopClockStyleLocked
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.18 + (win.shown ? 0 : 30)
                Behavior on y { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
                scale: Math.max(1, win.height / 900)
                transformOrigin: Item.Top
            }
            // 시계
            Column {
                visible: Config.store.desktopClockStyleLocked === ""
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.22 + (win.shown ? 0 : 30)
                Behavior on y { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
                spacing: 0
                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatTime(root.now, Config.store.clock24h ? "HH:mm" : "h:mm")
                    font.family: Appearance.hasFont("Space Grotesk") ? "Space Grotesk" : Appearance.font.family.main
                    font.pixelSize: Math.round(win.height * 0.16)
                    font.weight: Font.Bold
                    font.features: { "tnum": 1 }
                    color: Appearance.colors.colPrimary
                }
                StyledText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.now.toLocaleDateString(Qt.locale("ko_KR"), "M월 d일 dddd")
                    font.pixelSize: Math.round(win.height * 0.03)
                    color: Appearance.colors.colOnLayer0
                }
            }

            // 사용자 + 안내
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: parent.height * 0.12
                spacing: 14
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 84; height: 84; radius: 42
                    color: Appearance.colors.colPrimaryContainer
                    Image { id: avatarImg; anchors.fill: parent; source: session.avatar || ""; visible: false; fillMode: Image.PreserveAspectCrop; layer.enabled: true; layer.smooth: true }
                    MultiEffect { anchors.fill: parent; source: avatarImg; visible: avatarImg.status === Image.Ready; maskEnabled: true; maskSource: avatarMask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
                    Item { id: avatarMask; anchors.fill: parent; visible: false; layer.enabled: true; layer.smooth: true; Rectangle { anchors.fill: parent; radius: 42 } }
                    MaterialSymbol { anchors.centerIn: parent; visible: avatarImg.status !== Image.Ready; text: "person"; fill: 1; iconSize: 44; color: Appearance.colors.colOnPrimaryContainer }
                }
                StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: session.userName || ""; font.pixelSize: Appearance.font.pixelSize.huge; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: hint.implicitWidth + 40
                    height: 44
                    radius: 22
                    color: ColorUtils.transparentize(Appearance.colors.colLayer1Base, 0.25)
                    Row {
                        id: hint
                        anchors.centerIn: parent
                        spacing: 8
                        MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "lock"; fill: 1; iconSize: 20; color: Appearance.colors.colOnLayer1 }
                        StyledText { anchors.verticalCenter: parent.verticalCenter
                            text: root.previewing ? "미리보기: 아무 곳이나 누르면 닫힘" : "아무 키나 누르면 잠금 해제 화면으로"
                            color: Appearance.colors.colOnLayer1 }
                    }
                }
            }

            // 재생 중인 곡
            Rectangle {
                visible: nowPlaying.available && nowPlaying.title !== ""
                anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 40
                width: mediaRow.implicitWidth + 32; height: 56; radius: 28
                color: ColorUtils.transparentize(Appearance.colors.colLayer1Base, 0.25)
                Row {
                    id: mediaRow
                    anchors.centerIn: parent
                    spacing: 10
                    MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: nowPlaying.playing ? "music_note" : "pause"; fill: 1; iconSize: 22; color: Appearance.colors.colPrimary }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        StyledText { text: nowPlaying.title; width: Math.min(implicitWidth, 360); elide: Text.ElideRight; color: Appearance.colors.colOnLayer1 }
                        StyledText { text: nowPlaying.artist; width: Math.min(implicitWidth, 360); elide: Text.ElideRight; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
                    }
                }
            }
        }

        // 아무 곳이나 누르거나 마우스를 움직이면 (idlewatch 가 없어도 동작)
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            property point last: Qt.point(-1, -1)
            onClicked: root.overlayInput()
            onPositionChanged: (e) => {
                if (last.x >= 0 && (Math.abs(e.x - last.x) + Math.abs(e.y - last.y)) > 12) root.overlayInput()
                last = Qt.point(e.x, e.y)
            }
            onEntered: last = Qt.point(-1, -1)
        }
    }
}

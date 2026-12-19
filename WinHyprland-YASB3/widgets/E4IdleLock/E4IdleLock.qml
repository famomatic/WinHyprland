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

    // ---------------------------------------------------------------- Hillview 를 락 화면 바로 아래로 들어 올린다
    // POST /lift/on 은 10초 임대라서 3초마다 갱신한다. YASB 가 멈추면 임대가 끝나 Hillview 창이 저절로 내려간다.
    // 올라왔는지는 /info 의 lifted 로 안다. 안 올라오면(Hillview 없음) 락 화면은 지금처럼 정적 그림을 쓴다.
    readonly property string hvBase: "http://127.0.0.1:" + Config.store.desktopLiveApiPort
    property bool hvWanted: false
    function hvCall(path, cb) {
        const x = new XMLHttpRequest()
        x.onreadystatechange = function () { if (x.readyState === XMLHttpRequest.DONE) cb(x.status, x.responseText) }
        x.open(path === "/info" ? "GET" : "POST", root.hvBase + path)
        if (path !== "/info") x.setRequestHeader("X-Hillview", "1")
        x.send()
    }
    Timer { interval: 3000; repeat: true; running: root.hvWanted; onTriggered: root.hvCall("/lift/on", function () {}) }
    Timer {
        interval: 120; repeat: true; running: root.hvWanted
        onTriggered: root.hvCall("/info", function (st, txt) {
            let ok = false
            if (st === 200) { try { ok = JSON.parse(txt).lifted === true } catch (e) { ok = false } }
            if (root.hvWanted && GlobalStates.hvLifted !== ok) { GlobalStates.hvLifted = ok; console.warn("LOCK hillview lifted=" + ok) }
        })
    }
    function hvStart() { if (!root.primary) return; hvWanted = true; hvCall("/lift/on", function () {}) }
    function hvStop() { if (!root.primary || !hvWanted) return; hvWanted = false; hvCall("/lift/off", function () {}); GlobalStates.hvLifted = false }
    Component.onDestruction: hvStop()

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
    property bool hasKinds: false       // 도우미가 입력 종류(E 줄)를 보내 준다
    property bool sliding: false        // 위로 밀어 올리는 중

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
            // 도우미가 입력 종류를 알려 준다: "V,2" (알림), "E,m|c|k" (마우스 움직임, 클릭, 키)
            if (parts[0] === "V") { root.hasKinds = true; return }
            if (parts[0] === "E") { root.onInput(parts[1] || "k"); return }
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
            // 입력이 오래 없으면 어둡게. 움직임이 있으면 idle 이 줄어 저절로 밝아진다 (onInput 은 바로 밝힌다)
            GlobalStates.idleDim = !sliding && idleMs >= Config.store.idleDimMinutes * 60000
            // 오래된 도우미(입력 종류를 안 보냄)면 예전처럼 idle 이 줄면 잠금으로 넘긴다
            if (!hasKinds && Date.now() - shownAt > settings.graceMs && idleMs < lastIdleMs) onInput("k")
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
    // 클릭이나 키: 화면을 위로 밀어 올린 뒤 진짜 Windows 잠금으로 넘어간다 (미리보기는 그냥 닫힌다)
    function unlockSequence() {
        if (sliding) return
        sliding = true
        GlobalStates.idleDim = false
        GlobalStates.idleLockSlideRequested()
        slideDone.restart()
    }
    Timer {
        id: slideDone
        interval: 520
        onTriggered: {
            const wasPreview = root.previewing
            root.shownByMe = false
            if (!wasPreview) session.run("lock")
            GlobalStates.idleLockChanged(false, wasPreview)
            root.sliding = false
        }
    }
    // 입력 처리. 움직임은 밝기만 되돌리고, 클릭이나 키만 잠금으로 넘어간다
    function onInput(kind) {
        if (!primary || !shownByMe || sliding) return
        if (Date.now() - shownAt < settings.graceMs) return
        GlobalStates.idleDim = false
        if (kind === "c" || kind === "k") unlockSequence()
    }
    Connections {
        target: GlobalStates
        function onIdleLockPreviewRequested() { if (root.primary) root.show(true) }
        function onIdleLockNowRequested() { if (root.primary && !root.shownByMe) root.show(false) }
        function onIdleLockChanged(shown, preview) {
            root.previewing = shown && preview
            if (shown) { root.hvStart(); root.openOverlay() }
            else root.closeOverlay()
        }
        function onIdleLockEvent(kind) { root.onInput(kind) }
    }
    // ---------------------------------------------------------------- 화면 (모니터마다)
    property date now: new Date()
    Timer { interval: 1000; running: win.visible; repeat: true; onTriggered: root.now = new Date() }
    function openOverlay() {
        const s = root.Screen
        win.x = s.virtualX; win.y = s.virtualY; win.width = s.width; win.height = s.height
        root.now = new Date()
        win.sliding = false
        win.slideY = 0
        win.visible = true
        win.shown = true
        GlobalStates.idleDim = false
        shownAt = Date.now()
        console.warn("LOCK open " + s.name + " live=" + GlobalStates.liveOn + " wall=" + (GlobalStates.wallUrl !== ""))
    }
    function closeOverlay() {
        console.warn("LOCK close " + root.Screen.name)
        win.shown = false
        closeTimer.restart()
    }
    Timer { id: closeTimer; interval: 400; onTriggered: if (!win.shown) { win.visible = false; root.hvStop() } }

    Window {
        id: win
        property bool shown: false
        // 클릭·키로 위로 밀어 올릴 때 (Windows/iOS 처럼). 켤 때는 애니메이션 없이 제자리로
        property bool sliding: false
        property real slideY: 0
        Behavior on slideY { enabled: win.sliding; NumberAnimation { duration: 480; easing.type: Easing.InOutCubic } }
        Connections { target: GlobalStates; function onIdleLockSlideRequested() { win.sliding = true; win.slideY = -win.height } }
        visible: false
        transientParent: null
        title: "end4 Lock"
        // 투명: Hillview 가 아래에 올라오면 그대로 비친다. 안 올라올 때는 아래 backdrop(테마 바탕색 + 정적 그림)이 화면을 완전히 덮는다
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
            | Qt.WindowDoesNotAcceptFocus
        // 나중에 뜬 맨 위 창이 위에 오므로, Hillview 가 올라온 뒤 다시 락 화면을 그 위로 올린다
        Connections { target: GlobalStates; function onHvLiftedChanged() { if (GlobalStates.hvLifted && win.visible) win.raise() } }

        Item {
            anchors.fill: parent
            opacity: win.shown ? 1 : 0
            transform: Translate { y: win.slideY }
            Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }

            // 정적 배경 (Hillview 가 안 올라올 때). 올라오면 서서히 투명해져 아래의 Hillview 가 비친다
            Item {
                id: backdrop
                anchors.fill: parent
                opacity: GlobalStates.hvLifted && Config.store.lockWallpaper === "" ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                Rectangle { anchors.fill: parent; color: Appearance.m3colors.m3background }
                // 흐린 배경화면. 효과(MultiEffect)는 쓰지 않는다: 4K 전체 화면 효과를 매 프레임 그리면 iGPU 가 100% 가 된다.
                // 대신 아주 작은 크기(160px)로 읽은 그림을 부드럽게 늘려 흐린 배경을 만든다 (그리는 비용은 그림 한 장 값)
                Image {
                    id: wallImg
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                    cache: false
                    asynchronous: true
                    sourceSize.width: 160
                    scale: win.shown ? 1 : 1.06
                    Behavior on scale { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
                    onStatusChanged: if (win.visible && status !== Image.Loading) console.warn("LOCK wall status=" + status + " " + root.Screen.name)
                    source: !win.visible ? "" : Config.store.lockWallpaper !== "" ? "file:///" + String(Config.store.lockWallpaper).replace(/\\/g, "/")
                        : GlobalStates.wallUrl
                }
                // 동적 배경(Hillview)이 있으면 그 작은 프레임을 정적 그림 대신 쓴다 (E4DesktopWidgets 가 프레임 번호를 올린다)
                LiveImage {
                    anchors.fill: parent
                    visible: GlobalStates.liveOn && Config.store.lockWallpaper === ""
                    // 위젯은 480px 이면 되지만 락 화면은 전체 화면이라 더 큰 프레임을 달라고 한다 (Hillview 의 ?w=, 락이 열려 있는 동안만 그려진다)
                    source: visible && win.visible ? GlobalStates.liveUrl + (GlobalStates.liveBase !== "" ? "&w=1280" : "") : ""
                    sourceWidth: 1280
                }
                Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.15) }
            }
            // 글자가 읽히도록 살짝만 덮는다 (Hillview 가 보일 때는 더 옅게: 빛이 죽지 않게)
            Rectangle { anchors.fill: parent; color: ColorUtils.transparentize(Appearance.m3colors.m3background, GlobalStates.hvLifted && Config.store.lockWallpaper === "" ? 0.82 : 0.55) }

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
                            text: root.previewing ? "미리보기: 클릭하거나 키를 누르면 닫힘" : "클릭하거나 키를 누르면 잠금 해제 화면으로"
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

            // 입력이 오래 없으면 서서히 어두워진다. 마우스를 움직이면 바로 밝아진다 (화면을 어둡게 하는 것일 뿐 모니터 밝기를 바꾸지는 않는다)
            Rectangle {
                anchors.fill: parent
                color: "black"
                opacity: GlobalStates.idleDim ? 0.78 : 0
                Behavior on opacity { NumberAnimation { duration: GlobalStates.idleDim ? 3000 : 200; easing.type: Easing.OutCubic } }
            }
        }

        // 대기 화면 위의 마우스: 움직임은 밝기만 되돌리고, 누르면 위로 밀어 올린다 (idlewatch 가 없어도 동작)
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            property point last: Qt.point(-1, -1)
            onClicked: GlobalStates.idleLockEvent("c")
            onPositionChanged: (e) => {
                if (last.x >= 0 && (Math.abs(e.x - last.x) + Math.abs(e.y - last.y)) > 4) GlobalStates.idleLockEvent("m")
                last = Qt.point(e.x, e.y)
            }
            onEntered: last = Qt.point(-1, -1)
        }
    }
}

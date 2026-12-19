// end4 배경 위젯(background/widgets)의 YASB 이식본: 바탕화면 위 시계, 날씨, 미디어, 시스템 사용량. GPL-3.0
// 각 위젯은 다른 창 뒤(바탕화면 바로 위)에 떠 있다. 끌어서 옮기면 위치가 저장된다.
// 켜고 끄기는 설정 앱 > 독·바탕화면 에서 고른다. 주 모니터에만 뜬다.
// 시계, 날씨, 미디어, 시스템 사용량, 달력, 메모, 할 일, 타이머, 세계 시계, 소리 막대, 사용자 카드, 사진, 문구, 스티커, 모양 사진, 사진 카드
// 바탕화면 판(catcher)은 오른쪽 클릭 메뉴와 배경화면 효과(흐림, 가운데 모양)를 맡는다
import QtQuick
import QtQuick.Controls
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
        property real clockSize: 260
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0
    readonly property bool on: primary && Config.store.desktopWidgets

    NowPlaying { id: nowPlaying; positionInterval: 2000 }

    // 저장된 위치 (화면 왼쪽 위 기준)
    readonly property var saved: { try { return JSON.parse(Config.store.desktopWidgetsJson) } catch (e) { return ({}) } }
    readonly property var defaults: {
        const r = root.Screen.width - 420
        return {
            clock: { x: 80, y: 110 }, weather: { x: 80, y: 420 }, media: { x: 80, y: 580 }, resources: { x: 400, y: 420 },
            calendar: { x: r, y: 110 }, worldclock: { x: r, y: 470 }, usercard: { x: 400, y: 110 },
            notes: { x: r - 340, y: 110 }, todo: { x: r - 340, y: 400 }, timers: { x: r - 660, y: 110 },
            visualizer: { x: Math.round(root.Screen.width / 2 - 196), y: root.Screen.height - 260 },
            images: { x: r, y: 700 }, customtext: { x: 80, y: root.Screen.height - 220 },
            sticker: { x: r - 340, y: 700 }, customimage: { x: r - 660, y: 420 }, imagecard: { x: r - 660, y: 700 }
        }
    }
    // 저장된 위치는 배율 전 좌표다 (온라인 프리셋은 만든 사람 화면 기준). 그리는 곳은 배율을 곱한 자리
    function posOf(key) {
        const p = saved[key]
        if (!p) return defaults[key] || { x: 100, y: 100 }
        return { x: Math.round(p.x * root.wscale), y: Math.round(p.y * root.wscale) }
    }
    // 위젯이 화면 밖으로 나가지 않게
    function clampX(x, w) { return Math.max(0, Math.min(x, root.Screen.width - w)) }
    function clampY(y, h) { return Math.max(0, Math.min(y, root.Screen.height - h)) }
    // 글을 쓰는 위젯은 키보드 입력을 받아야 한다
    readonly property var typing: ["notes", "todo", "timers", "customtext"]
    // 겹치는 위젯의 앞뒤 (원본 z). 바닥 창들은 lower() 로만 순서를 바꿀 수 있어서, z 가 큰 것부터 차례로 내려 놓는다
    property var wins: ({})
    function zOf(key) { const p = saved[key]; return p && typeof p.z === "number" ? p.z : 0 }
    function restack() {
        const keys = Object.keys(wins).filter(k => wins[k] && wins[k].visible)
        keys.sort((a, b) => zOf(b) - zOf(a))
        for (const k of keys) wins[k].lower()
        if (catcher.visible) catcher.lower()
    }
    Timer { id: restackTimer; interval: 120; onTriggered: root.restack() }
    function savePos(key, x, y) {
        const s = Object.assign({}, saved)
        const old = s[key] || {}
        s[key] = { z: old.z || 0, x: Math.round((x - root.Screen.virtualX) / root.wscale), y: Math.round((y - root.Screen.virtualY) / root.wscale) }
        Config.store.desktopWidgetsJson = JSON.stringify(s)
    }

    readonly property var list: [
        { key: "clock", on: Config.store.desktopClock && !Config.store.desktopClockOnlyLocked },
        { key: "weather", on: Config.store.desktopWeather },
        { key: "media", on: Config.store.desktopMedia && nowPlaying.available && nowPlaying.title !== "" },
        { key: "resources", on: Config.store.desktopResources },
        { key: "calendar", on: Config.store.desktopCalendar },
        { key: "notes", on: Config.store.desktopNotes },
        { key: "todo", on: Config.store.desktopTodo },
        { key: "timers", on: Config.store.desktopTimers },
        { key: "worldclock", on: Config.store.desktopWorldClock },
        { key: "visualizer", on: Config.store.desktopVisualizer },
        { key: "usercard", on: Config.store.desktopUserCard },
        { key: "images", on: Config.store.desktopImages },
        { key: "customtext", on: Config.store.desktopCustomText },
        { key: "sticker", on: Config.store.desktopSticker },
        { key: "customimage", on: Config.store.desktopCustomImage },
        { key: "imagecard", on: Config.store.desktopImageCard }
    ]
    // 카드 모양 위젯 (유리 바탕·그림자를 받는 것)
    readonly property var carded: ["weather", "media", "resources", "calendar", "notes", "todo", "timers", "worldclock", "usercard", "images", "imagecard"]
    NamedColors { id: pal }

    // 시계: cookie | digital | pixel. 잠금 화면에서만 보이기를 켜면 바탕화면에는 안 띄운다 (대기 화면에 시계가 있다)
    Component { id: clockComp; ClockWidget {} }
    Component { id: weatherComp; WeatherCard {} }
    Component { id: mediaComp; DeskMedia { player: nowPlaying } }
    Component { id: resourcesComp; ResourcesCard {} }
    Component { id: cardComp; Cards {} }

    // 위젯 배율: 설정값이 있으면 그것, 없으면 온라인 프리셋은 만든 사람 화면(_base)에 맞춰 키운다
    readonly property real wscale: Config.store.desktopWidgetScale > 0 ? Config.store.desktopWidgetScale
        : saved._base ? Math.max(0.5, Math.min(root.Screen.width / saved._base.w, root.Screen.height / saved._base.h)) : 1
    onWscaleChanged: { GlobalStates.deskScale = wscale; root.moving = true; moveOff.restart() }
    Component.onCompleted: { GlobalStates.deskScale = wscale; if (barInset > 0) lastInset = barInset; GlobalStates.liveDirWin = root.liveDir }
    // 화면 아래에 붙는 소리 막대 (고리 모양 말고는 화면 너비로 바닥에)
    readonly property bool vizFlat: Config.store.desktopVisualizerStyle !== "ring"
    // 위치가 바뀌면 (끌기 말고) 잠깐 움직임을 켠다
    property bool dragging: false
    property bool moving: false
    Connections { target: Config.store; function onDesktopWidgetsJsonChanged() { restackTimer.restart(); if (!root.dragging) { root.moving = true; moveOff.restart() } } }
    Timer { id: moveOff; interval: 1600; onTriggered: root.moving = false }

    Repeater {
        // 모델을 값이 든 배열로 두면 곡이 바뀌거나 설정 하나만 바뀌어도 위젯 창이 전부 부서졌다 다시 만들어진다. 개수만 모델로 하고 값은 따로 읽는다
        model: root.list.length
        delegate: Item {
            id: slot
            required property int index
            readonly property var modelData: root.list[index]
            readonly property string key: modelData.key
            Window {
                id: win
                // 켜고 끌 때 부드럽게 나타나고 사라진다
                readonly property bool wantRaw: root.on && slot.modelData.on
                readonly property bool want: wantRaw && loader.status === Loader.Ready
                // 꺼지는 위젯은 사라지는 애니메이션(0.28초)이 끝날 때까지 남긴다. 로더 상태와 얽히지 않게 따로 센다
                property bool keep: false
                onWantRawChanged: if (!wantRaw) { keep = true; keepTimer.restart() }
                Timer { id: keepTimer; interval: 450; onTriggered: win.keep = false }
                property bool fading: false
                visible: want || fading
                onWantChanged: if (!want) { fading = true; fadeTimer.restart() }
                Timer { id: fadeTimer; interval: 280; onTriggered: win.fading = false }
                transientParent: null
                title: "end4 Desktop " + slot.key
                color: "transparent"
                flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnBottomHint | Qt.NoDropShadowWindowHint
                    | (root.typing.indexOf(slot.key) >= 0 ? 0 : Qt.WindowDoesNotAcceptFocus)
                onVisibleChanged: if (visible) root.sinkCatcher()
                // Win+D(바탕화면 보기)가 위젯 창을 최소화하므로, 접히면 바로 되돌리고 다시 맨 아래로 내린다
                onVisibilityChanged: if (win.visibility === Window.Minimized) unminimize.restart()
                Timer { id: unminimize; interval: 50; onTriggered: { if (win.visibility === Window.Minimized) win.visibility = Window.Windowed; win.lower(); root.sinkCatcher() } }
                Component.onCompleted: { const w = root.wins; w[slot.key] = win; root.wins = w }
                // 카드 그림자가 잘리지 않게 둘레 여백
                readonly property bool isCard: root.carded.indexOf(slot.key) >= 0
                readonly property int pad: isCard && Config.store.desktopWidgetShadow && !Config.store.desktopBlurWidgets ? 14 : 0
                readonly property real sc: root.wscale
                // 모니터 배율이 섞여 있으면 Windows 가 창 크기를 줄여 버리므로 원하는 크기를 따로 두고 어긋나면 다시 맞춘다
                readonly property int wantW: Math.max(1, loader.item ? Math.ceil((loader.item.implicitWidth + pad * 2) * sc) : 1)
                readonly property int wantH: Math.max(1, loader.item ? Math.ceil((loader.item.implicitHeight + pad * 2) * sc) : 1)
                width: wantW
                height: wantH
                function fitSize() { if (width !== wantW) width = wantW; if (height !== wantH) height = wantH }
                onWantWChanged: fitSize()
                onWantHChanged: fitSize()
                onWidthChanged: if (width !== wantW) fitTimer.restart()
                onHeightChanged: if (height !== wantH) fitTimer.restart()
                onScreenChanged: fitTimer.restart()
                Timer { id: fitTimer; interval: 30; onTriggered: win.fitSize() }
                Timer { interval: 400; running: win.visible; onTriggered: win.fitSize() }
                readonly property bool bottomBar: slot.key === "visualizer" && root.vizFlat
                readonly property real tx: root.Screen.virtualX + (bottomBar ? 0 : root.clampX(root.posOf(slot.key).x - pad * sc, wantW))
                readonly property real ty: root.Screen.virtualY + (bottomBar ? root.Screen.height - wantH : root.clampY(root.posOf(slot.key).y - pad * sc, wantH))
                // 프리셋을 바꾸면 위젯들이 차례로 새 자리로 미끄러진다.
                // (창의 x/y 에 직접 Behavior 를 걸면 YASB 가 죽을 수 있어, 따로 둔 값을 움직이고 창이 그 값을 따라간다)
                property real ax: tx
                property real ay: ty
                onTxChanged: moveTo()
                onTyChanged: moveTo()
                function moveTo() {
                    if (root.dragging) return
                    if (!root.moving || !visible) { slide.stop(); ax = tx; ay = ty; return }
                    slide.stop()
                    slideX.from = ax; slideX.to = tx
                    slideY.from = ay; slideY.to = ty
                    slidePause.duration = slot.index * 35
                    slide.start()
                }
                SequentialAnimation {
                    id: slide
                    PauseAnimation { id: slidePause; duration: 0 }
                    ParallelAnimation {
                        NumberAnimation { id: slideX; target: win; property: "ax"; duration: 650; easing.type: Easing.OutCubic }
                        NumberAnimation { id: slideY; target: win; property: "ay"; duration: 650; easing.type: Easing.OutCubic }
                    }
                }
                x: Math.round(ax)
                y: Math.round(ay)

                Item {
                    id: content
                    width: loader.width + win.pad * 2
                    height: loader.height + win.pad * 2
                    scale: win.sc
                    transformOrigin: Item.TopLeft
                    Item {
                    anchors.fill: parent
                    scale: win.want ? 1 : 0.9
                    Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
                    opacity: win.want ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 260 } }
                    // 창 크기와 상관없이 위젯은 늘 자기 크기로 그린다
                    Loader {
                        id: loader
                        // 꺼진 위젯과 보조 모니터에서는 만들지 않는다 (사라지는 애니메이션이 끝날 때까지만 남긴다)
                        active: win.wantRaw || win.keep
                        x: win.pad; y: win.pad
                        width: item ? item.implicitWidth : 0
                        height: item ? item.implicitHeight : 0
                        sourceComponent: slot.key === "clock" ? clockComp : slot.key === "weather" ? weatherComp
                            : slot.key === "media" ? mediaComp : slot.key === "resources" ? resourcesComp : cardComp
                        onLoaded: if (item && slot.key !== "clock" && slot.key !== "weather" && slot.key !== "media" && slot.key !== "resources") item.kind = slot.key
                    }
                    }
                }
                // 끌어서 옮기기 (위젯 안의 버튼은 그대로 눌린다)
                MouseArea {
                    anchors.fill: parent
                    z: -1
                    enabled: !Config.store.desktopWidgetsLocked && !win.bottomBar
                    acceptedButtons: Qt.LeftButton
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.ArrowCursor
                    property point start
                    property point winStart
                    onPressed: (e) => { root.dragging = true; start = mapToGlobal(e.x, e.y); winStart = Qt.point(win.x, win.y) }
                    onPositionChanged: (e) => {
                        if (!pressed) return
                        const p = mapToGlobal(e.x, e.y)
                        win.x = winStart.x + p.x - start.x
                        win.y = winStart.y + p.y - start.y
                    }
                    onReleased: {
                        root.savePos(slot.key, win.x + win.pad * win.sc, win.y + win.pad * win.sc)
                        // 다시 설정 위치를 따라가게 (프리셋을 바꿔도 움직이도록)
                        root.dragging = false
                        win.ax = win.tx; win.ay = win.ty
                        win.x = Qt.binding(() => Math.round(win.ax))
                        win.y = Qt.binding(() => Math.round(win.ay))
                    }
                }
            }
        }
    }

    // ================================================================ 바탕화면 오른쪽 클릭 메뉴 (end4 DesktopMenu)
    // 바탕화면 바로 위에 거의 투명한 판(catcher)을 깔고, 오른쪽 클릭을 받으면 메뉴를 띄운다.
    // 판은 늘 맨 아래에 있어야 하므로, 위젯 창이 새로 보일 때마다 판을 다시 맨 아래로 보낸다.
    property bool catcherReady: false
    Timer { interval: 3000; running: true; onTriggered: root.catcherReady = true }
    // 위젯 창이 새로 뜨면 판을 다시 맨 아래로 (숨겼다 다시 띄우면 배경 효과가 깜빡이므로 lower 로)
    function sinkCatcher() { restackTimer.restart() }
    Timer { id: sinkTimer; interval: 60; onTriggered: catcher.lower() }
    // 배경화면 효과 (end4-pC background): 흐림, 가운데 모양 배경화면
    readonly property bool centeredOnDesktop: Config.store.bgCentered && !Config.store.bgCenteredOnlyLocked
    readonly property bool bgEffects: Config.store.bgBlur || centeredOnDesktop || (Config.store.bgCollage && collageLeaves.length > 0)
    // 콜라주 나누기. 나무 모양 JSON: 잎 {t:"leaf", img}, 가지 {children 또는 a/b, dir 가로/세로, ratio}
    // (원본 Collage 서비스의 형식을 다 알 수 없어 흔한 이름들을 두루 받는다)
    readonly property var collageLeaves: {
        if (!Config.store.bgCollage || Config.store.bgCollageTree === "") return []
        let tree = null
        try { tree = JSON.parse(Config.store.bgCollageTree) } catch (e) { return [] }
        const out = []
        const gap = Config.store.bgCollageGap, mg = Config.store.bgCollageMargin
        const dir = Config.store.bgCollageDir
        const W = root.Screen.width, H = root.Screen.height
        const top = root.topInset
        function walk(n, x, y, w, h, depth) {
            if (!n) return
            const kids = n.children || (n.a !== undefined ? [n.a, n.b] : n.first !== undefined ? [n.first, n.second] : n.left !== undefined ? [n.left, n.right] : null)
            if (!kids || n.t === "leaf") {
                const img = String(n.img || n.image || n.src || "")
                if (img === "") return
                const path = /^[a-zA-Z]:[\\/]/.test(img) ? img : dir + "\\" + img
                out.push({ x: x, y: y, w: w, h: h, src: root.fileUrl(path) })
                return
            }
            const d = String(n.dir || n.direction || n.orientation || n.axis || n.split || "")
            const vertical = ["v", "vertical", "col", "column", "y", "tb"].indexOf(d.toLowerCase()) >= 0 || (d === "" && depth % 2 === 1)
            let r = Number(n.ratio !== undefined ? n.ratio : n.r !== undefined ? n.r : 0.5)
            if (r > 1) r = r / 100
            r = Math.max(0.05, Math.min(0.95, r))
            if (vertical) {
                const h1 = (h - gap) * r
                walk(kids[0], x, y, w, h1, depth + 1); walk(kids[1], x, y + h1 + gap, w, h - h1 - gap, depth + 1)
            } else {
                const w1 = (w - gap) * r
                walk(kids[0], x, y, w1, h, depth + 1); walk(kids[1], x + w1 + gap, y, w - w1 - gap, h, depth + 1)
            }
        }
        walk(tree, mg, top + mg, W - mg * 2, H - top - mg * 2, 0)
        return out
    }
    // 화면 위에 붙은 바의 아래 끝. 바가 숨어도 값을 유지한다 (판이 화면 전체 크기가 되면 YASB 가 전체 화면 앱으로 보고 바를 숨긴다)
    readonly property var barWin: root.Window.window
    property int lastInset: 0
    readonly property int barInset: barWin && barWin.y <= root.Screen.virtualY + 8 && barWin.height > 0 && barWin.height < root.Screen.height / 3
        ? Math.max(0, barWin.y + barWin.height - root.Screen.virtualY) : 0
    onBarInsetChanged: if (barInset > 0) lastInset = barInset
    // 적어도 1px 은 비워서 판이 절대 화면 전체와 같은 크기가 되지 않게
    readonly property int topInset: Math.max(1, barInset > 0 ? barInset : lastInset)
    // 바탕화면 도우미(deskhook.exe)가 있으면 오른쪽 클릭은 도우미가 받으므로, 판은 배경 효과가 있을 때만 깔고 아이콘 뒤에 붙인다
    readonly property bool catcherWanted: root.primary && root.catcherReady && (root.bgEffects || (Config.store.desktopMenu && !root.hookReady))
    readonly property string hookExe: Environment.value("APPDATA") + "\\Astur\\deskhook.exe"
    property bool hookReady: false
    // 도우미가 "ready" 도 못 보내고 계속 죽으면 (exe 가 깨졌을 때 등) 5번까지만 다시 띄운다
    property int hookFails: 0
    function restartHook() { if (++hookFails <= 5) hookRestart.restart() }
    Process {
        id: hook
        command: root.primary && FileStore.exists(root.hookExe) ? [root.hookExe, "end4 Desktop", Config.store.desktopMenu ? "menu" : "nomenu"] : ""
        shell: false
        format: "lines"
        onReceived: (value) => {
            const parts = String(value).trim().split(" ")
            if (parts[0] === "ready") { root.hookReady = true; root.hookFails = 0 }
            else if (parts[0] === "menu" && Config.store.desktopMenu) {
                const dpr = catcher.screen ? catcher.screen.devicePixelRatio : 1
                menuWin.openAt(parseInt(parts[1]) / dpr, parseInt(parts[2]) / dpr)
            } else if (parts[0] === "click") menuWin.close()
        }
        onFinished: { root.hookReady = false; root.restartHook() }
        onFailed: { root.hookReady = false; root.restartHook() }
    }
    Timer { id: hookRestart; interval: 5000; onTriggered: if (hook.command !== "") hook.run() }
    // 도우미가 없으면 한 번 만들어 본다 (.NET Framework 의 csc 로, helpers\deskhook.cs -> %APPDATA%\Astur\deskhook.exe)
    Process {
        id: hookBuild
        shell: true
        timeout: 60000
        onFinished: if (FileStore.exists(root.hookExe)) hookStart.restart()
    }
    Timer { id: hookStart; interval: 500; onTriggered: hook.run() }
    Component.onDestruction: { if (hook.running) hook.kill(); if (live.running) live.kill() }

    // ---- 동적 배경 비추기: livebackdrop.exe 가 동적 배경(Hillview 등) 창을 작은 그림으로 내보내면 유리 카드가 그걸 흐려 깐다
    readonly property string liveExe: Environment.value("APPDATA") + "\\Astur\\livebackdrop.exe"
    readonly property string liveDir: Environment.value("LOCALAPPDATA") + "\\YASB\\end4-live"
    readonly property bool liveWanted: root.primary && root.on && Config.store.desktopLiveBackdrop && (Config.store.desktopBlurWidgets || Config.store.desktopGlass)
    property int liveFails: 0
    property int liveBuilds: 0
    // Hillview 가 직접 내보내는 작은 그림(localhost HTTP)이 있으면 그걸 쓰고, 없을 때만 아래 livebackdrop.exe 를 띄운다
    property bool liveHttp: false
    readonly property string liveBase: "http://127.0.0.1:" + Config.store.desktopLiveApiPort
    function probeLive() {
        const x = new XMLHttpRequest()
        x.onreadystatechange = function () {
            if (x.readyState !== XMLHttpRequest.DONE) return
            const ok = x.status === 200
            if (root.liveHttp !== ok) root.liveHttp = ok
        }
        x.open("GET", root.liveBase + "/info")
        x.send()
    }
    Timer { interval: 3000; repeat: true; running: root.liveWanted; triggeredOnStart: true; onTriggered: root.probeLive() }
    onLiveHttpChanged: {
        GlobalStates.liveBase = liveHttp ? liveBase : ""
        if (liveHttp && live.running) live.kill()
        if (!liveHttp) GlobalStates.liveOn = false
    }
    Process {
        id: live
        command: root.liveWanted && !root.liveHttp ? [root.liveExe, Config.store.desktopLiveTitle, root.liveDir, String(Math.max(1, Math.min(30, Config.store.desktopLiveFps))), "480", "0,0"] : ""
        shell: false
    }
    // 켜져 있어야 하는데 안 돌고 있으면 3초마다 다시 띄운다 (처음 시작, 죽었을 때, 설정이 바뀌어 껐을 때). 계속 죽으면 20번까지만
    Timer {
        interval: 3000; repeat: true; running: root.liveWanted
        onTriggered: if (!root.liveHttp && !live.running && FileStore.exists(root.liveExe) && root.liveFails < 20) { root.liveFails++; live.run() }
    }
    onLiveWantedChanged: if (!liveWanted) { if (live.running) live.kill(); GlobalStates.liveOn = false } else liveFails = 0
    // fps 나 창 제목이 바뀌면 끄고, 위 감시가 새 값으로 다시 띄운다
    Connections { target: Config.store
        function onDesktopLiveFpsChanged() { if (live.running) live.kill() }
        function onDesktopLiveTitleChanged() { if (live.running) live.kill() } }
    // 도우미가 없으면 만들어 본다 (helpers\livebackdrop.cs -> %APPDATA%\Astur\livebackdrop.exe). 3번까지만
    Process { id: liveBuild; shell: true; timeout: 60000 }
    Timer {
        interval: 2000; repeat: true; running: root.liveWanted && !FileStore.exists(root.liveExe)
        onTriggered: {
            if (liveBuild.running || root.liveBuilds >= 3) return
            const csc = Environment.value("WINDIR") + "\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
            if (!FileStore.exists(csc)) return
            root.liveBuilds++
            const dir = Environment.value("APPDATA") + "\Astur"
            liveBuild.command = 'if not exist "' + dir + '" mkdir "' + dir + '" & "' + csc + '" /nologo /target:winexe /r:System.Drawing.dll "/out:' + root.liveExe + '" "' + FileStore.resolve("helpers\livebackdrop.cs") + '"'
            liveBuild.run()
        }
    }
    // 새 그림 번호를 올린다 (그림 파일이 있을 때만 동적 배경으로 본다). 그림이 없으면 정적 배경으로 돌아간다
    Timer {
        interval: Math.max(66, Math.round(1000 / Math.max(1, Config.store.desktopLiveFps)))
        repeat: true; running: root.liveWanted
        onTriggered: {
            const ok = root.liveHttp || FileStore.exists(root.liveDir + "\\live_0.jpg")
            if (GlobalStates.liveOn !== ok) GlobalStates.liveOn = ok
            if (ok) GlobalStates.liveRev++
        }
    }
    Timer {
        interval: 1500; running: root.primary
        onTriggered: {
            if (FileStore.exists(root.hookExe)) { hook.run(); return }
            const csc = Environment.value("WINDIR") + "\\Microsoft.NET\\Framework64\\v4.0.30319\\csc.exe"
            if (!FileStore.exists(csc)) return
            const dir = Environment.value("APPDATA") + "\\Astur"
            hookBuild.command = 'if not exist "' + dir + '" mkdir "' + dir + '" & "' + csc + '" /nologo /target:exe "/out:' + root.hookExe + '" "' + FileStore.resolve("helpers\\deskhook.cs") + '"'
            hookBuild.run()
        }
    }
    readonly property string wallPath: GlobalStates.wallUrl
    function fileUrl(p) { return p === "" ? "" : /^file:/.test(p) ? p : "file:///" + String(p).replace(/\\/g, "/") }
    readonly property var menuImages: GlobalStates.wallpaperImages(wallLib.images, Config.store.wallpaperFolder !== "")
    WallpaperLibrary { id: wallLib; folders: Config.store.wallpaperFolder !== "" ? [Config.store.wallpaperFolder] : [] }

    Window {
        id: catcher
        visible: root.catcherWanted
        transientParent: null
        title: "end4 Desktop"
        color: Qt.rgba(0, 0, 0, 0.004)
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnBottomHint | Qt.NoDropShadowWindowHint | Qt.WindowDoesNotAcceptFocus
        // 위쪽 바 자리는 비워 둔다 (판이 혹시 바 위로 올라와도 바를 가리거나 클릭을 막지 않게)
        readonly property int wantY: root.Screen.virtualY + root.topInset
        readonly property int wantH: root.Screen.height - root.topInset
        x: root.Screen.virtualX; y: wantY
        width: root.Screen.width; height: wantH
        function fitSize() {
            if (width !== root.Screen.width) width = root.Screen.width
            if (height !== wantH) height = wantH
            if (x !== root.Screen.virtualX) x = root.Screen.virtualX
            if (y !== wantY) y = wantY
        }
        onWantYChanged: catcherFit.restart()
        onWidthChanged: if (width !== root.Screen.width) catcherFit.restart()
        onHeightChanged: if (height !== wantH) catcherFit.restart()
        onVisibleChanged: if (visible) { catcherFit.restart(); restackTimer.restart() }
        onVisibilityChanged: if (catcher.visibility === Window.Minimized) catcherUnmin.restart()
        Timer { id: catcherUnmin; interval: 50; onTriggered: { if (catcher.visibility === Window.Minimized) catcher.visibility = Window.Windowed; catcher.lower() } }
        Timer { id: catcherFit; interval: 30; onTriggered: catcher.fitSize() }

        // ---- 배경화면 효과
        Item {
            id: bgFx
            y: -root.topInset
            width: parent.width; height: root.Screen.height
            visible: root.bgEffects
            Image {
                id: bgWall
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                sourceSize.width: root.Screen.width
                source: bgFx.visible ? root.wallPath : ""
                visible: false
                layer.enabled: true; layer.smooth: true
                // 배경화면이 바뀌면 지금 화면을 찍어 두고 새 그림 위에서 천천히 사라지게 한다
                Connections { target: GlobalStates; function onWallpaperRevChanged() {
                    if (bgFx.visible) bgFx.grabToImage((r) => { fadeShot.source = r.url; fadeShot.opacity = 1; fadeOut.restart() })
                    bgReload.restart() } }
                Timer { id: bgReload; interval: 1200; onTriggered: { bgWall.source = ""; bgWall.source = Qt.binding(() => bgFx.visible ? root.wallPath : "") } }
            }
            // 흐림 범위 (원본 splitRatio: 25 -> 0.28, 50 -> 0.54, 그 밖 전체). 경계는 140px 에 걸쳐 흐려진다
            readonly property real split: Config.store.bgBlurSplit === "25" ? 0.28 : Config.store.bgBlurSplit === "50" ? 0.54 : 1
            readonly property int bm: Math.max(8, Config.store.bgBlurRadius)
            // 일부만 흐릴 때 나머지는 원래 그림
            MultiEffect {
                visible: Config.store.bgBlur && bgFx.split < 1 && !root.centeredOnDesktop && bgWall.status === Image.Ready
                anchors.fill: parent
                source: bgWall
            }
            Item {
                id: splitMask
                anchors.fill: parent
                anchors.margins: -bgFx.bm
                visible: false
                layer.enabled: true; layer.smooth: true
                Rectangle {
                    readonly property real w: bgFx.split * root.Screen.width + bgFx.bm
                    x: Config.store.bgBlurSide === "right" ? parent.width - w : 0
                    width: w; height: parent.height
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Config.store.bgBlurSide === "right" ? "transparent" : "white" }
                        GradientStop { position: Config.store.bgBlurSide === "right" ? Math.min(0.99, 140 / Math.max(1, parent.w)) : Math.max(0.01, 1 - 140 / Math.max(1, parent.w)); color: "white" }
                        GradientStop { position: 1; color: Config.store.bgBlurSide === "right" ? "white" : "transparent" }
                    }
                }
            }
            // 흐린 배경화면 (가장자리가 비치지 않게 조금 크게)
            MultiEffect {
                visible: Config.store.bgBlur && !root.centeredOnDesktop && bgWall.status === Image.Ready
                anchors.fill: parent
                anchors.margins: -bgFx.bm
                source: bgWall
                autoPaddingEnabled: false
                blurEnabled: true
                blur: 1
                blurMax: Math.max(4, Math.min(64, Config.store.bgBlurRadius))
                maskEnabled: bgFx.split < 1
                maskSource: splitMask
            }
            // 가운데 모양 배경화면: 단색 바탕 + 모양으로 오린 그림
            Rectangle {
                anchors.fill: parent
                visible: root.centeredOnDesktop
                color: pal.get(Config.store.bgCenteredColor, Appearance.colors.colPrimaryContainer)
                ShapedImage {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, parent.height, Config.store.bgCenteredSize)
                    height: width
                    decodeWidth: 1600
                    shape: Config.store.bgCenteredShape
                    source: Config.store.bgCenteredImage !== "" ? root.fileUrl(Config.store.bgCenteredImage) : (root.centeredOnDesktop ? root.wallPath : "")
                    fallback: Appearance.colors.colPrimary
                }
            }
            Image {
                id: fadeShot
                anchors.fill: parent
                z: 10
                opacity: 0
                visible: opacity > 0
                cache: false
                SequentialAnimation { id: fadeOut; PauseAnimation { duration: 1400 } NumberAnimation { target: fadeShot; property: "opacity"; to: 0; duration: 900; easing.type: Easing.InOutQuad } }
            }
            // 콜라주: 여러 그림을 나눠 붙인다 (뒤에는 첫 그림을 흐리게)
            Loader {
                anchors.fill: parent
                active: Config.store.bgCollage && root.collageLeaves.length > 0
                sourceComponent: Item {
                    Image { id: colBack; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; sourceSize.width: 256; source: root.collageLeaves[0].src; visible: false; layer.enabled: true; layer.smooth: true }
                    MultiEffect { anchors.fill: parent; source: colBack; autoPaddingEnabled: false; blurEnabled: true; blur: 1; blurMax: 32 }
                    Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.22) }
                    Repeater {
                        model: root.collageLeaves
                        delegate: Item {
                            id: tile
                            required property var modelData
                            x: modelData.x; y: modelData.y; width: modelData.w; height: modelData.h
                            Item { id: tSrc; anchors.fill: parent; visible: false; layer.enabled: true; layer.smooth: true
                                Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.3) }
                                Image { anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true
                                    sourceSize.width: Math.min(2560, Math.ceil(Math.max(tile.width, tile.height * 2.4) / 512) * 512); source: tile.modelData.src } }
                            Item { id: tMask; anchors.fill: parent; visible: false; layer.enabled: true; layer.smooth: true; Rectangle { anchors.fill: parent; radius: Config.store.bgCollageRadius } }
                            MultiEffect { anchors.fill: parent; source: tSrc; maskEnabled: true; maskSource: tMask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
                        }
                    }
                }
            }
        }

        MouseArea {
            enabled: Config.store.desktopMenu && !root.hookReady
            anchors.fill: parent
            acceptedButtons: Qt.RightButton | Qt.LeftButton
            onClicked: (e) => {
                if (e.button !== Qt.RightButton) { menuWin.close(); return }
                const p = mapToGlobal(e.x, e.y)
                menuWin.openAt(p.x, p.y)
            }
        }
    }

    Window {
        id: menuWin
        property bool shown: false
        property bool widgetsPage: false
        visible: false
        transientParent: null
        title: "end4 Desktop Menu"
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
        width: 340
        height: menuCard.height + 16
        onWidthChanged: if (width !== 340) width = 340
        onActiveChanged: if (!active && shown) close()
        function openAt(gx, gy) {
            wallLib.refresh()
            widgetsPage = false
            const s = root.Screen
            // 오른쪽·아래 자리가 모자라면 마우스 왼쪽·위로 뒤집어 연다 (그래도 화면 안에 두기)
            const right = s.virtualX + s.width - 8, bottom = s.virtualY + s.height - 8
            let nx = gx + width > right ? gx - width : gx
            let ny = gy + height > bottom ? gy - height : gy
            x = Math.round(Math.max(s.virtualX + 8, Math.min(nx, right - width)))
            y = Math.round(Math.max(s.virtualY + 8, Math.min(ny, bottom - height)))
            visible = true; shown = true
            requestActivate()
        }
        function close() { shown = false; menuClose.restart() }
        Timer { id: menuClose; interval: 180; onTriggered: if (!menuWin.shown) menuWin.visible = false }

        Rectangle {
            id: menuCard
            x: 8; y: menuWin.shown ? 8 : 0
            width: parent.width - 16
            height: menuCol.implicitHeight + 20
            radius: Appearance.rounding.verylarge
            color: Appearance.colors.colLayer0Base
            border.width: 1
            border.color: Appearance.colors.colLayer0Border
            opacity: menuWin.shown ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
            Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            focus: true
            Keys.onEscapePressed: menuWin.close()

            Column {
                id: menuCol
                x: 10; y: 10
                width: parent.width - 20
                spacing: 2

                // 배경화면 줄 (end4 Carousel)
                ListView {
                    visible: !menuWin.widgetsPage && root.menuImages.length > 0
                    width: parent.width; height: visible ? 96 : 0
                    orientation: ListView.Horizontal
                    spacing: 6
                    clip: true
                    model: root.menuImages
                    delegate: Rectangle {
                        id: wcard
                        required property var modelData
                        width: 140; height: 90
                        radius: Appearance.rounding.small
                        color: Appearance.colors.colLayer1
                        clip: true
                        WallpaperThumbnail { id: wthumb; path: wcard.modelData.path; size: Qt.size(280, 180) }
                        Image { anchors.fill: parent; source: wthumb.source; fillMode: Image.PreserveAspectCrop; asynchronous: true }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: { menuWin.close(); GlobalStates.applyWallpaperRequested(wcard.modelData.path, "") } }
                    }
                }

                Repeater {
                    model: menuWin.widgetsPage ? [] : [
                        { i: "format_paint", t: "배경화면과 스타일", k: "wallpaper" },
                        { i: "widgets", t: "위젯", k: "widgets", sub: true },
                        { i: "inventory_2", t: "드롭 선반", k: "dropshelf" },
                        { i: "settings", t: "end4 설정", k: "settings" },
                        { i: "desktop_windows", t: "디스플레이 설정", k: "display" },
                        { i: "palette", t: "Windows 개인 설정", k: "personalize" },
                        { i: "terminal", t: "터미널", k: "terminal" }
                    ]
                    delegate: RippleButton {
                        id: mrow
                        required property var modelData
                        width: menuCol.width; implicitHeight: 42
                        buttonRadius: Appearance.rounding.normal
                        colBackgroundHover: Appearance.colors.colLayer1Hover
                        onClicked: {
                            const k = modelData.k
                            if (k === "widgets") { menuWin.widgetsPage = true; return }
                            menuWin.close()
                            if (k === "wallpaper") GlobalStates.wallpaperSelectorRequested("")
                            else if (k === "dropshelf") GlobalStates.dropoverRequested()
                            else if (k === "settings") GlobalStates.settingsRequested()
                            else { menuRunner.command = k === "display" ? 'start "" ms-settings:display' : k === "personalize" ? 'start "" ms-settings:personalization' : "start wt"; menuRunner.run() }
                        }
                        MaterialSymbol { x: 12; anchors.verticalCenter: parent.verticalCenter; text: mrow.modelData.i; iconSize: 20; color: Appearance.colors.colOnLayer0 }
                        StyledText { x: 44; anchors.verticalCenter: parent.verticalCenter; text: mrow.modelData.t; color: Appearance.colors.colOnLayer0 }
                        MaterialSymbol { visible: !!mrow.modelData.sub; anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                            text: "chevron_right"; iconSize: 18; color: Appearance.colors.colSubtext }
                    }
                }

                // 위젯 켜고 끄기 (end4 WidgetsSubmenu)
                RippleButton {
                    visible: menuWin.widgetsPage
                    width: menuCol.width; implicitHeight: visible ? 38 : 0
                    buttonRadius: Appearance.rounding.normal
                    colBackgroundHover: Appearance.colors.colLayer1Hover
                    onClicked: menuWin.widgetsPage = false
                    MaterialSymbol { x: 12; anchors.verticalCenter: parent.verticalCenter; text: "arrow_back"; iconSize: 20; color: Appearance.colors.colOnLayer0 }
                    StyledText { x: 44; anchors.verticalCenter: parent.verticalCenter; text: "위젯"; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
                }
                Repeater {
                    model: menuWin.widgetsPage ? [
                        ["desktopClock", "시계"], ["desktopWeather", "날씨"], ["desktopMedia", "미디어"], ["desktopResources", "시스템 사용량"],
                        ["desktopCalendar", "달력"], ["desktopNotes", "메모"], ["desktopTodo", "할 일"], ["desktopTimers", "타이머"],
                        ["desktopWorldClock", "세계 시계"], ["desktopVisualizer", "소리 막대"], ["desktopUserCard", "사용자 카드"],
                        ["desktopImages", "사진"], ["desktopCustomText", "문구"], ["desktopSticker", "스티커"], ["desktopCustomImage", "모양 사진"],
                        ["desktopImageCard", "사진 카드"], ["desktopWidgetsLocked", "위치 고정"]
                    ] : []
                    delegate: Item {
                        id: wrow
                        required property var modelData
                        width: menuCol.width; height: 40
                        StyledText { x: 14; anchors.verticalCenter: parent.verticalCenter; text: wrow.modelData[1]; color: Appearance.colors.colOnLayer0 }
                        StyledSwitch {
                            anchors.right: parent.right; anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            scale: 0.8
                            checked: Config.store[wrow.modelData[0]]
                            onToggled: Config.store[wrow.modelData[0]] = !Config.store[wrow.modelData[0]]
                        }
                    }
                }
            }
        }
    }
    Process { id: menuRunner; shell: true }
}

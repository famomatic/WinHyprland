// end4 WallpaperSelector 의 YASB 이식본: 배경화면 고르기 + 테마 색 자동 변경 + 잠금 화면 그림 맞추기. GPL-3.0
// 단축키(기본 Ctrl+Alt+T)나 설정 앱의 "배경화면 고르기" 로 연다. 주 모니터에서 동작한다.
//   - 그림을 누르면 모든 모니터 배경화면이 바뀌고 (전환 효과: wallpaperAnimation)
//   - autoColorFromWallpaper 면 그 그림의 대표 색으로 end4 색이 바뀌고
//   - lockScreenSync 면 Windows 잠금 화면 그림도 같은 그림으로 바뀐다 (helpers\set-lockscreen.ps1)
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
        property string hotkey: "ctrl+alt+t"
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0

    WallpaperLibrary {
        id: lib
        folders: Config.store.wallpaperFolder !== "" ? [Config.store.wallpaperFolder] : []
        transition: Config.store.wallpaperAnimation
        onWallpaperSet: (path) => {
            root.rev++
            if (!root.primary) return
            Config.store.wallpaperCurrent = String(path)
            GlobalStates.wallpaperRev++
            bustStep = 0; bustTimer.interval = 1200; bustTimer.restart()
            if (root.pendingSeed !== "") { Config.store.seedColor = root.pendingSeed; root.pendingSeed = ""; root.extractColor(path, true) }
            else if (Config.store.autoColorFromWallpaper) root.extractAuto(path)
            if (Config.store.lockScreenSync) root.syncLockScreen(path)
            // 모니터 배율이 다르면 바꾼 직후 Windows 배경이 1/배율 폭 타일로 틀어지는 일이 있어, 전환이 끝난 뒤 같은 그림을 한 번 더 지정한다
            fixPath = String(path); fixTimer.restart()
        }
    }
    property string fixPath: ""
    Timer { id: fixTimer; interval: 2500; onTriggered: {
        if (root.fixPath === "") return
        fixProc.command = ["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-WindowStyle", "Hidden",
                           "-File", FileStore.resolve("helpers\\fix-wallpaper.ps1"), root.fixPath]
        fixProc.run()
    } }
    Process { id: fixProc; shell: false; timeout: 20000 }
    // 잠금 화면 그림
    Process {
        id: lockProc
        shell: false
        timeout: 30000
        onFinished: root.lockStatus = String(lockProc.output).indexOf("ok") === 0 ? "잠금 화면 그림을 바꿨어요" : ("잠금 화면: " + lockProc.output)
        onFailed: (error) => root.lockStatus = "잠금 화면 그림을 못 바꿨어요: " + (lockProc.output || error)
    }
    property string lockStatus: ""
    property string pendingSeed: ""
    property int bustStep: 0
    // 시작할 때 Windows 가 실제로 쓰는 배경화면 경로를 레지스트리에서 읽는다 (앱 밖에서 바꾼 것도 따라간다)
    Process {
        id: regProc
        shell: true
        command: 'reg query "HKCU\\Control Panel\\Desktop" /v WallPaper'
        onFinished: {
            const m = String(regProc.output).match(/WallPaper\s+REG_SZ\s+(.+)/i)
            const p = m ? m[1].trim() : ""
            if (p !== "" && FileStore.exists(p) && Config.store.wallpaperCurrent !== p) { Config.store.wallpaperCurrent = p; GlobalStates.wallBust++ }
        }
    }
    Component.onCompleted: if (root.primary) regProc.run()
    Timer { id: bustTimer; onTriggered: { GlobalStates.wallBust++; root.bustStep++; if (root.bustStep < 3) { interval = root.bustStep === 1 ? 2500 : 5000; restart() } } }
    // 전환 효과가 아직 돌고 있으면 setWallpaper 가 false 를 주므로 잠시 뒤 다시
    Timer { id: retryTimer; property string path: ""; interval: 1000; onTriggered: lib.setWallpaper(path) }
    function syncLockScreen(path) {
        if (!path) return
        lockStatus = "잠금 화면 그림 바꾸는 중..."
        lockProc.command = ["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-WindowStyle", "Hidden",
                            "-File", FileStore.resolve("helpers\\set-lockscreen.ps1"), path]
        lockProc.run()
    }

    Instantiator {
        model: root.primary && root.settings.hotkey !== "" ? 1 : 0
        delegate: Hotkey { keys: root.settings.hotkey; onActivated: root.toggle() }
    }
    Connections {
        target: GlobalStates
        function onWallpaperSelectorRequested(screenName) { if (root.primary) root.toggle() }
        function onWallpaperColorRequested(path) { if (root.primary) root.extractColor(path) }
        function onLockScreenSyncRequested(path) { if (root.primary) root.syncLockScreen(path) }
        function onApplyWallpaperRequested(path, seed) {
            if (!root.primary) return
            root.pendingSeed = seed || ""
            if (!lib.setWallpaper(path)) { retryTimer.path = path; retryTimer.restart() }
        }
    }

    // ---------------------------------------------------------------- Astur 색 맞추기
    // 테마 색이 바뀌고 잠시 뒤(전환이 끝난 뒤) astur.conf 의 테두리·런처 색을 바꾼다. Astur 는 저장하면 바로 다시 읽는다
    function hex(c) { return String(Qt.color(c)).slice(0, 7) }
    Process { id: asturProc; shell: false; timeout: 20000 }
    Timer {
        id: asturTimer
        interval: 1500
        running: true
        onTriggered: {
            if (!root.primary || !Config.store.asturSync) return
            const sc = Appearance.targetScheme
            asturProc.command = ["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-WindowStyle", "Hidden",
                "-File", FileStore.resolve("helpers\\astur-colors.ps1"),
                root.hex(sc.primary), root.hex(sc.surfaceContainerHigh), root.hex(sc.surfaceContainer), root.hex(sc.onSurface),
                root.hex(sc.onSurfaceVariant), root.hex(sc.primary), root.hex(sc.onPrimary), root.hex(sc.outlineVariant)]
            asturProc.run()
        }
    }
    Connections { target: Appearance; function onTargetSchemeChanged() { asturTimer.restart() } }

    // ---------------------------------------------------------------- 대표 색 뽑기 (matugen 대신)
    // 그림을 64x64 로 줄여 HCT 색상(hue)별로 비율·채도를 모으고, 점수가 가장 높은 색상 묶음의 평균색을 씨앗 색으로 쓴다.
    // 동적 배경(Hillview)이 돌고 있으면 정지 이미지 파일 대신 Hillview 의 프레임(/frame/0.jpg)에서 뽑고, 5분마다 다시 뽑는다.
    property string probeUrl: ""
    property bool extracting: false
    property bool onlyScheme: false     // 씨앗 색은 그대로 두고 자동 방식만 정할 때
    property bool fromLive: false       // Hillview 프레임에서 뽑는 중 (색 변화가 작으면 무시한다)
    readonly property real liveMinDeltaE: 2.5   // 이보다 덜 달라지면 무시 (잡음 방지). 서서히 변하는 하늘은 5분마다 쌓여 이 값을 넘으면 반영된다
    readonly property int liveFadeMs: 60000     // Hillview 색을 따라갈 때는 1분에 걸쳐 천천히 넘어간다
    // Hillview 가 떠서 프레임을 그리고 있나. 직접 3초마다 /info 를 본다 (켜졌다 꺼졌다 켜져도 따라간다)
    property bool liveActive: false
    readonly property string hvBase: "http://127.0.0.1:" + Config.store.desktopLiveApiPort
    property int liveRetries: 0
    function pollHillview() {
        const x = new XMLHttpRequest()
        x.onreadystatechange = function () {
            if (x.readyState !== XMLHttpRequest.DONE) return
            let ok = false
            if (x.status === 200) {
                try { const m = JSON.parse(x.responseText).monitors; ok = !!(m && m.length > 0 && m[0].rendering) } catch (e) {}
            }
            if (root.liveActive !== ok) root.liveActive = ok
        }
        x.open("GET", root.hvBase + "/info")
        x.send()
    }
    Timer { interval: 3000; repeat: true; triggeredOnStart: true; running: root.primary && Config.store.autoColorFromWallpaper; onTriggered: root.pollHillview() }
    // 켜질 때마다(처음·꺼졌다 다시 켜짐) 프레임이 안정될 때까지 잠깐 기다렸다가 바로 뽑는다.
    onLiveActiveChanged: { liveRetries = 0; if (liveActive) liveKick.restart() }
    Timer { id: liveKick; interval: 1500; onTriggered: root.extractLive() }
    function extractColor(path, schemeOnly) {
        fromLive = false
        startProbe(String(path).indexOf("file:") === 0 ? path : "file:///" + String(path).replace(/\\/g, "/"), schemeOnly === true)
    }
    // 자동으로 뽑을 때: Hillview 가 돌고 있으면 그 프레임, 아니면 그림 파일
    function extractAuto(path) { if (liveActive) extractLive(); else extractColor(path) }
    function extractLive() {
        if (!liveActive || extracting) return
        fromLive = true
        startProbe(hvBase + "/frame/0.jpg?c=" + Date.now(), false)
    }
    function startProbe(url, schemeOnly) {
        onlyScheme = schemeOnly
        extracting = true
        probeWin.visible = true
        probeGiveUp.restart()
        probeUrl = url
        if (canvas.isImageLoaded(url)) canvas.requestPaint()
        else canvas.loadImage(url)
    }
    Timer {
        interval: 300000; repeat: true
        running: root.primary && Config.store.autoColorFromWallpaper && root.liveActive
        onTriggered: root.extractLive()
    }
    // 숨은 칸의 Canvas 는 그려지지 않으므로, 뽑는 동안만 화면 맨 아래 귀퉁이에 거의 투명한 작은 창을 띄워 그 안에서 그린다
    Window {
        id: probeWin
        visible: false
        transientParent: null
        title: "end4 color probe"
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnBottomHint | Qt.NoDropShadowWindowHint | Qt.WindowDoesNotAcceptFocus
        width: 64; height: 64
        x: root.Screen.virtualX; y: root.Screen.virtualY + root.Screen.height - 2
        Canvas {
            id: canvas
            onImageLoaded: if (root.extracting) requestPaint()
            width: 64; height: 64
            opacity: 0.01
            onPaint: {
                if (!root.extracting || !isImageLoaded(root.probeUrl)) return
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.drawImage(root.probeUrl, 0, 0, width, height)
                const px = ctx.getImageData(0, 0, width, height).data
                // matugen 처럼 색상별 비율과 채도로 점수를 매겨 고른다 (ColorUtils.seedFromPixels)
                // 자동 방식: 색이 적은 그림이면 차분(neutral), 아니면 기본(tonalspot). 밝기와 무관한 OKLab 채도로 잰다
                const seed = root.onlyScheme ? "" : ColorUtils.seedFromPixels(px)
                const scheme = ColorUtils.colorfulness(px) < ColorUtils.neutralBelow ? "neutral" : "tonalspot"
                if (root.fromLive && ColorUtils.deltaE(seed, Config.store.seedColor) < root.liveMinDeltaE) {
                    // 색 변화가 작다: 건드리지 않는다
                } else {
                    GlobalStates.schemeFadeMs = root.fromLive ? root.liveFadeMs : 900
                    Config.store.schemeAutoResolved = scheme
                    if (!root.onlyScheme) Config.store.seedColor = seed
                }
                root.extracting = false
                probeGiveUp.stop()
                unloadImage(root.probeUrl)
                probeWin.visible = false
            }
        }
    }
    Timer { id: probeGiveUp; interval: 8000
        onTriggered: {
            root.extracting = false; probeWin.visible = false
            // Hillview 프레임을 못 받았으면(막 켜져서 아직 없음 등) 5초 뒤 다시, 5번까지
            if (root.fromLive && root.liveActive && root.liveRetries < 5) { root.liveRetries++; liveRetry.restart() }
        } }
    Timer { id: liveRetry; interval: 5000; onTriggered: root.extractLive() }

    // ---------------------------------------------------------------- 고르기 창
    function toggle() { if (win.shown) close(); else open() }
    function open() {
        lib.refresh()
        const s = root.Screen
        win.x = s.virtualX; win.y = s.virtualY; win.width = s.width; win.height = s.height
        filter.text = ""
        win.visible = true
        win.shown = true
        win.requestActivate()
        filter.forceActiveFocus()
    }
    function close() { win.shown = false; closeTimer.restart() }
    Timer { id: closeTimer; interval: 220; onTriggered: if (!win.shown) win.visible = false }

    readonly property var shownImages: {
        const q = filter.text.trim().toLowerCase()
        const all = GlobalStates.wallpaperImages(lib.images, Config.store.wallpaperFolder !== "")
        return q === "" ? all : all.filter(i => String(i.name).toLowerCase().indexOf(q) >= 0)
    }
    property int rev: 0
    readonly property int currentIdx: win.shown && rev >= 0 && !lib.scanning ? lib.currentIndex(root.bar.screenName) : -1
    readonly property string currentPath: currentIdx >= 0 && currentIdx < lib.images.length ? lib.images[currentIdx].path : ""

    Window {
        id: win
        property bool shown: false
        visible: false
        transientParent: null
        title: "end4 Wallpapers"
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
        Rectangle {
            id: card
            anchors.centerIn: parent
            width: Math.min(1180, parent.width * 0.82)
            height: Math.min(760, parent.height * 0.8)
            radius: Appearance.rounding.large
            color: Appearance.colors.colLayer0Base
            border.width: 1
            border.color: Appearance.colors.colLayer0Border
            opacity: win.shown ? 1 : 0
            scale: win.shown ? 1 : 0.95
            Behavior on opacity { NumberAnimation { duration: 200 } }
            Behavior on scale { NumberAnimation { duration: Appearance.animation.elementMoveEnter.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve } }
            MouseArea { anchors.fill: parent }   // 뒤로 클릭이 새지 않게

            // 머리줄
            Item {
                id: head
                x: 20; y: 16
                width: parent.width - 40
                height: 44
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "wallpaper"; iconSize: 26; fill: 1; color: Appearance.colors.colPrimary }
                    StyledText { anchors.verticalCenter: parent.verticalCenter; text: "배경화면"; font.pixelSize: Appearance.font.pixelSize.huge; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
                    StyledText { anchors.verticalCenter: parent.verticalCenter; text: lib.scanning ? "읽는 중..." : lib.images.length + "장"; color: Appearance.colors.colSubtext }
                }
                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    Rectangle {
                        width: 240; height: 38; radius: 19
                        color: Appearance.colors.colLayer1
                        MaterialSymbol { x: 12; anchors.verticalCenter: parent.verticalCenter; text: "search"; iconSize: 20; color: Appearance.colors.colSubtext }
                        TextField {
                            id: filter
                            x: 38; width: parent.width - 50
                            anchors.verticalCenter: parent.verticalCenter
                            placeholderText: "이름으로 찾기"
                            placeholderTextColor: Appearance.colors.colSubtext
                            color: Appearance.colors.colOnLayer1
                            background: null
                            Keys.onEscapePressed: root.close()
                        }
                    }
                    RippleButton {
                        implicitWidth: 38; implicitHeight: 38; buttonRadius: 19
                        colBackgroundHover: Appearance.colors.colLayer1Hover
                        tooltip: "다시 읽기"
                        onClicked: lib.refresh()
                        MaterialSymbol { anchors.centerIn: parent; text: "sync"; iconSize: 20; color: Appearance.colors.colOnLayer0 }
                    }
                    RippleButton {
                        implicitWidth: 38; implicitHeight: 38; buttonRadius: 19
                        colBackgroundHover: Appearance.colors.colLayer1Hover
                        tooltip: "닫기"
                        onClicked: root.close()
                        MaterialSymbol { anchors.centerIn: parent; text: "close"; iconSize: 20; color: Appearance.colors.colOnLayer0 }
                    }
                }
            }
            // 상태 줄: 폴더, 색 자동, 잠금 화면
            Row {
                id: info
                x: 20
                y: head.y + head.height + 4
                spacing: 8
                StyledText { anchors.verticalCenter: parent.verticalCenter
                    text: "폴더: " + (Config.store.wallpaperFolder !== "" ? Config.store.wallpaperFolder : "사진(Pictures)") + "  (설정 앱에서 바꾸기)"
                    font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
                StyledText { anchors.verticalCenter: parent.verticalCenter; visible: root.lockStatus !== ""; text: "• " + root.lockStatus
                    font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
            }

            GridView {
                id: grid
                x: 14
                y: info.y + info.height + 12
                width: parent.width - 28
                height: parent.height - y - 14
                clip: true
                readonly property int cols: Math.max(2, Math.floor(width / 270))
                cellWidth: width / cols
                cellHeight: cellWidth * 0.62
                model: root.shownImages
                delegate: Item {
                    id: cell
                    required property var modelData
                    readonly property bool current: modelData.path === root.currentPath
                    width: grid.cellWidth
                    height: grid.cellHeight
                    WallpaperThumbnail { id: thumb; path: cell.modelData.path; size: Qt.size(Math.round(grid.cellWidth * 1.5), Math.round(grid.cellHeight * 1.5)) }
                    Rectangle {
                        id: frame
                        anchors.fill: parent
                        anchors.margins: 6
                        radius: Appearance.rounding.normal
                        color: Appearance.colors.colLayer1
                        border.width: cell.current ? 3 : 0
                        border.color: Appearance.colors.colPrimary
                        clip: true
                        scale: ma.pressed ? 0.97 : ma.containsMouse ? 1.02 : 1
                        Behavior on scale { NumberAnimation { duration: 150 } }
                        Image {
                            anchors.fill: parent
                            anchors.margins: cell.current ? 3 : 0
                            source: thumb.source
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width; height: 28
                            color: ColorUtils.transparentize("#000000", 0.45)
                            visible: ma.containsMouse || cell.current
                            StyledText { x: 10; width: parent.width - 20; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight
                                text: cell.modelData.name; font.pixelSize: Appearance.font.pixelSize.smaller; color: "#ffffff" }
                        }
                        MaterialSymbol {
                            visible: cell.current
                            anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 8
                            text: "check_circle"; fill: 1; iconSize: 24; color: Appearance.colors.colPrimary
                        }
                    }
                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: lib.setWallpaper(cell.modelData.path)
                    }
                }
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                StyledText {
                    anchors.centerIn: parent
                    visible: !lib.scanning && root.shownImages.length === 0
                    text: "그림이 없어요. 설정 앱 > 테마 에서 배경화면 폴더를 고르세요"
                    color: Appearance.colors.colSubtext
                }
            }
        }
    }
}

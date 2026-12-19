// end4 설정 앱 (modules/settings)의 YASB 이식본. GPL-3.0
// 오른쪽 사이드바 배너의 톱니바퀴나 단축키(기본 Ctrl+Alt+I)로 연다. 바꾸면 바로 적용되고 end4\settings.ini 에 저장된다.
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
        property string hotkey: "ctrl+alt+i"
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0
    readonly property var cfg: Config.store
    readonly property string wallpaperPath: Config.store.wallpaperCurrent !== "" ? String(Config.store.wallpaperCurrent).split("/").join("\\")
        : Environment.value("APPDATA") + "\\Microsoft\\Windows\\Themes\\TranscodedWallpaper"
    readonly property string idleHelper: Environment.value("APPDATA") + "\\Astur\\idlewatch.exe"

    WindowsTheme { id: winTheme }
    Process { id: runner; shell: true }

    // ---- 작업 표시줄 숨기기 / Astur 워크스페이스 모드 (설정 값이 바뀌거나 YASB 가 켜질 때 적용)
    readonly property string taskbarExe: Environment.value("APPDATA") + "\\Astur\\hidetaskbar.exe"
    Process { id: tbWatch; shell: false }                       // 숨기는 동안 계속 도는 감시 (YASB 가 꺼지면 스스로 되살리고 끝난다)
    Process { id: tbShow; shell: false }
    Process { id: tbBuild; shell: true; timeout: 60000; onFinished: root.applyTaskbar() }
    property int tbBuilds: 0
    function applyTaskbar() {
        if (!root.primary) return
        if (!FileStore.exists(root.taskbarExe)) {
            // 도우미가 없으면 한 번 만들어 본다 (helpers\hidetaskbar.cs -> %APPDATA%\Astur\hidetaskbar.exe). 3번까지만
            const csc = Environment.value("WINDIR") + "\\Microsoft.NET\\Framework64\\v4.0.30319\\csc.exe"
            if (root.tbBuilds >= 3 || !FileStore.exists(csc)) return
            root.tbBuilds++
            const dir = Environment.value("APPDATA") + "\\Astur"
            tbBuild.command = 'if not exist "' + dir + '" mkdir "' + dir + '" & "' + csc + '" /nologo /target:winexe "/out:' + root.taskbarExe + '" "' + FileStore.resolve("helpers\\hidetaskbar.cs") + '"'
            tbBuild.run()
            return
        }
        if (root.cfg.hideTaskbar) {
            if (!tbWatch.running) { tbWatch.command = [root.taskbarExe]; tbWatch.run() }
        } else {
            if (tbWatch.running) tbWatch.kill()
            tbShow.command = [root.taskbarExe, "show"]
            tbShow.run()
        }
    }
    Process { id: asturSet; shell: false }
    function applyAstur() {
        if (!root.primary) return
        const mode = root.cfg.asturWorkspaceMode === "shared" ? "shared" : "per_monitor"
        asturSet.command = ["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-WindowStyle", "Hidden",
                            "-File", FileStore.resolve("helpers\\astur-set.ps1"), "-Key", "workspace_mode", "-Value", mode]
        asturSet.run()
    }
    Connections { target: Config.store
        function onHideTaskbarChanged() { root.applyTaskbar() }
        function onAsturWorkspaceModeChanged() { root.applyAstur() } }
    Timer { interval: 4000; running: root.primary; onTriggered: { root.applyTaskbar(); root.applyAstur() } }
    AudioOutput { id: audioOut }
    // 스펙트럼 장치 선택지: Windows 기본 + 지금 쓸 수 있는 출력 장치 (이미 골라 둔 장치가 목록에 없어도 남겨 둔다)
    readonly property var audioDeviceOptions: {
        const list = [{ v: "auto", t: "Windows 기본 장치" }]
        const seen = {}
        for (const d of (audioOut.devices || [])) { if (!seen[d.name]) { seen[d.name] = true; list.push({ v: d.name, t: d.name }) } }
        const cur = root.cfg.audioSource
        if (cur !== "auto" && cur !== "" && !seen[cur]) list.push({ v: cur, t: cur + " (연결 안 됨)" })
        return list
    }

    Instantiator {
        model: root.primary && root.settings.hotkey !== "" ? 1 : 0
        delegate: Hotkey { keys: root.settings.hotkey; onActivated: root.toggle() }
    }
    Connections {
        target: GlobalStates
        function onSettingsRequested() { if (root.primary) root.open() }
    }
    function toggle() { if (win.visible) win.visible = false; else open() }
    function open() {
        const s = root.Screen
        win.x = Math.round(s.virtualX + (s.width - win.width) / 2)
        win.y = Math.round(s.virtualY + (s.height - win.height) / 2)
        win.visible = true
        win.requestActivate()
    }

    // 바 모양을 바꾸면 config.yaml 의 margin 도 맞춘다 (hug 는 0, 나머지는 5)
    function setBarStyle(style) {
        Config.store.barStyle = style
        // config.yaml 을 고치면 YASB 가 설정을 다시 읽으며 위젯을 새로 만든다. 그 전에 설정 값을 파일에 확실히 써 둔다
        Config.store.sync()
        const m = style === "hug" ? 0 : 5
        const text = FileStore.read("config.yaml")
        if (text === "") return
        const out = text.replace(/(margin:[^\n]*\n\s*top:\s*)\d+([^\n]*\n\s*left:\s*)\d+([^\n]*\n\s*right:\s*)\d+/, "$1" + m + "$2" + m + "$3" + m)
        if (out !== text) FileStore.write("config.yaml", out)
    }


    // ================================================================ 프리셋
    // 내 프리셋: end4\presets\<이름>.json + 그 때의 배경화면 복사본. 목록은 end4\presets\index.json
    // 온라인: github.com/pctrade/end4-pCpresets (end4-pC 프리셋 모음). 색·투명도·바·독·바탕화면 위젯과 배경화면을 옮겨 온다
    readonly property var presetKeys: ["seedColor", "schemeVariant", "darkMode", "backgroundTransparency", "contentTransparency",
        "barStyle", "barGroupColor", "barShowBackground", "barVisualizer", "barVizBands", "barVizHeight", "barVizWidth", "barVizSensitivity", "barVizFps", "resourcesStyle", "clock24h", "dockPinned", "dockIconSize",
        "desktopClock", "desktopClockStyle", "desktopWeather", "desktopMedia", "desktopResources", "autoColorFromWallpaper", "wallpaperAnimation",
        "desktopCalendar", "desktopNotes", "desktopTodo", "desktopTimers", "desktopWorldClock", "desktopWorldZones", "desktopVisualizer",
        "desktopUserCard", "desktopImages", "desktopCustomText", "desktopCustomTextValue", "desktopWidgetsJson", "desktopWidgetsLocked",
        "screenFrame", "screenFrameThickness",
        "desktopCustomTextFont", "desktopCustomTextSize", "desktopCustomTextAlign", "desktopCustomTextColor", "desktopCustomTextShadow",
        "desktopClockColor", "desktopClockShowDate", "desktopClockFont", "desktopClockFontSize", "desktopClockFontWeight", "desktopClockVertical",
        "desktopClockPixelVertical", "desktopClockDailyVariant", "desktopClockCookieSides", "desktopClockCookieDate", "desktopClockOnlyLocked",
        "desktopMediaSize", "desktopMediaShape", "desktopMediaControls", "desktopMediaTitles", "desktopWeatherSize", "desktopResourcesVertical",
        "desktopVisualizerStyle", "desktopVisualizerHeight", "desktopVisualizerRing", "desktopVisualizerSensitivity", "desktopVisualizerFps",
        "desktopSticker", "desktopStickerPath", "desktopStickerSize", "desktopStickerRotation", "desktopStickerOutlineColor", "desktopStickerOutlineWidth",
        "desktopCustomImage", "desktopCustomImagePath", "desktopCustomImageShape", "desktopCustomImageSize",
        "desktopImageCard", "desktopImageCardPath", "desktopImageCardSize", "desktopBlurWidgets", "desktopWidgetBlur", "desktopWidgetShadow",
        "desktopMediaLyrics", "desktopWidgetScale", "desktopTimersVertical", "desktopCalendarSize", "desktopUserCardSize", "desktopUserAvatar", "desktopUserBanner",
        "desktopWorldClockSize", "desktopWorldClockCount", "desktopWorldClockVertical", "desktopClockFontWidth", "desktopClockFontRound",
        "desktopCookieDial", "desktopCookieHourHand", "desktopCookieMinuteHand", "desktopCookieSecondHand", "desktopCookieDateStyle",
        "desktopCookieHourMarks", "desktopCookieTimeIndicators", "desktopCookieRotate", "desktopCookieSine", "desktopClockQuote", "desktopClockQuoteText",
        "desktopClockQuoteFollow", "desktopClockStyleLocked", "desktopGlass", "bgBlurSplit", "bgBlurSide", "bgCollage", "bgCollageTree", "bgCollageDir",
        "bgCollageGap", "bgCollageMargin", "bgCollageRadius", "lockWallpaper",
        "bgBlur", "bgBlurRadius", "bgCentered", "bgCenteredShape", "bgCenteredSize", "bgCenteredColor", "bgCenteredOnlyLocked", "bgCenteredImage"]
    readonly property string presetDir: Environment.value("LOCALAPPDATA") + "\\YASB\\end4-presets"
    property var localPresets: { try { return JSON.parse(FileStore.read("end4\\presets\\index.json") || "[]") } catch (e) { return [] } }
    property string presetStatus: ""
    property var onlinePresets: []
    property bool onlineLoading: false

    function safeName(n) { return String(n).trim().replace(/[\\/:*?"<>|]/g, "_") }
    function savePreset(name) {
        name = safeName(name)
        if (name === "") { presetStatus = "이름을 넣어 주세요"; return }
        const cfg = {}
        for (const k of presetKeys) cfg[k] = Config.store[k]
        const wallCopy = presetDir + "\\local\\" + name + ".jpg"
        FileStore.write("end4\\presets\\" + name + ".json", JSON.stringify({ version: 1, name: name, config: cfg, wallpaper: wallCopy }, null, 2))
        const list = localPresets.filter(n => n !== name); list.unshift(name)
        FileStore.write("end4\\presets\\index.json", JSON.stringify(list))
        localPresets = list
        // 지금 배경화면 복사본도 함께 둔다
        runner.command = 'if not exist "' + presetDir + '\\local" mkdir "' + presetDir + '\\local" & copy /Y "' + root.wallpaperPath + '" "' + wallCopy + '"'
        runner.run()
        presetStatus = "'" + name + "' 저장함"
    }
    // 바 모양(barStyle)은 config.yaml 을 고쳐 YASB 를 다시 읽게 하므로 맨 마지막에, 배경화면·색이 다 바뀐 뒤에 한다.
    // 중간에 다시 읽으면 배경화면 받기·색 뽑기가 끊기고 독 같은 창이 제자리를 못 찾는다.
    property string pendingBarStyle: ""
    Timer { id: barStyleTimer; interval: 5000; onTriggered: { if (root.pendingBarStyle !== "") { const st = root.pendingBarStyle; root.pendingBarStyle = ""; root.setBarStyle(st) } } }
    function applyConfig(cfg) {
        for (const k in cfg) {
            if (presetKeys.indexOf(k) < 0) continue
            if (k === "barStyle") {
                if (cfg[k] !== Config.store.barStyle) { Config.store.barStyle = cfg[k]; pendingBarStyle = cfg[k]; barStyleTimer.restart() }
            }
            else Config.store[k] = cfg[k]
        }
        Config.store.sync()
        winTheme.setDark(Config.store.darkMode)
    }
    function applyLocal(name) {
        let d = null
        try { d = JSON.parse(FileStore.read("end4\\presets\\" + name + ".json")) } catch (e) { d = null }
        if (!d) { presetStatus = "프리셋을 못 읽었어요"; return }
        applyConfig(d.config || {})
        if (d.wallpaper && FileStore.exists(d.wallpaper)) GlobalStates.applyWallpaperRequested(d.wallpaper, d.config && d.config.seedColor ? d.config.seedColor : "")
        presetStatus = "'" + name + "' 적용함"
    }
    function removeLocal(name) {
        const list = localPresets.filter(n => n !== name)
        FileStore.write("end4\\presets\\index.json", JSON.stringify(list))
        localPresets = list
    }

    function http(url, done) {
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE) return
            let d = null
            try { d = JSON.parse(x.responseText) } catch (e) { d = null }
            done(x.status, d)
        }
        x.open("GET", url)
        x.send()
    }
    readonly property string presetRepo: "https://raw.githubusercontent.com/pctrade/end4-pCpresets/main/presets/"
    function loadOnline() {
        onlineLoading = true
        presetStatus = ""
        http("https://api.github.com/repos/pctrade/end4-pCpresets/git/trees/main?recursive=1", (st, d) => {
            onlineLoading = false
            if (st !== 200 || !d || !d.tree) { presetStatus = st === 403 ? "GitHub 요청 한도에 걸렸어요. 한 시간 뒤 다시" : "목록을 못 받았어요 (" + st + ")"; return }
            const names = []
            for (const t of d.tree) {
                const m = String(t.path).match(/^presets\/([^\/]+)\/([^\/]+)\.json$/)
                if (m && m[1] === m[2]) names.push(m[1])
            }
            onlinePresets = names.sort((a, b) => a.localeCompare(b))
        })
    }
    // end4 설정 이름 -> 이 이식판 설정
    // 원본 프리셋을 만든 사람의 화면 크기 짐작: 1920x1080 을 바탕으로, 켜진 위젯이 그보다 밖에 있으면 넓힌다
    // (위젯 크기는 원본과 같은 칸 132x120, 사이 12 로 계산. 화면 바닥에 붙는 소리 막대는 뺀다)
    function baseOf(w) {
        const grid = (m, d) => { const r = String(m || "").match(/^(\d+)x(\d+)$/); const a = r ? [+r[1], +r[2]] : d
            return [a[1] * 132 + (a[1] - 1) * 12, a[0] * 120 + (a[0] - 1) * 12] }
        const sz = (k, o) => {
            switch (k) {
            case "clock": {
                if (o.style === "pixel") return (o.pixel || {}).orientation === "vertical" ? [276, 264] : [420, 150]
                if (o.style === "cookie") return [230, 230]
                if (o.style === "daily") { const v = (o.daily || {}).variant; return v === "bold" ? [300, 260] : v === "script" ? [320, 260] : v === "morning" ? [320, 300] : [330, 480] }
                const f = ((o.digital || {}).font) || {}; const z = f.size || 90
                return [z * 2.8, z * ((o.digital || {}).vertical ? 1.7 : 1.05) + ((o.digital || {}).showDate ? z * 0.3 : 0)]
            }
            case "weather": case "media": return grid(o.sizeMode, [1, 3])
            case "calendar": case "userCard": return grid(o.sizeMode, [2, 2])
            case "imageCard": return grid(o.sizeMode, [2, 2])
            case "notes": case "todo": case "images": return [276, 252]
            case "timers": case "resources": return o.vertical ? [132, 384] : [420, 120]
            case "worldClock": { const n = Math.max(1, Math.min(4, o.clockCount || 4)); return o.sizeMode === "4x1" ? (o.vertical ? [132, n * 132] : [n * 144, 120]) : [276, 252] }
            case "customImage": case "sticker": return [o.size || 200, o.size || 200]
            case "customText": { const fz = o.fontSize || 48; return [String(o.content || "").length * fz * 0.55, fz * 1.4] }
            default: return [0, 0]
            }
        }
        let bw = 1920, bh = 1080
        for (const k in w) {
            const o = w[k]
            if (!o || o.enable !== true || k === "visualizer" || typeof o.x !== "number") continue
            const d = sz(k, o)
            bw = Math.max(bw, o.x + d[0] + 12)
            bh = Math.max(bh, o.y + d[1] + 12)
        }
        return { w: Math.round(bw), h: Math.round(bh) }
    }
    function mapOnline(j) {
        const cfg = {}
        const ap = j.appearance || {}
        const tr = ap.transparency || {}
        if (tr.enable === false) { cfg.backgroundTransparency = 0; cfg.contentTransparency = 1 }
        else {
            if (typeof tr.backgroundTransparency === "number") cfg.backgroundTransparency = Math.min(0.5, Math.max(0, tr.backgroundTransparency))
            if (typeof tr.contentTransparency === "number") cfg.contentTransparency = Math.min(1, Math.max(0.3, 1 - tr.contentTransparency * 0.5))
        }
        const pal = ap.palette || {}
        const t = String(pal.type || "auto")
        cfg.schemeVariant = t.indexOf("monochrome") >= 0 ? "monochrome" : t.indexOf("neutral") >= 0 ? "neutral"
            : t.indexOf("vibrant") >= 0 ? "vibrant" : (t.indexOf("expressive") >= 0 || t.indexOf("fruit") >= 0 || t.indexOf("rainbow") >= 0) ? "expressive"
            : (t.indexOf("content") >= 0 || t.indexOf("fidelity") >= 0) ? "content" : t.indexOf("tonal") >= 0 ? "tonalspot" : "auto"
        const bar = j.bar || {}
        const mid = (bar.layouts || {}).middleLayout
        if (Array.isArray(mid) && mid.indexOf("visualizer") >= 0) cfg.barVisualizer = true
        if (bar.showBackground === false) cfg.barStyle = "islands"
        else if (bar.cornerStyle === 1) cfg.barStyle = "float"
        else if (bar.cornerStyle !== undefined) cfg.barStyle = "hug"
        if (["layer1", "primaryContainer", "secondaryContainer", "surfaceContainer"].indexOf(bar.groupColor) >= 0) cfg.barGroupColor = bar.groupColor
        const dock = j.dock || {}
        if (typeof dock.pinnedOnStartup === "boolean") cfg.dockPinned = dock.pinnedOnStartup
        // 바탕화면 위젯: 켜짐, 위치, 시계 모양, 문구, 세계 시계 도시
        const bg = j.background || {}
        const w = bg.widgets || {}
        const map = { clock: "desktopClock", weather: "desktopWeather", media: "desktopMedia", resources: "desktopResources",
                      calendar: "desktopCalendar", notes: "desktopNotes", todo: "desktopTodo", timers: "desktopTimers",
                      worldClock: "desktopWorldClock", visualizer: "desktopVisualizer", userCard: "desktopUserCard",
                      images: "desktopImages", customText: "desktopCustomText", sticker: "desktopSticker",
                      customImage: "desktopCustomImage", imageCard: "desktopImageCard" }
        const posKey = { worldClock: "worldclock", userCard: "usercard", customText: "customtext", customImage: "customimage", imageCard: "imagecard" }
        const pos = {}
        cfg.desktopWidgetScale = 0
        // 프리셋에 없거나 꺼진 위젯은 끈다 (그대로 두면 이전 위젯이 남아 겹친다)
        // 위치는 원본(1920x1080 기준) 좌표라서 _base 를 붙여 두고, 바탕화면 위젯이 지금 화면 크기에 맞춰 늘린다
        if (bg.widgets) {
            for (const k in map) {
                const o = w[k]
                cfg[map[k]] = !!(o && o.enable === true)
                if (o && typeof o.x === "number" && typeof o.y === "number") pos[posKey[k] || k] = { x: Math.round(o.x), y: Math.round(o.y), z: typeof o.z === "number" ? o.z : 0 }
            }
            pos._base = baseOf(w)
            // 배경화면 이름에 1920x1200 같은 크기가 있으면 그 화면에서 만든 것으로 본다
            const wm = String(bg.wallpaperPath || "").match(/(\d{3,4})x(\d{3,4})/)
            if (wm) { pos._base.w = Math.max(pos._base.w, +wm[1]); pos._base.h = Math.max(pos._base.h, +wm[2]) }
            cfg.desktopWidgetsJson = JSON.stringify(pos)
        }
        const num = (v, lo, hi) => typeof v === "number" ? Math.max(lo, Math.min(hi, v)) : undefined
        const colorName = (v) => !v ? "" : String(v)
        const sizeMode = (v) => /^\d+x\d+$/.test(String(v || "")) ? String(v) : undefined
        const setIf = (k, v) => { if (v !== undefined && v !== null) cfg[k] = v }
        // 시계
        const ck = w.clock || {}
        if (ck.style) cfg.desktopClockStyle = ["cookie", "pixel", "daily"].indexOf(ck.style) >= 0 ? ck.style : "digital"
        if (ck.daily && ck.daily.variant) cfg.desktopClockDailyVariant = ["badge", "morning", "script", "bold"].indexOf(ck.daily.variant) >= 0 ? ck.daily.variant : "badge"
        if (ck.color !== undefined) cfg.desktopClockColor = colorName(ck.color)
        if (typeof ck.showOnlyWhenLocked === "boolean") cfg.desktopClockOnlyLocked = ck.showOnlyWhenLocked
        const dg = ck.digital || {}
        const df = dg.font || dg
        if (typeof df.family === "string") cfg.desktopClockFont = df.family
        if (cfg.desktopClockStyle === "pixel") cfg.desktopClockFontSize = 110
        else setIf("desktopClockFontSize", num(df.size !== undefined ? Math.round(df.size) : undefined, 32, 400))
        setIf("desktopClockFontWidth", num(df.width !== undefined ? Math.round(df.width) : undefined, 25, 151))
        setIf("desktopClockFontRound", num(df.roundness !== undefined ? Math.round(df.roundness) : undefined, 0, 100))
        setIf("desktopClockFontWeight", num(df.weight !== undefined ? Math.round(df.weight) : undefined, 100, 1000))
        if (typeof dg.showDate === "boolean") cfg.desktopClockShowDate = dg.showDate
        if (typeof dg.vertical === "boolean") cfg.desktopClockVertical = dg.vertical
        if (ck.pixel && ck.pixel.orientation) cfg.desktopClockPixelVertical = ck.pixel.orientation === "vertical"
        const co = ck.cookie || {}
        setIf("desktopClockCookieSides", num(co.sides, 3, 30))
        cfg.desktopClockCookieDate = true
        const pick = (v, list, d) => list.indexOf(v) >= 0 ? v : d
        if (co.dialNumberStyle !== undefined) cfg.desktopCookieDial = pick(co.dialNumberStyle, ["none", "dots", "full", "numbers"], "none")
        if (co.hourHandStyle !== undefined) cfg.desktopCookieHourHand = pick(co.hourHandStyle, ["fill", "hollow", "classic", "hide"], "fill")
        if (co.minuteHandStyle !== undefined) cfg.desktopCookieMinuteHand = pick(co.minuteHandStyle, ["bold", "medium", "thin", "classic", "hide"], "medium")
        if (co.secondHandStyle !== undefined) cfg.desktopCookieSecondHand = pick(co.secondHandStyle, ["dot", "line", "classic", "hide"], "dot")
        if (co.dateStyle !== undefined) cfg.desktopCookieDateStyle = pick(co.dateStyle, ["bubble", "border", "rect", "hide"], "bubble")
        if (typeof co.hourMarks === "boolean") cfg.desktopCookieHourMarks = co.hourMarks
        if (typeof co.timeIndicators === "boolean") cfg.desktopCookieTimeIndicators = co.timeIndicators
        if (typeof co.constantlyRotate === "boolean") cfg.desktopCookieRotate = co.constantlyRotate
        if (typeof co.useSineCookie === "boolean") cfg.desktopCookieSine = co.useSineCookie
        const qt = ck.quote || {}
        cfg.desktopClockQuote = qt.enable === true
        cfg.desktopClockQuoteText = String(qt.text || "")
        cfg.desktopClockQuoteFollow = qt.followClock === true
        cfg.desktopClockStyleLocked = ["cookie", "digital", "pixel", "daily"].indexOf(ck.styleLocked) >= 0 ? ck.styleLocked : ""
        // 문구
        const ct = w.customText || {}
        if (ct.content) cfg.desktopCustomTextValue = String(ct.content).trim()
        if (typeof ct.fontFamily === "string") cfg.desktopCustomTextFont = ct.fontFamily
        setIf("desktopCustomTextSize", num(ct.fontSize !== undefined ? Math.round(ct.fontSize) : undefined, 16, 160))
        if (["left", "center", "right"].indexOf(ct.alignment) >= 0) cfg.desktopCustomTextAlign = ct.alignment
        if (ct.color !== undefined) cfg.desktopCustomTextColor = colorName(ct.color)
        if (typeof ct.shadow === "boolean") cfg.desktopCustomTextShadow = ct.shadow
        // 미디어 / 날씨 / 사용량
        const md = w.media || {}
        setIf("desktopMediaSize", sizeMode(md.sizeMode))
        if (typeof md.backgroundShape === "string" && md.backgroundShape !== "") cfg.desktopMediaShape = md.backgroundShape
        if (typeof md.showControls === "boolean") cfg.desktopMediaControls = md.showControls
        if (typeof md.showTitles === "boolean") cfg.desktopMediaTitles = md.showTitles
        if (typeof md.showLyrics === "boolean") cfg.desktopMediaLyrics = md.showLyrics
        setIf("desktopCalendarSize", sizeMode((w.calendar || {}).sizeMode))
        setIf("desktopUserCardSize", sizeMode((w.userCard || {}).sizeMode))
        const wc = w.worldClock || {}
        if (wc.sizeMode) cfg.desktopWorldClockSize = wc.sizeMode === "4x1" ? "4x1" : "2x2"
        setIf("desktopWorldClockCount", num(wc.clockCount, 1, 4))
        if (typeof wc.vertical === "boolean") cfg.desktopWorldClockVertical = wc.vertical
        if ((w.timers || {}).vertical !== undefined) cfg.desktopTimersVertical = w.timers.vertical === true || w.timers.vertical === "true"
        setIf("desktopWeatherSize", sizeMode((w.weather || {}).sizeMode))
        if ((w.resources || {}).vertical !== undefined) cfg.desktopResourcesVertical = w.resources.vertical === true || w.resources.vertical === "true"
        // 소리 막대
        const vz = w.visualizer || {}
        if (vz.style) cfg.desktopVisualizerStyle = ["bars", "mirror", "dots", "wave", "aurora", "ring"].indexOf(vz.style) >= 0 ? vz.style : vz.style === "line" ? "wave" : "bars"
        setIf("desktopVisualizerHeight", num(vz.height !== undefined ? Math.round(vz.height) : undefined, 60, 400))
        setIf("desktopVisualizerRing", num(vz.ringSize !== undefined ? Math.round(vz.ringSize) : undefined, 160, 800))
        setIf("desktopVisualizerSensitivity", num(vz.sensitivity, 0.5, 3))
        // 스티커 / 모양 사진 / 사진 카드 (그림 파일은 받아 온 뒤 경로를 넣는다)
        const st = w.sticker || {}
        setIf("desktopStickerSize", num(st.size !== undefined ? Math.round(st.size) : undefined, 60, 600))
        setIf("desktopStickerRotation", num(st.rotation, -45, 45))
        if (/^#[0-9a-fA-F]{6,8}$/.test(String(st.outlineColor || ""))) cfg.desktopStickerOutlineColor = st.outlineColor
        setIf("desktopStickerOutlineWidth", num(st.outlineWidth, 0, 20))
        const ci = w.customImage || {}
        if (typeof ci.shape === "string" && ci.shape !== "") cfg.desktopCustomImageShape = ci.shape
        setIf("desktopCustomImageSize", num(ci.size !== undefined ? Math.round(ci.size) : undefined, 80, 600))
        setIf("desktopImageCardSize", sizeMode((w.imageCard || {}).sizeMode))
        // 위젯 유리 바탕 / 그림자
        if (typeof w.blurWidgets === "boolean") cfg.desktopBlurWidgets = w.blurWidgets
        setIf("desktopWidgetBlur", num(w.blurRadius !== undefined ? Math.round(w.blurRadius) : undefined, 8, 64))
        if (typeof w.shadow === "boolean") cfg.desktopWidgetShadow = w.shadow
        cfg.desktopGlass = !!(w.glass && w.glass.enable === true)
        // 배경화면 바꾸는 효과: 원본 셰이더 이름을 YASB 가 가진 효과로
        if (typeof bg.wallpaperAnimation === "string" && bg.wallpaperAnimation !== "") {
            const a = bg.wallpaperAnimation.toLowerCase()
            cfg.wallpaperAnimation = a.indexOf("circle") >= 0 || a === "ripple" || a === "magic" ? "circle"
                : a === "stripes" || a === "shatter" ? "split" : a === "pixelate" || a === "dissolve" || a === "glitch" || a === "crt" ? "diamond" : "slide_top"
        }
        cfg.bgBlurSplit = ["25", "50"].indexOf(String(bg.splitRatio)) >= 0 ? String(bg.splitRatio) : "100"
        cfg.bgBlurSide = bg.splitSide === "right" ? "right" : "left"
        // 콜라주
        const col = bg.collage || {}
        cfg.bgCollage = col.enable === true
        cfg.bgCollageTree = typeof col.tree === "string" ? col.tree : col.tree ? JSON.stringify(col.tree) : ""
        setIf("bgCollageGap", num(col.gap, 0, 200))
        setIf("bgCollageMargin", num(col.margin, 0, 200))
        setIf("bgCollageRadius", num(col.radius, 0, 200))
        // 배경화면 효과
        if (typeof bg.showBlur === "boolean") cfg.bgBlur = bg.showBlur
        setIf("bgBlurRadius", num(bg.blurRadius !== undefined ? Math.round(bg.blurRadius) : undefined, 4, 64))
        if (typeof bg.centeredWallpaper === "boolean") cfg.bgCentered = bg.centeredWallpaper
        if (typeof bg.centeredWallpaperShape === "string" && bg.centeredWallpaperShape !== "") cfg.bgCenteredShape = bg.centeredWallpaperShape
        setIf("bgCenteredSize", num(bg.centeredWallpaperSize !== undefined ? Math.round(bg.centeredWallpaperSize) : undefined, 200, 1600))
        if (typeof bg.centeredWallpaperColor === "string" && bg.centeredWallpaperColor !== "") cfg.bgCenteredColor = bg.centeredWallpaperColor
        if (typeof bg.centeredWallpaperOnlyWhenLocked === "boolean") cfg.bgCenteredOnlyLocked = bg.centeredWallpaperOnlyWhenLocked
        cfg.bgCenteredImage = ""
        // 프리셋 폴더에서 받아 올 그림들: [설정 키, 파일 이름]
        const assets = []
        const fileName = (v) => String(v || "").split(/[\/\\]/).pop()
        if (st.enable && fileName(st.path) !== "") assets.push(["desktopStickerPath", fileName(st.path)])
        if (ci.enable && fileName(ci.path) !== "") assets.push(["desktopCustomImagePath", fileName(ci.path)])
        if ((w.imageCard || {}).enable && fileName(w.imageCard.path) !== "") assets.push(["desktopImageCardPath", fileName(w.imageCard.path)])
        if (bg.centeredWallpaper && fileName(bg.centeredWallpaperImage) !== "") assets.push(["bgCenteredImage", fileName(bg.centeredWallpaperImage)])
        // 콜라주 그림들 (경로는 넣지 않고 파일만 받는다: bgCollageDir 에서 찾는다)
        if (cfg.bgCollage && cfg.bgCollageTree !== "") {
            try {
                const walk = (n) => { if (!n) return; const img = fileName(n.img || n.image || n.src); if (img !== "") assets.push(["", img])
                    for (const c of (n.children || [n.a, n.b, n.first, n.second, n.left, n.right])) if (c) walk(c) }
                walk(JSON.parse(cfg.bgCollageTree))
            } catch (e) {}
        }
        if (w.worldClock && Array.isArray(w.worldClock.timezones) && w.worldClock.timezones.length) cfg.desktopWorldZones = w.worldClock.timezones.join(",")
        if (typeof bg.widgetsLocked === "boolean") cfg.desktopWidgetsLocked = bg.widgetsLocked
        if (bar.showFrame === true && typeof bar.frameThickness === "number") { cfg.screenFrame = true; cfg.screenFrameThickness = Math.max(2, Math.min(16, bar.frameThickness)) }
        else if (bar.showFrame === false) cfg.screenFrame = false
        return { cfg: cfg, assets: assets, accent: /^#[0-9a-fA-F]{6}$/.test(pal.accentColor || "") ? pal.accentColor : "",
                 wallpaper: String(((j.background || {}).wallpaperPath) || "").split(/[\/\\]/).pop() }
    }
    Process {
        id: dl
        shell: true
        timeout: 180000
        property string target: ""
        property string accent: ""
        property var assets: []     // [설정 키, 받은 파일 경로]
        onFinished: root.finishDownload()
        onFailed: (error) => { root.finishDownload(); root.presetStatus = "일부 파일을 못 받았어요: " + error }
    }
    Timer { id: reassetTimer; interval: 120; property var assets: []; onTriggered: { for (const a of assets) Config.store[a[0]] = a[1] } }
    function finishDownload() {
        // 받은 그림만 경로를 넣고, 못 받은 것은 비운다 (지난 프리셋 그림이 남지 않게)
        // 설정을 먼저 적용할 때 이미 같은 경로가 들어가 있어서(그때는 파일이 아직 없어 그림 읽기가 실패했다), 같은 값을 다시 넣어도
        // 바뀐 게 없어 그림이 다시 읽히지 않았다. 잠깐 비웠다가 다시 넣는다. 같은 파일 이름에 내용만 바뀐 경우도 이렇게 다시 읽힌다.
        const fresh = []
        for (const a of dl.assets) if (a[0] !== "") { fresh.push([a[0], FileStore.exists(a[1]) ? a[1] : ""]); Config.store[a[0]] = "" }
        reassetTimer.assets = fresh
        reassetTimer.restart()
        if (dl.target !== "" && FileStore.exists(dl.target)) GlobalStates.applyWallpaperRequested(dl.target, dl.accent)
        else if (dl.accent !== "") Config.store.seedColor = dl.accent
        presetStatus = "적용함"
    }
    function applyOnline(name) {
        presetStatus = "'" + name + "' 받는 중..."
        http(presetRepo + encodeURIComponent(name) + "/" + encodeURIComponent(name) + ".json", (st, j) => {
            if (st !== 200 || !j) { presetStatus = "프리셋을 못 받았어요 (" + st + ")"; return }
            const m = mapOnline(j)
            // meta.json 의 사용자 카드 사진·배너도 받는다
            http(presetRepo + encodeURIComponent(name) + "/meta.json", (st2, meta) => {
                const fileName = (v) => String(v || "").split(/[\/\\]/).pop()
                m.cfg.desktopUserAvatar = ""
                m.cfg.desktopUserBanner = ""
                m.cfg.lockWallpaper = ""
                if (st2 === 200 && meta) {
                    if (fileName(meta.lockWall) !== "") m.assets.push(["lockWallpaper", fileName(meta.lockWall)])
                    if (fileName(meta.avatar) !== "") m.assets.push(["desktopUserAvatar", fileName(meta.avatar)])
                    if (fileName(meta.banner) !== "") m.assets.push(["desktopUserBanner", fileName(meta.banner)])
                }
                root.applyOnlineMapped(name, m)
            })
        })
    }
    function applyOnlineMapped(name, m) {
        {
            const dir = presetDir + "\\" + safeName(name)
            m.cfg.bgCollageDir = dir
            applyConfig(m.cfg)
            const base = presetRepo + encodeURIComponent(name) + "/"
            const get = (file, out) => ' & curl.exe -sSLf -o "' + out + '" "' + base + encodeURIComponent(file) + '"'
            let cmd = 'if not exist "' + dir + '" mkdir "' + dir + '"'
            dl.target = m.wallpaper !== "" ? dir + "\\" + m.wallpaper : ""
            dl.accent = m.accent
            if (dl.target !== "") cmd += get(m.wallpaper, dl.target)
            const list = []
            for (const a of (m.assets || [])) {
                const out = dir + "\\" + a[1]
                cmd += get(a[1], out)
                // webp·avif·heic 는 Qt 가 못 읽을 수 있어 png 로 바꿔 둔다
                if (/\.(webp|avif|heic)$/i.test(a[1])) {
                    const png = out.replace(/\.[^.\\]+$/, "") + ".png"
                    cmd += ' & powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + FileStore.resolve("helpers\\convert-image.ps1") + '" "' + out + '" "' + png + '"'
                    list.push([a[0], png])
                } else list.push([a[0], out])
            }
            dl.assets = list
            cmd += " & exit /b 0"
            presetStatus = "'" + name + "' 배경화면 받는 중..."
            dl.command = cmd
            dl.run()
        }
    }

    property string page: "theme"
    readonly property var pages: [
        { k: "theme", i: "palette", t: "테마" },
        { k: "presets", i: "star", t: "프리셋" },
        { k: "bar", i: "toolbar", t: "바" },
        { k: "sidebar", i: "view_sidebar", t: "사이드바·알림" },
        { k: "desktop", i: "dock", t: "독·바탕화면" },
        { k: "lock", i: "lock", t: "잠금 화면" },
        { k: "ai", i: "neurology", t: "AI" },
        { k: "about", i: "info", t: "정보" }
    ]

    // ---------------------------------------------------------------- 설정 줄 부품 (자기 속성만 쓴다)
    component Section: StyledText {
        topPadding: 14
        bottomPadding: 2
        font.pixelSize: Appearance.font.pixelSize.normal
        font.weight: Font.DemiBold
        color: Appearance.colors.colPrimary
    }
    component Row2: Rectangle {
        id: r2
        property string title
        property string desc: ""
        default property alias control: holder.data
        width: parent ? parent.width : 0
        implicitHeight: Math.max(56, textCol.implicitHeight + 20, holder.height + 20)
        radius: Appearance.rounding.normal
        color: Appearance.colors.colLayer1
        Column {
            id: textCol
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - holder.width - 44
            StyledText { width: parent.width; wrapMode: Text.Wrap; text: r2.title; color: Appearance.colors.colOnLayer1 }
            StyledText { width: parent.width; wrapMode: Text.Wrap; visible: r2.desc !== ""; text: r2.desc
                font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
        }
        Item {
            id: holder
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            width: childrenRect.width
            height: childrenRect.height
        }
    }
    component SwitchRow: Row2 {
        id: sw
        property bool checked
        signal toggled()
        StyledSwitch { checked: sw.checked; onToggled: sw.toggled() }
    }
    // 드롭다운: 누르면 목록이 아래로 펼쳐진다 (옵션이 많거나 이름이 길 때)
    component DropdownRow: Row2 {
        id: dd
        property var options: []        // [{ v, t }]
        property var current
        property string emptyText: ""
        signal picked(var v)
        readonly property string label: {
            for (const o of dd.options) if (o.v === dd.current) return o.t
            return dd.current !== undefined && dd.current !== "" ? String(dd.current) : dd.emptyText
        }
        RippleButton {
            id: ddBtn
            implicitWidth: 340
            implicitHeight: 36
            buttonRadius: 18
            colBackground: Appearance.colors.colLayer2
            colBackgroundHover: Appearance.colors.colLayer2Hover
            onClicked: pop.opened ? pop.close() : pop.open()
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                x: 16; width: parent.width - 50
                elide: Text.ElideRight
                text: dd.label
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colOnLayer2
            }
            MaterialSymbol {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right; anchors.rightMargin: 10
                iconSize: 22
                text: pop.opened ? "arrow_drop_up" : "arrow_drop_down"
                color: Appearance.colors.colOnLayer2
            }
            Popup {
                id: pop
                y: ddBtn.height + 4
                width: ddBtn.width
                padding: 6
                closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
                background: Rectangle { radius: Appearance.rounding.normal; color: Appearance.colors.colLayer3; border.width: 1; border.color: Appearance.colors.colOutlineVariant }
                contentItem: Flickable {
                    implicitHeight: Math.min(optCol.implicitHeight, 280)
                    contentHeight: optCol.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    Column {
                        id: optCol
                        width: parent.width
                        spacing: 2
                        Repeater {
                            model: dd.options
                            delegate: RippleButton {
                                id: it
                                required property var modelData
                                width: optCol.width
                                implicitHeight: 34
                                buttonRadius: Appearance.rounding.small
                                toggled: dd.current === modelData.v
                                colBackground: "transparent"
                                colBackgroundHover: Appearance.colors.colLayer3Hover
                                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                                colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                                onClicked: { pop.close(); dd.picked(modelData.v) }
                                StyledText {
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: 12; width: parent.width - 24
                                    elide: Text.ElideRight
                                    text: it.modelData.t
                                    font.pixelSize: Appearance.font.pixelSize.smaller
                                    color: it.toggled ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    component ChoiceRow: Row2 {
        id: ch
        property var options: []        // [{ v, t }]
        property var current
        signal picked(var v)
        Row {
            spacing: 4
            Repeater {
                model: ch.options
                delegate: RippleButton {
                    id: opt
                    required property var modelData
                    implicitHeight: 32
                    implicitWidth: optText.implicitWidth + 24
                    buttonRadius: 16
                    toggled: ch.current === modelData.v
                    colBackground: Appearance.colors.colLayer2
                    colBackgroundHover: Appearance.colors.colLayer2Hover
                    colBackgroundToggled: Appearance.colors.colPrimary
                    colBackgroundToggledHover: Appearance.colors.colPrimaryHover
                    onClicked: ch.picked(modelData.v)
                    StyledText { id: optText; anchors.centerIn: parent; text: opt.modelData.t; font.pixelSize: Appearance.font.pixelSize.smaller
                        color: opt.toggled ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer2 }
                }
            }
        }
    }
    // Material 모양 고르기: 작은 모양 단추들
    component ShapeRow: Row2 {
        id: shr
        property string current
        signal picked(string v)
        Flow {
            width: 372
            spacing: 4
            Repeater {
                model: ["Circle", "Square", "Pill", "Oval", "Arch", "SemiCircle", "Triangle", "Diamond", "Pentagon", "Gem",
                        "Sunny", "VerySunny", "Cookie4Sided", "Cookie6Sided", "Cookie7Sided", "Cookie9Sided", "Cookie12Sided",
                        "Clover4Leaf", "Clover8Leaf", "Burst", "SoftBurst", "Boom", "SoftBoom", "Flower", "Puffy", "PuffyDiamond",
                        "Bun", "Heart", "Ghostish", "Slanted", "Fan", "Arrow", "ClamShell"]
                delegate: RippleButton {
                    id: shb
                    required property string modelData
                    implicitWidth: 34; implicitHeight: 34
                    buttonRadius: 8
                    toggled: shr.current === modelData
                    colBackground: Appearance.colors.colLayer2
                    colBackgroundHover: Appearance.colors.colLayer2Hover
                    colBackgroundToggled: Appearance.colors.colSecondaryContainer
                    colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                    tooltip: modelData
                    onClicked: shr.picked(modelData)
                    ShapeItem { anchors.centerIn: parent; width: 22; height: 22; shape: shb.modelData
                        color: shb.toggled ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer2 }
                }
            }
        }
    }
    component SliderRow: Row2 {
        id: sl
        property real from: 0
        property real to: 1
        property real value: 0
        property real step: 1
        property string unit: ""
        property int decimals: 0
        signal moved(real v)
        Row {
            spacing: 10
            StyledSlider {
                anchors.verticalCenter: parent.verticalCenter
                width: 220
                trackHeight: 14
                showPercent: false
                value: (sl.value - sl.from) / (sl.to - sl.from)
                onMoved: (v) => sl.moved(Math.round((sl.from + v * (sl.to - sl.from)) / sl.step) * sl.step)
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                width: 64
                horizontalAlignment: Text.AlignRight
                text: sl.value.toFixed(sl.decimals) + sl.unit
                font.features: { "tnum": 1 }
                color: Appearance.colors.colOnLayer1
            }
        }
    }
    component TextRow: Row2 {
        id: tr
        property string value
        property bool password: false
        property string placeholder: ""
        signal edited(string v)
        Rectangle {
            width: 300; height: 36; radius: 18
            color: Appearance.colors.colLayer2
            border.width: field.activeFocus ? 2 : 0
            border.color: Appearance.colors.colPrimary
            TextField {
                id: field
                x: 12; width: parent.width - 24
                anchors.verticalCenter: parent.verticalCenter
                text: tr.value
                echoMode: tr.password ? TextInput.Password : TextInput.Normal
                placeholderText: tr.placeholder
                placeholderTextColor: Appearance.colors.colSubtext
                color: Appearance.colors.colOnLayer2
                background: null
                onEditingFinished: if (text !== tr.value) tr.edited(text.trim())
            }
        }
    }
    component ButtonRow: Row2 {
        id: br
        property string label
        property string icon: "arrow_forward"
        signal activated()
        RippleButton {
            implicitHeight: 34
            implicitWidth: brRow.implicitWidth + 28
            buttonRadius: 17
            colBackground: Appearance.colors.colSecondaryContainer
            colBackgroundHover: Appearance.colors.colSecondaryContainerHover
            onClicked: br.activated()
            Row {
                id: brRow
                anchors.centerIn: parent
                spacing: 6
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: br.icon; iconSize: 18; color: Appearance.colors.colOnSecondaryContainer }
                StyledText { anchors.verticalCenter: parent.verticalCenter; text: br.label; color: Appearance.colors.colOnSecondaryContainer }
            }
        }
    }

    // ---------------------------------------------------------------- 창
    Window {
        id: win
        visible: false
        transientParent: null
        title: "end4 설정"
        width: 1000
        height: 720
        color: "transparent"
        // Tool 창: Astur 가 일반 창처럼 타일링하지 않는다
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint

        Rectangle {
            id: surface
            anchors.fill: parent
            radius: Appearance.rounding.windowRounding
            color: Appearance.colors.colLayer0Base
            border.width: 1
            border.color: Appearance.colors.colLayer0Border
            focus: true
            Keys.onEscapePressed: win.visible = false

            // 머리줄 (끌어서 옮기기)
            Item {
                id: head
                width: parent.width
                height: 56
                MouseArea { anchors.fill: parent; onPressed: win.startSystemMove() }
                Row {
                    x: 20
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "settings"; fill: 1; iconSize: 24; color: Appearance.colors.colPrimary }
                    StyledText { anchors.verticalCenter: parent.verticalCenter; text: "설정"; font.pixelSize: Appearance.font.pixelSize.huge; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
                }
                RippleButton {
                    anchors.right: parent.right; anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: 36; implicitHeight: 36; buttonRadius: 18
                    colBackgroundHover: Appearance.colors.colLayer1Hover
                    onClicked: win.visible = false
                    MaterialSymbol { anchors.centerIn: parent; text: "close"; iconSize: 20; color: Appearance.colors.colOnLayer0 }
                }
            }

            // 왼쪽 탐색 줄 (end4 NavigationRail)
            Column {
                id: rail
                x: 12
                y: head.height
                width: 168
                spacing: 4
                Repeater {
                    model: root.pages
                    delegate: RippleButton {
                        id: navBtn
                        required property var modelData
                        readonly property bool active: root.page === modelData.k
                        width: rail.width
                        implicitHeight: 44
                        buttonRadius: 22
                        toggled: active
                        colBackgroundHover: Appearance.colors.colLayer1Hover
                        colBackgroundToggled: Appearance.colors.colSecondaryContainer
                        colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                        onClicked: { root.page = modelData.k; flick.contentY = 0 }
                        Row {
                            x: 16
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 12
                            MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: navBtn.modelData.i; iconSize: 22; fill: navBtn.active ? 1 : 0
                                color: navBtn.active ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer0 }
                            StyledText { anchors.verticalCenter: parent.verticalCenter; text: navBtn.modelData.t
                                color: navBtn.active ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer0 }
                        }
                    }
                }
            }

            // 내용
            Flickable {
                id: flick
                x: rail.x + rail.width + 16
                y: head.height
                width: parent.width - x - 20
                height: parent.height - y - 16
                clip: true
                contentHeight: pagesCol.implicitHeight + 20
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                Column {
                    id: pagesCol
                    width: flick.width - 12

                    // ======================================== 테마
                    Column {
                        visible: root.page === "theme"
                        width: parent.width
                        spacing: 6
                        Section { text: "배경화면" }
                        ButtonRow { title: "배경화면 고르기"; desc: "단축키 Ctrl+Alt+T. 고르면 테마 색과 잠금 화면 그림도 따라 바뀐다"; label: "열기"; icon: "wallpaper"
                            onActivated: { win.visible = false; GlobalStates.wallpaperSelectorRequested("") } }
                        TextRow { title: "배경화면 폴더"; desc: "하위 폴더까지 읽는다. 비우면 사진(Pictures) 폴더"; value: root.cfg.wallpaperFolder; placeholder: "예: D:\\Wallpapers"
                            onEdited: (v) => root.cfg.wallpaperFolder = v }
                        ChoiceRow { title: "바꿀 때 효과"; current: root.cfg.wallpaperAnimation
                            options: [{ v: "circle", t: "원" }, { v: "slide_top", t: "밀기" }, { v: "diamond", t: "마름모" }, { v: "split", t: "가르기" }, { v: "", t: "없음" }]
                            onPicked: (v) => root.cfg.wallpaperAnimation = v }
                        SwitchRow { title: "배경화면에서 테마 색 뽑기"; desc: "배경화면을 바꾸면 그 그림의 대표 색으로 모든 end4 색이 바뀐다"; checked: root.cfg.autoColorFromWallpaper
                            onToggled: root.cfg.autoColorFromWallpaper = !root.cfg.autoColorFromWallpaper }
                        ButtonRow { title: "지금 배경화면에서 색 뽑기"; desc: "Windows 설정 등 다른 곳에서 바꾼 배경화면에 맞출 때"; label: "뽑기"; icon: "colorize"
                            onActivated: GlobalStates.wallpaperColorRequested(root.wallpaperPath) }

                        Section { text: "색" }
                        Row2 {
                            title: "씨앗 색"
                            desc: "모든 색이 이 색 하나에서 만들어진다 (Material 3)"
                            Row {
                                spacing: 6
                                Repeater {
                                    model: ["#8b7fa8", "#cba6f7", "#89b4fa", "#74c7ec", "#94e2d5", "#a6e3a1", "#f9e2af", "#fab387", "#f38ba8", "#f5c2e7", "#9399b2"]
                                    delegate: Rectangle {
                                        id: sw2
                                        required property string modelData
                                        width: 26; height: 26; radius: 13
                                        color: modelData
                                        border.width: root.cfg.seedColor.toLowerCase() === modelData ? 3 : 0
                                        border.color: Appearance.colors.colOnLayer1
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cfg.seedColor = sw2.modelData }
                                    }
                                }
                            }
                        }
                        TextRow { title: "씨앗 색 직접 넣기"; value: root.cfg.seedColor; placeholder: "#rrggbb"
                            onEdited: (v) => { if (/^#[0-9a-fA-F]{6}$/.test(v)) root.cfg.seedColor = v } }
                        SwitchRow { title: "Astur 색 맞추기"; desc: "창 테두리와 런처 색을 테마 색으로 (astur.conf 끝에 자동으로 쓴다)"; checked: root.cfg.asturSync
                            onToggled: root.cfg.asturSync = !root.cfg.asturSync }
                        ChoiceRow { title: "색 만드는 방식"; current: root.cfg.schemeVariant
                            options: [{ v: "auto", t: "자동" }, { v: "tonalspot", t: "기본" }, { v: "neutral", t: "차분" }, { v: "content", t: "그림 그대로" }, { v: "vibrant", t: "선명" }, { v: "expressive", t: "대담" }, { v: "monochrome", t: "흑백" }]
                            onPicked: (v) => root.cfg.schemeVariant = v }
                        // 미리보기
                        Row {
                            spacing: 6
                            Repeater {
                                model: [
                                    { c: Appearance.colors.colPrimary, t: "primary" }, { c: Appearance.colors.colSecondaryContainer, t: "secondary" },
                                    { c: Appearance.colors.colTertiary, t: "tertiary" }, { c: Appearance.colors.colLayer1, t: "surface" },
                                    { c: Appearance.colors.colError, t: "error" }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    width: 110; height: 44; radius: Appearance.rounding.small
                                    color: modelData.c
                                    border.width: 1; border.color: Appearance.colors.colOutlineVariant
                                    StyledText { anchors.centerIn: parent; text: parent.modelData.t; font.pixelSize: Appearance.font.pixelSize.smaller
                                        color: ColorUtils.isDark(parent.modelData.c) ? "#ffffff" : "#000000" }
                                }
                            }
                        }
                        SwitchRow { title: "어두운 모드"; desc: "Windows 앱 모드도 함께 바꾼다"; checked: root.cfg.darkMode
                            onToggled: { root.cfg.darkMode = !root.cfg.darkMode; winTheme.setDark(root.cfg.darkMode) } }
                        SliderRow { title: "바·패널 투명도"; from: 0; to: 0.5; step: 0.01; decimals: 2; value: root.cfg.backgroundTransparency
                            onMoved: (v) => root.cfg.backgroundTransparency = v }
                    }


                    // ======================================== 프리셋
                    Column {
                        visible: root.page === "presets"
                        width: parent.width
                        spacing: 6
                        Section { text: "내 프리셋" }
                        Row2 {
                            title: "지금 꾸민 상태 저장"
                            desc: "색, 투명도, 바·독 설정, 바탕화면 위젯(켜짐·위치·내용), 화면 테두리, 지금 배경화면을 함께 저장한다"
                            Row {
                                spacing: 6
                                Rectangle {
                                    width: 200; height: 36; radius: 18
                                    color: Appearance.colors.colLayer2
                                    TextField {
                                        id: presetName
                                        x: 12; width: parent.width - 24
                                        anchors.verticalCenter: parent.verticalCenter
                                        placeholderText: "프리셋 이름"
                                        placeholderTextColor: Appearance.colors.colSubtext
                                        color: Appearance.colors.colOnLayer2
                                        background: null
                                        onAccepted: { root.savePreset(text); text = "" }
                                    }
                                }
                                RippleButton {
                                    implicitHeight: 36; implicitWidth: saveRow.implicitWidth + 26; buttonRadius: 18
                                    colBackground: Appearance.colors.colPrimary
                                    colBackgroundHover: Appearance.colors.colPrimaryHover
                                    onClicked: { root.savePreset(presetName.text); presetName.text = "" }
                                    Row { id: saveRow; anchors.centerIn: parent; spacing: 4
                                        MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "save"; iconSize: 18; color: Appearance.colors.colOnPrimary }
                                        StyledText { anchors.verticalCenter: parent.verticalCenter; text: "저장"; color: Appearance.colors.colOnPrimary } }
                                }
                            }
                        }
                        Repeater {
                            model: root.localPresets
                            delegate: Row2 {
                                id: lp
                                required property string modelData
                                title: modelData
                                Row {
                                    spacing: 4
                                    RippleButton {
                                        implicitHeight: 32; implicitWidth: 64; buttonRadius: 16
                                        colBackground: Appearance.colors.colSecondaryContainer
                                        colBackgroundHover: Appearance.colors.colSecondaryContainerHover
                                        onClicked: root.applyLocal(lp.modelData)
                                        StyledText { anchors.centerIn: parent; text: "적용"; color: Appearance.colors.colOnSecondaryContainer }
                                    }
                                    RippleButton {
                                        implicitHeight: 32; implicitWidth: 32; buttonRadius: 16
                                        colBackgroundHover: Appearance.colors.colLayer2Hover
                                        tooltip: "지우기"
                                        onClicked: root.removeLocal(lp.modelData)
                                        MaterialSymbol { anchors.centerIn: parent; text: "delete"; iconSize: 18; color: Appearance.colors.colOnLayer1 }
                                    }
                                }
                            }
                        }
                        StyledText { visible: root.presetStatus !== ""; text: root.presetStatus; color: Appearance.colors.colPrimary }

                        Section { text: "온라인 프리셋 (end4-pC)" }
                        ButtonRow {
                            title: "github.com/pctrade/end4-pCpresets"
                            desc: "색 방식, 투명도, 바 모양·테두리, 독, 바탕화면 위젯(켜짐·위치·시계 모양·문구·세계 시계), 배경화면을 옮겨 온다. Hyprland 전용 설정과 아직 없는 위젯 모양(픽셀 시계, 스티커 등)은 빠진다"
                            label: root.onlineLoading ? "불러오는 중" : (root.onlinePresets.length ? "새로고침" : "목록 불러오기")
                            icon: "sync"
                            onActivated: root.loadOnline()
                        }
                        Grid {
                            width: parent.width
                            columns: 3
                            spacing: 10
                            Repeater {
                                model: root.onlinePresets
                                delegate: Rectangle {
                                    id: op
                                    required property string modelData
                                    width: (parent.width - 20) / 3
                                    height: width * 0.62 + 40
                                    radius: Appearance.rounding.normal
                                    color: opMouse.containsMouse ? Appearance.colors.colLayer1Hover : Appearance.colors.colLayer1
                                    clip: true
                                    Image {
                                        x: 6; y: 6
                                        width: parent.width - 12
                                        height: parent.height - 46
                                        source: root.presetRepo + encodeURIComponent(op.modelData) + "/preview.png"
                                        sourceSize.width: 480
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                    }
                                    StyledText {
                                        x: 12; width: parent.width - 24
                                        anchors.bottom: parent.bottom; anchors.bottomMargin: 10
                                        elide: Text.ElideRight
                                        text: op.modelData.replace(/_/g, " ")
                                        color: Appearance.colors.colOnLayer1
                                    }
                                    MouseArea {
                                        id: opMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.applyOnline(op.modelData)
                                    }
                                }
                            }
                        }
                    }

                    // ======================================== 바
                    Column {
                        visible: root.page === "bar"
                        width: parent.width
                        spacing: 6
                        Section { text: "모양" }
                        ChoiceRow { title: "바 모양"; desc: "config.yaml 의 여백도 같이 바뀐다"; current: root.cfg.barStyle
                            options: [{ v: "hug", t: "붙음" }, { v: "float", t: "떠 있음" }, { v: "islands", t: "묶음만" }]
                            onPicked: (v) => root.setBarStyle(v) }
                        ChoiceRow { title: "묶음 색"; current: root.cfg.barGroupColor
                            options: [{ v: "layer1", t: "기본" }, { v: "primaryContainer", t: "주색" }, { v: "secondaryContainer", t: "보조색" }, { v: "surfaceContainer", t: "표면" }]
                            onPicked: (v) => root.cfg.barGroupColor = v }
                        SwitchRow { title: "바 스펙트럼"; desc: "워크스페이스 양옆에 소리 막대를 보여 준다"; checked: root.cfg.barVisualizer; onToggled: root.cfg.barVisualizer = !root.cfg.barVisualizer }
                        SliderRow { visible: root.cfg.barVisualizer; title: "스펙트럼 막대 수 (한쪽)"; from: 6; to: 40; value: root.cfg.barVizBands
                            onMoved: (v) => root.cfg.barVizBands = Math.round(v) }
                        SliderRow { visible: root.cfg.barVisualizer; title: "스펙트럼 높이"; from: 8; to: 30; unit: "px"; value: root.cfg.barVizHeight
                            onMoved: (v) => root.cfg.barVizHeight = Math.round(v) }
                        SliderRow { visible: root.cfg.barVisualizer; title: "스펙트럼 막대 두께"; from: 1; to: 6; unit: "px"; value: root.cfg.barVizWidth
                            onMoved: (v) => root.cfg.barVizWidth = Math.round(v) }
                        SliderRow { visible: root.cfg.barVisualizer; title: "스펙트럼 민감도"; from: 10; to: 100; value: root.cfg.barVizSensitivity
                            onMoved: (v) => root.cfg.barVizSensitivity = Math.round(v) }
                        SliderRow { visible: root.cfg.barVisualizer; title: "스펙트럼 FPS"; desc: "높을수록 부드럽지만 CPU 를 더 쓴다 (다이내믹 아일랜드도 같이 적용)"; from: 10; to: 60; step: 5; unit: " fps"; value: root.cfg.barVizFps
                            onMoved: (v) => root.cfg.barVizFps = Math.round(v) }
                        ChoiceRow { title: "시스템 게이지"; current: root.cfg.resourcesStyle
                            options: [{ v: "outline", t: "테두리" }, { v: "filled", t: "채움" }]
                            onPicked: (v) => root.cfg.resourcesStyle = v }
                        Section { text: "시계·워크스페이스" }
                        SwitchRow { title: "24시간 시계"; checked: root.cfg.clock24h; onToggled: root.cfg.clock24h = !root.cfg.clock24h }
                        SwitchRow { title: "초 표시"; checked: root.cfg.showSeconds; onToggled: root.cfg.showSeconds = !root.cfg.showSeconds }
                        SliderRow { title: "워크스페이스 칸 수"; from: 3; to: 10; value: root.cfg.workspacesShown; onMoved: (v) => root.cfg.workspacesShown = v }
                    }

                    // ======================================== 사이드바·알림
                    Column {
                        visible: root.page === "sidebar"
                        width: parent.width
                        spacing: 6
                        Section { text: "오른쪽 사이드바" }
                        SliderRow { title: "폭"; from: 380; to: 620; step: 10; unit: "px"; value: root.cfg.sidebarWidth; onMoved: (v) => root.cfg.sidebarWidth = v }
                        SwitchRow { title: "배너 (사용자·전원)"; checked: root.cfg.sidebarShowBanner; onToggled: root.cfg.sidebarShowBanner = !root.cfg.sidebarShowBanner }
                        SwitchRow { title: "밝기·볼륨 슬라이더"; checked: root.cfg.sidebarShowSliders; onToggled: root.cfg.sidebarShowSliders = !root.cfg.sidebarShowSliders }
                        SwitchRow { title: "마이크 슬라이더"; checked: root.cfg.sidebarShowMicSlider; onToggled: root.cfg.sidebarShowMicSlider = !root.cfg.sidebarShowMicSlider }
                        SwitchRow { title: "미디어 카드"; checked: root.cfg.sidebarShowMedia; onToggled: root.cfg.sidebarShowMedia = !root.cfg.sidebarShowMedia }
                        SwitchRow { title: "달력·할 일·타이머"; checked: root.cfg.sidebarShowBottom; onToggled: root.cfg.sidebarShowBottom = !root.cfg.sidebarShowBottom }
                        SliderRow { title: "집중 타이머 (분)"; from: 5; to: 90; step: 5; value: root.cfg.pomodoroFocus; onMoved: (v) => root.cfg.pomodoroFocus = v }
                        SliderRow { title: "휴식 (분)"; from: 1; to: 30; value: root.cfg.pomodoroBreak; onMoved: (v) => root.cfg.pomodoroBreak = v }
                        Section { text: "알림·OSD·가사" }
                        SwitchRow { title: "알림 팝업 끄기"; desc: "알림은 사이드바에 계속 쌓인다"; checked: root.cfg.notificationsSilent
                            onToggled: root.cfg.notificationsSilent = !root.cfg.notificationsSilent }
                        SliderRow { title: "알림 팝업 시간"; from: 3; to: 20; unit: "초"; value: root.cfg.notificationTimeout / 1000; onMoved: (v) => root.cfg.notificationTimeout = v * 1000 }
                        SliderRow { title: "OSD 시간"; from: 0.5; to: 3; step: 0.1; decimals: 1; unit: "초"; value: root.cfg.osdTimeout / 1000; onMoved: (v) => root.cfg.osdTimeout = Math.round(v * 1000) }
                        SwitchRow { title: "싱크 가사 (LRCLIB)"; checked: root.cfg.mediaLyrics; onToggled: root.cfg.mediaLyrics = !root.cfg.mediaLyrics }
                    }

                    // ======================================== 독·바탕화면
                    Column {
                        visible: root.page === "desktop"
                        width: parent.width
                        spacing: 6
                        Section { text: "독" }
                        SwitchRow { title: "독 쓰기"; checked: root.cfg.dockEnable; onToggled: root.cfg.dockEnable = !root.cfg.dockEnable }
                        SwitchRow { title: "독 늘 보이기"; desc: "끄면 화면 맨 아래에 마우스를 댈 때만 올라온다"; checked: root.cfg.dockPinned; onToggled: root.cfg.dockPinned = !root.cfg.dockPinned }
                        SliderRow { title: "아이콘 크기"; from: 24; to: 56; step: 2; unit: "px"; value: root.cfg.dockIconSize; onMoved: (v) => root.cfg.dockIconSize = v }
                        Section { text: "바탕화면 위젯" }
                        SwitchRow { title: "바탕화면 위젯 쓰기"; checked: root.cfg.desktopWidgets; onToggled: root.cfg.desktopWidgets = !root.cfg.desktopWidgets }
                        SwitchRow { title: "위치 고정"; desc: "켜면 끌어서 옮길 수 없다"; checked: root.cfg.desktopWidgetsLocked; onToggled: root.cfg.desktopWidgetsLocked = !root.cfg.desktopWidgetsLocked }
                        ButtonRow { title: "위치 처음으로"; label: "되돌리기"; icon: "restart_alt"; onActivated: root.cfg.desktopWidgetsJson = "{}" }
                        SwitchRow { title: "유리 바탕"; desc: "카드 뒤에 흐린 배경화면을 깐다"; checked: root.cfg.desktopBlurWidgets; onToggled: root.cfg.desktopBlurWidgets = !root.cfg.desktopBlurWidgets }
                        SliderRow { visible: root.cfg.desktopBlurWidgets; title: "유리 흐림"; from: 8; to: 64; unit: ""; value: root.cfg.desktopWidgetBlur; onMoved: (v) => root.cfg.desktopWidgetBlur = v }
                        SwitchRow { title: "동적 배경 비치기"; desc: "Hillview 같은 동적 배경을 유리 카드 뒤에 실시간으로 비춘다 (없으면 정적 배경). 유리 바탕이나 유리 카드가 켜져 있어야 한다"; checked: root.cfg.desktopLiveBackdrop; onToggled: root.cfg.desktopLiveBackdrop = !root.cfg.desktopLiveBackdrop }
                        SliderRow { visible: root.cfg.desktopLiveBackdrop; title: "비치는 갱신 속도"; desc: "낮을수록 가볍다"; from: 2; to: 15; unit: " fps"; value: root.cfg.desktopLiveFps; onMoved: (v) => root.cfg.desktopLiveFps = v }
                        SwitchRow { title: "유리 카드"; desc: "흐린 배경 위에 주색 빛과 밝은 테두리"; checked: root.cfg.desktopGlass; onToggled: root.cfg.desktopGlass = !root.cfg.desktopGlass }
                        SwitchRow { title: "카드 그림자"; checked: root.cfg.desktopWidgetShadow; onToggled: root.cfg.desktopWidgetShadow = !root.cfg.desktopWidgetShadow }
                        SliderRow { title: "위젯 배율"; desc: "0 이면 자동 (온라인 프리셋은 만든 사람 화면 크기에 맞춰 키운다)"; from: 0; to: 2; step: 0.05; decimals: 2
                            value: root.cfg.desktopWidgetScale; onMoved: (v) => root.cfg.desktopWidgetScale = v < 0.3 ? 0 : v }

                        Section { text: "시계" }
                        SwitchRow { title: "시계"; checked: root.cfg.desktopClock; onToggled: root.cfg.desktopClock = !root.cfg.desktopClock }
                        ChoiceRow { title: "모양"; current: root.cfg.desktopClockStyle
                            options: [{ v: "cookie", t: "쿠키" }, { v: "digital", t: "숫자" }, { v: "pixel", t: "픽셀" }, { v: "daily", t: "하루" }]
                            onPicked: (v) => root.cfg.desktopClockStyle = v }
                        ChoiceRow { visible: root.cfg.desktopClockStyle === "daily"; title: "하루 시계 꾸밈"; current: root.cfg.desktopClockDailyVariant
                            options: [{ v: "badge", t: "배지" }, { v: "morning", t: "아침" }, { v: "script", t: "필기체" }, { v: "bold", t: "굵은 카드" }]
                            onPicked: (v) => root.cfg.desktopClockDailyVariant = v }
                        ChoiceRow { visible: root.cfg.desktopClockStyle === "digital" || root.cfg.desktopClockStyle === "daily"; title: "색"; current: root.cfg.desktopClockColor
                            options: [{ v: "", t: "기본" }, { v: "primary", t: "주색" }, { v: "tertiary", t: "제3색" }, { v: "onSurface", t: "글자색" }, { v: "layer0", t: "어둡게" }, { v: "white", t: "흰색" }]
                            onPicked: (v) => root.cfg.desktopClockColor = v }
                        SliderRow { visible: root.cfg.desktopClockStyle !== "cookie"; title: "크기"; from: 32; to: 400; unit: "px"; value: root.cfg.desktopClockFontSize
                            onMoved: (v) => root.cfg.desktopClockFontSize = v }
                        SliderRow { visible: root.cfg.desktopClockStyle === "digital"; title: "굵기"; from: 100; to: 1000; step: 50; value: root.cfg.desktopClockFontWeight
                            onMoved: (v) => root.cfg.desktopClockFontWeight = v }
                        SliderRow { visible: root.cfg.desktopClockStyle === "digital"; title: "글자 너비"; desc: "가변 글꼴(Google Sans Flex 등)에서만"; from: 25; to: 151; value: root.cfg.desktopClockFontWidth
                            onMoved: (v) => root.cfg.desktopClockFontWidth = v }
                        SliderRow { visible: root.cfg.desktopClockStyle === "digital"; title: "둥글기"; desc: "Google Sans Flex 에서만"; from: 0; to: 100; value: root.cfg.desktopClockFontRound
                            onMoved: (v) => root.cfg.desktopClockFontRound = v }
                        TextRow { visible: root.cfg.desktopClockStyle === "digital"; title: "글꼴"; desc: "비우면 기본 글꼴"; value: root.cfg.desktopClockFont; placeholder: "예: Google Sans Flex"
                            onEdited: (v) => root.cfg.desktopClockFont = v }
                        SwitchRow { visible: root.cfg.desktopClockStyle === "digital"; title: "날짜 보이기"; checked: root.cfg.desktopClockShowDate; onToggled: root.cfg.desktopClockShowDate = !root.cfg.desktopClockShowDate }
                        SwitchRow { visible: root.cfg.desktopClockStyle === "digital"; title: "시와 분을 위아래로"; checked: root.cfg.desktopClockVertical; onToggled: root.cfg.desktopClockVertical = !root.cfg.desktopClockVertical }
                        SwitchRow { visible: root.cfg.desktopClockStyle === "pixel"; title: "2x2 로 세우기"; checked: root.cfg.desktopClockPixelVertical; onToggled: root.cfg.desktopClockPixelVertical = !root.cfg.desktopClockPixelVertical }
                        SliderRow { visible: root.cfg.desktopClockStyle === "cookie"; title: "물결 수"; from: 4; to: 20; value: root.cfg.desktopClockCookieSides
                            onMoved: (v) => root.cfg.desktopClockCookieSides = v }
                        ChoiceRow { visible: root.cfg.desktopClockStyle === "cookie"; title: "쿠키 모양"; current: root.cfg.desktopCookieSine
                            options: [{ v: false, t: "둥근 별" }, { v: true, t: "물결" }]; onPicked: (v) => root.cfg.desktopCookieSine = v }
                        ChoiceRow { visible: root.cfg.desktopClockStyle === "cookie"; title: "눈금"; current: root.cfg.desktopCookieDial
                            options: [{ v: "none", t: "없음" }, { v: "dots", t: "점" }, { v: "full", t: "선" }, { v: "numbers", t: "큰 숫자" }]; onPicked: (v) => root.cfg.desktopCookieDial = v }
                        ChoiceRow { visible: root.cfg.desktopClockStyle === "cookie"; title: "시침"; current: root.cfg.desktopCookieHourHand
                            options: [{ v: "fill", t: "채움" }, { v: "hollow", t: "테두리" }, { v: "classic", t: "클래식" }, { v: "hide", t: "숨김" }]; onPicked: (v) => root.cfg.desktopCookieHourHand = v }
                        ChoiceRow { visible: root.cfg.desktopClockStyle === "cookie"; title: "분침"; current: root.cfg.desktopCookieMinuteHand
                            options: [{ v: "bold", t: "굵게" }, { v: "medium", t: "보통" }, { v: "thin", t: "가늘게" }, { v: "classic", t: "클래식" }, { v: "hide", t: "숨김" }]; onPicked: (v) => root.cfg.desktopCookieMinuteHand = v }
                        ChoiceRow { visible: root.cfg.desktopClockStyle === "cookie"; title: "초침"; current: root.cfg.desktopCookieSecondHand
                            options: [{ v: "dot", t: "점" }, { v: "line", t: "선" }, { v: "classic", t: "클래식" }, { v: "hide", t: "숨김" }]; onPicked: (v) => root.cfg.desktopCookieSecondHand = v }
                        ChoiceRow { visible: root.cfg.desktopClockStyle === "cookie"; title: "날짜"; current: root.cfg.desktopCookieDateStyle
                            options: [{ v: "bubble", t: "방울" }, { v: "rect", t: "네모" }, { v: "border", t: "테두리 글자" }, { v: "hide", t: "숨김" }]; onPicked: (v) => root.cfg.desktopCookieDateStyle = v }
                        SwitchRow { visible: root.cfg.desktopClockStyle === "cookie"; title: "가운데 시 눈금 판"; checked: root.cfg.desktopCookieHourMarks; onToggled: root.cfg.desktopCookieHourMarks = !root.cfg.desktopCookieHourMarks }
                        SwitchRow { visible: root.cfg.desktopClockStyle === "cookie"; title: "가운데 시간 글자"; checked: root.cfg.desktopCookieTimeIndicators; onToggled: root.cfg.desktopCookieTimeIndicators = !root.cfg.desktopCookieTimeIndicators }
                        SwitchRow { visible: root.cfg.desktopClockStyle === "cookie"; title: "계속 돌기"; desc: "쿠키 판이 30초에 한 바퀴 돈다"; checked: root.cfg.desktopCookieRotate; onToggled: root.cfg.desktopCookieRotate = !root.cfg.desktopCookieRotate }
                        SwitchRow { title: "시계 아래 한마디"; checked: root.cfg.desktopClockQuote; onToggled: root.cfg.desktopClockQuote = !root.cfg.desktopClockQuote }
                        TextRow { visible: root.cfg.desktopClockQuote; title: "한마디"; value: root.cfg.desktopClockQuoteText; onEdited: (v) => root.cfg.desktopClockQuoteText = v }
                        SwitchRow { visible: root.cfg.desktopClockQuote; title: "한마디도 시계 글꼴로"; checked: root.cfg.desktopClockQuoteFollow; onToggled: root.cfg.desktopClockQuoteFollow = !root.cfg.desktopClockQuoteFollow }
                        ChoiceRow { title: "잠금 화면 시계"; current: root.cfg.desktopClockStyleLocked
                            options: [{ v: "", t: "기본" }, { v: "cookie", t: "쿠키" }, { v: "digital", t: "숫자" }, { v: "pixel", t: "픽셀" }, { v: "daily", t: "하루" }]
                            onPicked: (v) => root.cfg.desktopClockStyleLocked = v }
                        SwitchRow { title: "잠금 화면에서만"; desc: "켜면 바탕화면에는 시계를 띄우지 않는다"; checked: root.cfg.desktopClockOnlyLocked; onToggled: root.cfg.desktopClockOnlyLocked = !root.cfg.desktopClockOnlyLocked }

                        Section { text: "미디어 · 날씨 · 사용량" }
                        SwitchRow { title: "미디어 (재생 중일 때)"; checked: root.cfg.desktopMedia; onToggled: root.cfg.desktopMedia = !root.cfg.desktopMedia }
                        ChoiceRow { visible: root.cfg.desktopMedia; title: "미디어 크기 (행x열)"; current: root.cfg.desktopMediaSize
                            options: [{ v: "1x1", t: "1x1" }, { v: "1x2", t: "1x2" }, { v: "1x3", t: "1x3" }, { v: "2x2", t: "2x2" }, { v: "2x3", t: "2x3 가사" }]
                            onPicked: (v) => root.cfg.desktopMediaSize = v }
                        SwitchRow { visible: root.cfg.desktopMedia && root.cfg.desktopMediaSize === "1x3"; title: "1x3 아래에 가사"; checked: root.cfg.desktopMediaLyrics
                            onToggled: root.cfg.desktopMediaLyrics = !root.cfg.desktopMediaLyrics }
                        ShapeRow { visible: root.cfg.desktopMedia; title: "앨범 그림 모양"; current: root.cfg.desktopMediaShape; onPicked: (v) => root.cfg.desktopMediaShape = v }
                        SwitchRow { visible: root.cfg.desktopMedia; title: "제목 보이기"; checked: root.cfg.desktopMediaTitles; onToggled: root.cfg.desktopMediaTitles = !root.cfg.desktopMediaTitles }
                        SwitchRow { visible: root.cfg.desktopMedia; title: "재생 버튼 보이기"; checked: root.cfg.desktopMediaControls; onToggled: root.cfg.desktopMediaControls = !root.cfg.desktopMediaControls }
                        SwitchRow { title: "날씨"; checked: root.cfg.desktopWeather; onToggled: root.cfg.desktopWeather = !root.cfg.desktopWeather }
                        ChoiceRow { visible: root.cfg.desktopWeather; title: "날씨 크기 (행x열)"; current: root.cfg.desktopWeatherSize
                            options: [{ v: "1x1", t: "1x1" }, { v: "1x2", t: "1x2" }, { v: "1x3", t: "1x3" }, { v: "2x2", t: "2x2" }, { v: "2x3", t: "2x3 예보" }]
                            onPicked: (v) => root.cfg.desktopWeatherSize = v }
                        SwitchRow { title: "시스템 사용량"; checked: root.cfg.desktopResources; onToggled: root.cfg.desktopResources = !root.cfg.desktopResources }
                        SwitchRow { visible: root.cfg.desktopResources; title: "사용량 세로로"; checked: root.cfg.desktopResourcesVertical; onToggled: root.cfg.desktopResourcesVertical = !root.cfg.desktopResourcesVertical }

                        Section { text: "카드" }
                        SwitchRow { title: "달력"; checked: root.cfg.desktopCalendar; onToggled: root.cfg.desktopCalendar = !root.cfg.desktopCalendar }
                        ChoiceRow { visible: root.cfg.desktopCalendar; title: "달력 크기"; current: root.cfg.desktopCalendarSize
                            options: [{ v: "1x1", t: "1x1 오늘" }, { v: "1x2", t: "1x2 이번 주" }, { v: "2x2", t: "2x2 달" }, { v: "2x3", t: "2x3" }]
                            onPicked: (v) => root.cfg.desktopCalendarSize = v }
                        SwitchRow { title: "메모"; desc: "+ 로 새 메모, 누르면 고치기, 오른쪽 클릭 지우기"; checked: root.cfg.desktopNotes; onToggled: root.cfg.desktopNotes = !root.cfg.desktopNotes }
                        SwitchRow { title: "할 일"; desc: "오른쪽 사이드바 할 일과 같은 목록"; checked: root.cfg.desktopTodo; onToggled: root.cfg.desktopTodo = !root.cfg.desktopTodo }
                        SwitchRow { title: "타이머"; desc: "모양 단추: 시작·멈춤, 오른쪽 클릭: 처음으로"; checked: root.cfg.desktopTimers; onToggled: root.cfg.desktopTimers = !root.cfg.desktopTimers }
                        SwitchRow { visible: root.cfg.desktopTimers; title: "타이머 세로로"; checked: root.cfg.desktopTimersVertical; onToggled: root.cfg.desktopTimersVertical = !root.cfg.desktopTimersVertical }
                        SwitchRow { title: "세계 시계"; checked: root.cfg.desktopWorldClock; onToggled: root.cfg.desktopWorldClock = !root.cfg.desktopWorldClock }
                        ChoiceRow { visible: root.cfg.desktopWorldClock; title: "세계 시계 모양"; current: root.cfg.desktopWorldClockSize
                            options: [{ v: "2x2", t: "2x2 도시 카드" }, { v: "4x1", t: "아날로그 시계" }]
                            onPicked: (v) => root.cfg.desktopWorldClockSize = v }
                        SliderRow { visible: root.cfg.desktopWorldClock && root.cfg.desktopWorldClockSize === "4x1"; title: "시계 수"; from: 1; to: 4; value: root.cfg.desktopWorldClockCount
                            onMoved: (v) => root.cfg.desktopWorldClockCount = v }
                        SwitchRow { visible: root.cfg.desktopWorldClock && root.cfg.desktopWorldClockSize === "4x1"; title: "세로로"; checked: root.cfg.desktopWorldClockVertical
                            onToggled: root.cfg.desktopWorldClockVertical = !root.cfg.desktopWorldClockVertical }
                        TextRow { visible: root.cfg.desktopWorldClock; title: "세계 시계 도시"; desc: "IANA 시간대를 쉼표로 (예: Asia/Seoul, Europe/Paris)"
                            value: root.cfg.desktopWorldZones; onEdited: (v) => root.cfg.desktopWorldZones = v }
                        SwitchRow { title: "사용자 카드"; checked: root.cfg.desktopUserCard; onToggled: root.cfg.desktopUserCard = !root.cfg.desktopUserCard }
                        ChoiceRow { visible: root.cfg.desktopUserCard; title: "사용자 카드 크기"; current: root.cfg.desktopUserCardSize
                            options: [{ v: "1x1", t: "1x1" }, { v: "1x2", t: "1x2" }, { v: "2x2", t: "2x2" }, { v: "2x3", t: "2x3" }]
                            onPicked: (v) => root.cfg.desktopUserCardSize = v }

                        Section { text: "소리 막대 (비주얼라이저)" }
                        SwitchRow { title: "소리 막대"; checked: root.cfg.desktopVisualizer; onToggled: root.cfg.desktopVisualizer = !root.cfg.desktopVisualizer }
                        DropdownRow { title: "스펙트럼 오디오 장치"; desc: "소리 막대가 듣는 출력 장치. Voicemeeter 면 음악이 나가는 장치를 고른다"
                            options: root.audioDeviceOptions; current: root.cfg.audioSource; onPicked: (v) => root.cfg.audioSource = v }
                        ChoiceRow { visible: root.cfg.desktopVisualizer; title: "모양"; current: root.cfg.desktopVisualizerStyle
                            options: [{ v: "bars", t: "막대" }, { v: "mirror", t: "거울" }, { v: "dots", t: "점" }, { v: "wave", t: "물결" }, { v: "aurora", t: "오로라" }, { v: "ring", t: "고리" }]
                            onPicked: (v) => root.cfg.desktopVisualizerStyle = v }
                        SliderRow { visible: root.cfg.desktopVisualizer; title: "높이"; from: 60; to: 400; unit: "px"; value: root.cfg.desktopVisualizerHeight
                            onMoved: (v) => root.cfg.desktopVisualizerHeight = v }
                        SliderRow { visible: root.cfg.desktopVisualizer && root.cfg.desktopVisualizerStyle === "ring"; title: "고리 지름"; from: 160; to: 800; unit: "px"; value: root.cfg.desktopVisualizerRing
                            onMoved: (v) => root.cfg.desktopVisualizerRing = v }
                        SliderRow { visible: root.cfg.desktopVisualizer; title: "민감도"; from: 0.5; to: 3; step: 0.1; decimals: 1; value: root.cfg.desktopVisualizerSensitivity
                            onMoved: (v) => root.cfg.desktopVisualizerSensitivity = v }
                        SliderRow { visible: root.cfg.desktopVisualizer; title: "FPS"; desc: "높을수록 부드럽지만 CPU 를 더 쓴다"; from: 10; to: 60; step: 5; unit: " fps"; value: root.cfg.desktopVisualizerFps
                            onMoved: (v) => root.cfg.desktopVisualizerFps = Math.round(v) }

                        Section { text: "사진 · 스티커 · 문구" }
                        SwitchRow { title: "사진 (돌아가며)"; desc: "폴더의 사진을 돌아가며 보여 준다. 오른쪽 클릭: 다음 사진"; checked: root.cfg.desktopImages; onToggled: root.cfg.desktopImages = !root.cfg.desktopImages }
                        TextRow { visible: root.cfg.desktopImages; title: "사진 폴더"; value: root.cfg.desktopImagesFolder; placeholder: "예: D:\\Pictures\\Photos"
                            onEdited: (v) => root.cfg.desktopImagesFolder = v }
                        SliderRow { visible: root.cfg.desktopImages; title: "사진 바꾸는 간격"; from: 1; to: 60; unit: "분"; value: root.cfg.desktopImagesMinutes
                            onMoved: (v) => root.cfg.desktopImagesMinutes = v }
                        SwitchRow { title: "사진 카드"; desc: "그림 하나를 둥근 카드로"; checked: root.cfg.desktopImageCard; onToggled: root.cfg.desktopImageCard = !root.cfg.desktopImageCard }
                        TextRow { visible: root.cfg.desktopImageCard; title: "사진 카드 그림"; value: root.cfg.desktopImageCardPath; placeholder: "예: D:\\Pictures\\a.jpg"
                            onEdited: (v) => root.cfg.desktopImageCardPath = v }
                        ChoiceRow { visible: root.cfg.desktopImageCard; title: "사진 카드 크기"; current: root.cfg.desktopImageCardSize
                            options: [{ v: "1x1", t: "1x1" }, { v: "2x2", t: "2x2" }, { v: "2x3", t: "2x3" }, { v: "3x2", t: "3x2" }, { v: "3x3", t: "3x3" }]
                            onPicked: (v) => root.cfg.desktopImageCardSize = v }
                        SwitchRow { title: "모양 사진"; desc: "그림 하나를 Material 모양으로 오려서"; checked: root.cfg.desktopCustomImage; onToggled: root.cfg.desktopCustomImage = !root.cfg.desktopCustomImage }
                        TextRow { visible: root.cfg.desktopCustomImage; title: "모양 사진 그림"; value: root.cfg.desktopCustomImagePath; placeholder: "예: D:\\Pictures\\a.png"
                            onEdited: (v) => root.cfg.desktopCustomImagePath = v }
                        ShapeRow { visible: root.cfg.desktopCustomImage; title: "모양"; current: root.cfg.desktopCustomImageShape; onPicked: (v) => root.cfg.desktopCustomImageShape = v }
                        SliderRow { visible: root.cfg.desktopCustomImage; title: "크기"; from: 80; to: 600; unit: "px"; value: root.cfg.desktopCustomImageSize
                            onMoved: (v) => root.cfg.desktopCustomImageSize = v }
                        SwitchRow { title: "스티커"; desc: "배경이 투명한 그림(png)에 테두리를 둘러 붙인다"; checked: root.cfg.desktopSticker; onToggled: root.cfg.desktopSticker = !root.cfg.desktopSticker }
                        TextRow { visible: root.cfg.desktopSticker; title: "스티커 그림"; value: root.cfg.desktopStickerPath; placeholder: "예: D:\\Stickers\\bat.png"
                            onEdited: (v) => root.cfg.desktopStickerPath = v }
                        SliderRow { visible: root.cfg.desktopSticker; title: "크기"; from: 60; to: 600; unit: "px"; value: root.cfg.desktopStickerSize
                            onMoved: (v) => root.cfg.desktopStickerSize = v }
                        SliderRow { visible: root.cfg.desktopSticker; title: "기울기"; from: -45; to: 45; unit: "°"; value: root.cfg.desktopStickerRotation
                            onMoved: (v) => root.cfg.desktopStickerRotation = v }
                        SliderRow { visible: root.cfg.desktopSticker; title: "테두리 두께"; from: 0; to: 20; unit: "px"; value: root.cfg.desktopStickerOutlineWidth
                            onMoved: (v) => root.cfg.desktopStickerOutlineWidth = v }
                        TextRow { visible: root.cfg.desktopSticker; title: "테두리 색"; value: root.cfg.desktopStickerOutlineColor; placeholder: "#ffffff"
                            onEdited: (v) => root.cfg.desktopStickerOutlineColor = v }
                        SwitchRow { title: "문구"; checked: root.cfg.desktopCustomText; onToggled: root.cfg.desktopCustomText = !root.cfg.desktopCustomText }
                        TextRow { visible: root.cfg.desktopCustomText; title: "문구 내용"; value: root.cfg.desktopCustomTextValue; onEdited: (v) => root.cfg.desktopCustomTextValue = v }
                        TextRow { visible: root.cfg.desktopCustomText; title: "문구 글꼴"; desc: "비우면 기본 글꼴"; value: root.cfg.desktopCustomTextFont; placeholder: "예: Caveat"
                            onEdited: (v) => root.cfg.desktopCustomTextFont = v }
                        SliderRow { visible: root.cfg.desktopCustomText; title: "문구 크기"; from: 16; to: 160; unit: "px"; value: root.cfg.desktopCustomTextSize
                            onMoved: (v) => root.cfg.desktopCustomTextSize = v }
                        ChoiceRow { visible: root.cfg.desktopCustomText; title: "문구 정렬"; current: root.cfg.desktopCustomTextAlign
                            options: [{ v: "left", t: "왼쪽" }, { v: "center", t: "가운데" }, { v: "right", t: "오른쪽" }]
                            onPicked: (v) => root.cfg.desktopCustomTextAlign = v }
                        ChoiceRow { visible: root.cfg.desktopCustomText; title: "문구 색"; current: root.cfg.desktopCustomTextColor
                            options: [{ v: "", t: "기본" }, { v: "secondary", t: "보조" }, { v: "tertiary", t: "제3색" }, { v: "onSurface", t: "글자색" }, { v: "white", t: "흰색" }]
                            onPicked: (v) => root.cfg.desktopCustomTextColor = v }
                        SwitchRow { visible: root.cfg.desktopCustomText; title: "문구 그림자"; checked: root.cfg.desktopCustomTextShadow; onToggled: root.cfg.desktopCustomTextShadow = !root.cfg.desktopCustomTextShadow }

                        Section { text: "배경화면 효과" }
                        SwitchRow { title: "배경화면 흐리게"; desc: "바탕화면 위에 흐린 배경화면을 깐다. 켜면 바탕화면 아이콘이 가려진다"; checked: root.cfg.bgBlur; onToggled: root.cfg.bgBlur = !root.cfg.bgBlur }
                        SliderRow { visible: root.cfg.bgBlur; title: "흐림 정도"; from: 4; to: 64; value: root.cfg.bgBlurRadius; onMoved: (v) => root.cfg.bgBlurRadius = v }
                        ChoiceRow { visible: root.cfg.bgBlur; title: "흐릴 범위"; current: root.cfg.bgBlurSplit
                            options: [{ v: "100", t: "전체" }, { v: "50", t: "절반" }, { v: "25", t: "4분의 1" }]; onPicked: (v) => root.cfg.bgBlurSplit = v }
                        ChoiceRow { visible: root.cfg.bgBlur && root.cfg.bgBlurSplit !== "100"; title: "흐릴 쪽"; current: root.cfg.bgBlurSide
                            options: [{ v: "left", t: "왼쪽" }, { v: "right", t: "오른쪽" }]; onPicked: (v) => root.cfg.bgBlurSide = v }
                        SwitchRow { title: "콜라주"; desc: "온라인 프리셋의 여러 그림 배치를 바탕화면에 깐다"; checked: root.cfg.bgCollage; onToggled: root.cfg.bgCollage = !root.cfg.bgCollage }
                        SliderRow { visible: root.cfg.bgCollage; title: "콜라주 사이"; from: 0; to: 80; unit: "px"; value: root.cfg.bgCollageGap; onMoved: (v) => root.cfg.bgCollageGap = v }
                        SliderRow { visible: root.cfg.bgCollage; title: "콜라주 둥글기"; from: 0; to: 80; unit: "px"; value: root.cfg.bgCollageRadius; onMoved: (v) => root.cfg.bgCollageRadius = v }
                        TextRow { title: "잠금 화면 그림"; desc: "비우면 지금 배경화면"; value: root.cfg.lockWallpaper; placeholder: "예: D:\\Pictures\\lock.jpg"
                            onEdited: (v) => root.cfg.lockWallpaper = v }
                        SwitchRow { title: "가운데 모양 배경화면"; desc: "단색 바탕 가운데에 배경화면을 모양으로 오려 둔다"; checked: root.cfg.bgCentered; onToggled: root.cfg.bgCentered = !root.cfg.bgCentered }
                        SwitchRow { visible: root.cfg.bgCentered; title: "잠금(대기) 화면에서만"; desc: "끄면 바탕화면에도 보인다 (바탕화면 아이콘이 가려진다)"
                            checked: root.cfg.bgCenteredOnlyLocked; onToggled: root.cfg.bgCenteredOnlyLocked = !root.cfg.bgCenteredOnlyLocked }
                        ShapeRow { visible: root.cfg.bgCentered; title: "모양"; current: root.cfg.bgCenteredShape; onPicked: (v) => root.cfg.bgCenteredShape = v }
                        SliderRow { visible: root.cfg.bgCentered; title: "크기"; from: 200; to: 1600; step: 20; unit: "px"; value: root.cfg.bgCenteredSize; onMoved: (v) => root.cfg.bgCenteredSize = v }
                        ChoiceRow { visible: root.cfg.bgCentered; title: "바탕 색"; current: root.cfg.bgCenteredColor
                            options: [{ v: "primaryContainer", t: "기본" }, { v: "secondaryContainer", t: "보조" }, { v: "tertiaryContainer", t: "제3색" }, { v: "surface", t: "어둡게" }, { v: "primary", t: "진하게" }]
                            onPicked: (v) => root.cfg.bgCenteredColor = v }
                        TextRow { visible: root.cfg.bgCentered; title: "모양 안 그림"; desc: "비우면 지금 배경화면"; value: root.cfg.bgCenteredImage; placeholder: "예: D:\\Pictures\\a.jpg"
                            onEdited: (v) => root.cfg.bgCenteredImage = v }

                        Section { text: "화면" }
                        SwitchRow { title: "화면 테두리"; desc: "바 색의 얇은 띠를 화면 가장자리에 두른다 (화면 모서리 위젯이 켜져 있어야 함)"; checked: root.cfg.screenFrame
                            onToggled: root.cfg.screenFrame = !root.cfg.screenFrame }
                        SliderRow { visible: root.cfg.screenFrame; title: "테두리 두께"; from: 2; to: 16; unit: "px"; value: root.cfg.screenFrameThickness
                            onMoved: (v) => root.cfg.screenFrameThickness = v }
                        SwitchRow { title: "바탕화면 오른쪽 클릭 메뉴"; desc: "바탕화면 위에 투명한 판을 깔아 클릭을 받는다. 켜 두면 바탕화면 아이콘은 누를 수 없다"
                            checked: root.cfg.desktopMenu; onToggled: root.cfg.desktopMenu = !root.cfg.desktopMenu }
                        Section { text: "창 관리" }
                        SwitchRow { title: "작업 표시줄 숨기기"; desc: "Windows 작업 표시줄을 숨긴다. YASB 가 꺼지면 자동으로 다시 나타난다"; checked: root.cfg.hideTaskbar
                            onToggled: root.cfg.hideTaskbar = !root.cfg.hideTaskbar }
                        ChoiceRow { title: "Astur 워크스페이스"; desc: "모니터마다 따로 1~10번을 갖거나, 모든 모니터를 묶어 같이 바꾼다 (astur.conf 에 바로 쓴다)"; current: root.cfg.asturWorkspaceMode
                            options: [{ v: "per_monitor", t: "모니터마다 따로" }, { v: "shared", t: "모든 모니터 묶기" }]
                            onPicked: (v) => root.cfg.asturWorkspaceMode = v }
                        SwitchRow { title: "드롭 선반"; desc: "화면 오른쪽 가장자리 가운데로 파일을 끌어 오면 잠깐 올려 둘 수 있다"; checked: root.cfg.dropover
                            onToggled: root.cfg.dropover = !root.cfg.dropover }
                    }

                    // ======================================== 잠금 화면
                    Column {
                        visible: root.page === "lock"
                        width: parent.width
                        spacing: 6
                        Section { text: "Windows 잠금 화면 그림" }
                        SwitchRow { title: "배경화면과 같은 그림으로"; desc: "배경화면을 바꿀 때 함께 바꾼다. Windows 설정 > 개인 설정 > 잠금 화면 이 '사진' 이어야 보인다"
                            checked: root.cfg.lockScreenSync; onToggled: root.cfg.lockScreenSync = !root.cfg.lockScreenSync }
                        ButtonRow { title: "지금 배경화면으로 맞추기"; label: "맞추기"; icon: "wallpaper"
                            onActivated: GlobalStates.lockScreenSyncRequested(root.wallpaperPath) }
                        Section { text: "대기 화면 (가짜 잠금 화면)" }
                        Rectangle {
                            width: parent.width
                            height: noteText.implicitHeight + 24
                            radius: Appearance.rounding.normal
                            color: FileStore.exists(root.idleHelper) ? Appearance.colors.colSecondaryContainer : Appearance.colors.colErrorContainer
                            StyledText {
                                id: noteText
                                x: 16; y: 12; width: parent.width - 32
                                wrapMode: Text.Wrap
                                color: FileStore.exists(root.idleHelper) ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnErrorContainer
                                text: FileStore.exists(root.idleHelper)
                                    ? "입력이 없으면 end4 대기 화면을 띄운다. 마우스를 움직이면 어두워졌던 화면만 밝아지고, 클릭하거나 키를 누르면 화면이 위로 올라가며 진짜 Windows 잠금으로 넘어간다. 진짜 잠금이 아니므로 Windows 자동 잠금(화면 보호기 / 절전 후 로그인)은 켜 둔다."
                                    : "입력 감시 도우미가 없다: " + root.idleHelper + "\n가이드 5-C 의 idlewatch 만들기를 따라 하고 YASB 를 다시 켠다."
                            }
                        }
                        SwitchRow { title: "대기 화면 쓰기"; checked: root.cfg.idleLock; onToggled: root.cfg.idleLock = !root.cfg.idleLock }
                        SliderRow { title: "띄우기까지"; from: 1; to: 30; unit: "분"; value: root.cfg.idleLockMinutes; onMoved: (v) => root.cfg.idleLockMinutes = v }
                        SliderRow { title: "어둡게 하기까지"; desc: "입력이 이만큼 없으면 대기 화면이 어두워진다. 마우스를 움직이면 바로 밝아진다 (모니터 밝기는 그대로)"; from: 1; to: 60; unit: "분"; value: root.cfg.idleDimMinutes; onMoved: (v) => root.cfg.idleDimMinutes = v }
                        SwitchRow { title: "음악·영상 재생 중에는 띄우지 않기"; checked: root.cfg.idleLockSkipMedia; onToggled: root.cfg.idleLockSkipMedia = !root.cfg.idleLockSkipMedia }
                        ButtonRow { title: "미리보기"; desc: "잠그지 않고 모양만 본다. 아무 곳이나 누르면 닫힘"; label: "보기"; icon: "visibility"
                            onActivated: { win.visible = false; GlobalStates.idleLockPreviewRequested() } }
                    }

                    // ======================================== AI
                    Column {
                        visible: root.page === "ai"
                        width: parent.width
                        spacing: 6
                        Section { text: "왼쪽 사이드바 AI" }
                        ChoiceRow { title: "종류"; current: root.cfg.aiProvider
                            options: [{ v: "gemini", t: "Gemini" }, { v: "openai", t: "OpenAI 호환 / 로컬" }]
                            onPicked: (v) => { root.cfg.aiProvider = v; root.cfg.aiModel = "" } }
                        TextRow { visible: root.cfg.aiProvider === "openai"; title: "서버 주소"; desc: "Ollama http://localhost:11434/v1, LM Studio http://localhost:1234/v1"
                            value: root.cfg.aiEndpoint; onEdited: (v) => root.cfg.aiEndpoint = v }
                        TextRow { title: "모델"; desc: "Gemini 는 비우면 자동. 목록은 AI 페이지 톱니바퀴에서 불러올 수 있다"; value: root.cfg.aiModel; onEdited: (v) => root.cfg.aiModel = v }
                        TextRow { title: "API 키"; desc: "로컬 서버는 비워 둔다. settings.ini 에 그대로 저장된다"; password: true; value: root.cfg.aiApiKey; onEdited: (v) => root.cfg.aiApiKey = v }
                    }

                    // ======================================== 정보
                    Column {
                        visible: root.page === "about"
                        width: parent.width
                        spacing: 6
                        Section { text: "end4 for YASB" }
                        Row2 { title: "illogical-impulse (end4-pC) 의 Windows / YASB 3 이식판"; desc: "원본: github.com/pctrade/end4-pC (end-4/dots-hyprland 기반). GPL-3.0 을 따른다" }
                        ButtonRow { title: "설정 파일"; desc: FileStore.resolve("end4\\settings.ini"); label: "폴더 열기"; icon: "folder_open"
                            onActivated: { runner.command = 'explorer "' + FileStore.resolve("end4") + '"'; runner.run() } }
                        Section { text: "단축키" }
                        Repeater {
                            model: [
                                ["Ctrl+Alt+N", "오른쪽 사이드바"], ["Ctrl+Alt+A", "왼쪽 사이드바"], ["Ctrl+Alt+W", "개요 (워크스페이스·검색)"],
                                ["Ctrl+Alt+T", "배경화면 고르기"], ["Ctrl+Alt+I", "설정"], ["Ctrl+Alt+End", "전원 메뉴"],
                                ["Ctrl+Alt+G", "오버레이 (조준점 포함)"], ["Ctrl+Alt+X", "화면 번역"]
                            ]
                            delegate: Row2 { required property var modelData; title: modelData[1]
                                StyledText { text: parent.parent.modelData[0]; font.weight: Font.DemiBold; color: Appearance.colors.colPrimary } }
                        }
                        ButtonRow { title: "YASB 다시 불러오기"; label: "다시 불러오기"; icon: "restart_alt"
                            onActivated: { runner.command = "yasbc reload"; runner.run() } }
                    }
                }
            }
        }
    }
}

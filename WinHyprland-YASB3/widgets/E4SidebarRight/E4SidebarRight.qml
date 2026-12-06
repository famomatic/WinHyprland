// end4 오른쪽 사이드바 (sidebarRight)의 YASB 이식본. GPL-3.0
// 바의 hidden 슬롯에 넣는다. 시계 / 상태 아이콘을 누르거나 단축키(기본 Ctrl+Alt+N)로 연다.
// 위에서부터: 배너(사용자·전원) / 빠른 설정 / 밝기·소리 / 미디어 / 알림 / 달력·할 일·타이머
import QtQuick
import QtQuick.Effects
import QtQuick.Controls
import QtCore
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        // 단축키. 모든 모니터 바가 같은 키를 잡으면 충돌하므로 주 모니터에서만 등록된다
        property string hotkey: "ctrl+alt+n"
        property real gap: 6
        property int bottomExpandedHeight: 370
        property string reloadCommand: "yasbc reload"
        // 배너 그림. 비우면 Windows 배경화면
        property string bannerImage: ""
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0
    readonly property real pad: 10

    // ---------------------------------------------------------------- 서비스
    AudioOutput { id: speaker }
    AudioInput { id: mic }
    DoNotDisturb { id: dnd }
    WindowsTheme { id: winTheme }
    PowerSession { id: session }
    NetworkConnections { id: net }
    // Wi-Fi 목록·켜고 끄기·연결은 NetworkConnections 가 아니라 WifiNetworks 가 맡는다
    WifiNetworks { id: wifi; watching: wifiDialog.shown }
    BluetoothMonitor { id: bt; watching: popup.visible }
    NotificationCenter { id: notif }
    NowPlaying { id: nowPlaying; positionInterval: popup.visible ? 1000 : 10000 }
    DisplayBrightness { id: bright; window: root.Window.window }
    Process { id: runner; shell: true }
    function run(cmd) { runner.command = cmd; runner.run() }

    // 주 모니터 바에서만 단축키를 등록한다
    Instantiator {
        model: root.primary && root.settings.hotkey !== "" ? 1 : 0
        delegate: Hotkey {
            keys: root.settings.hotkey
            onActivated: root.toggle()
        }
    }
    Connections {
        target: GlobalStates
        function onSidebarRightRequested(screenName, action) {
            if (screenName !== root.bar.screenName) {
                if (popup.visible) popup.close()
                return
            }
            if (action === "close") { if (popup.visible) popup.close() }
            else if (action === "open") { if (!popup.visible) root.open() }
            else root.toggle()
        }
    }

    function toggle() { if (popup.visible) popup.close(); else open() }
    function open() {
        session.refresh()
        PowerModes.refresh()
        speaker.refreshApps()
        powerRow = false
        place()
        popup.open()
    }
    function place() {
        const scr = root.Screen
        const g = settings.gap
        const barBottom = root.bar.mapToGlobal(0, root.bar.height).y
        popup.width = Math.min(Config.store.sidebarWidth, scr.width - g * 2)
        popup.x = Math.round(scr.virtualX + scr.width - popup.width - g)
        popup.y = Math.round(barBottom + g)
        popup.height = Math.round(scr.virtualY + scr.height - popup.y - g)
    }
    property bool powerRow: false

    // ---------------------------------------------------------------- 상태 글자
    readonly property var primaryNet: net.primary || ({})
    readonly property string netIcon: {
        const p = primaryNet
        if (p.kind === "ethernet") return "lan"
        if (p.kind === "wifi") {
            const s = p.signal
            return s >= 80 ? "signal_wifi_4_bar" : s >= 60 ? "network_wifi_3_bar" : s >= 40 ? "network_wifi_2_bar" : s >= 20 ? "network_wifi_1_bar" : "signal_wifi_0_bar"
        }
        return wifi.enabled ? "signal_wifi_statusbar_not_connected" : "signal_wifi_off"
    }
    readonly property string netStatus: {
        const p = primaryNet
        if (p.kind === "ethernet") return "이더넷"
        if (p.kind === "wifi") return p.name || p.ssid || "Wi-Fi"
        return wifi.enabled ? "연결 안 됨" : "꺼짐"
    }
    readonly property string btStatus: {
        if (!bt.radioOn) return "꺼짐"
        const names = bt.connected || []
        return names.length ? names.join(", ") : "켜짐"
    }
    readonly property string volumeIcon: !speaker.available || speaker.muted || speaker.volume === 0 ? "volume_off"
        : speaker.volume < 34 ? "volume_mute" : speaker.volume < 67 ? "volume_down" : "volume_up"
    readonly property bool performance: PowerModes.acModeId === "performance"
    function uptimeText(sec) {
        sec = Math.floor(sec || 0)
        const d = Math.floor(sec / 86400), h = Math.floor(sec % 86400 / 3600), m = Math.floor(sec % 3600 / 60)
        return (d > 0 ? d + "일 " : "") + (h > 0 ? h + "시간 " : "") + m + "분"
    }

    // 알림을 앱별로 묶기 (최신 그룹이 위)
    readonly property var groups: {
        const map = {}, order = []
        for (const n of (notif.notifications || [])) {
            const k = n.appId || n.appName || "?"
            if (!map[k]) { map[k] = []; order.push(k) }
            map[k].push(n)
        }
        return order.map(k => map[k])
    }

    // ================================================================ 팝업
    BackdropPopup {
        id: popup
        property real reveal: 0
        title: "end4 Sidebar"
        anchor: root
        theme: root.theme
        backdropItem: surface
        font.family: Appearance.font.family.main
        enter: NumberAnimation { target: popup; property: "reveal"; to: 1; duration: Appearance.animation.elementMoveEnter.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve }
        exit: NumberAnimation { target: popup; property: "reveal"; to: 0; duration: Appearance.animation.elementMoveExit.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveExit.bezierCurve }
        onVisibleChanged: {
            if (!visible) {
                reveal = 0
                wifiDialog.shown = false; btDialog.shown = false; audioDialog.shown = false; micDialog.shown = false
            }
        }

        Rectangle {
            id: surface
            width: parent.width
            height: parent.height
            x: (1 - popup.reveal) * 60
            opacity: popup.reveal
            radius: Appearance.rounding.screenRounding - root.settings.gap + 5
            color: Appearance.colors.colUiBackground
            border.width: 1
            border.color: ColorUtils.transparentize(Appearance.colors.colLayer0Border, 0.5)
            focus: true
            Keys.onEscapePressed: popup.close()

            Column {
                id: sections
                x: root.pad; y: root.pad
                width: parent.width - root.pad * 2
                spacing: root.pad

                // ------------------------------------------------ 배너
                Rectangle {
                    id: banner
                    visible: Config.store.sidebarShowBanner
                    width: parent.width
                    height: visible ? 150 : 0
                    radius: Appearance.rounding.normal
                    color: Appearance.colors.colLayer1
                    clip: true
                    Item {
                        id: bannerArt
                        anchors.fill: parent
                        visible: false
                        layer.enabled: true
                        Image {
                            id: bannerImg
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            cache: false
                            asynchronous: true
                            sourceSize.width: 900
                            readonly property string wantSource: root.settings.bannerImage !== "" ? root.settings.bannerImage
                                : GlobalStates.wallUrl
                            source: wantSource
                        }
                    }
                    MultiEffect {
                        anchors.fill: parent
                        source: bannerArt
                        visible: bannerImg.status === Image.Ready
                        maskEnabled: true
                        maskSource: bannerMask
                        opacity: 0.85
                    }
                    Item { id: bannerMask; anchors.fill: parent; visible: false; layer.enabled: true
                        Rectangle { anchors.fill: parent; radius: banner.radius } }
                    Rectangle {
                        anchors.fill: parent
                        radius: banner.radius
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: ColorUtils.transparentize(Appearance.colors.colLayer0Base, 0.8) }
                            GradientStop { position: 1.0; color: ColorUtils.transparentize(Appearance.colors.colLayer0Base, 0.15) }
                        }
                    }
                    // 날짜
                    StyledText {
                        x: 16; y: 12
                        text: new Date().toLocaleDateString(Qt.locale("ko_KR"), "M월 d일 dddd")
                        font.pixelSize: Appearance.font.pixelSize.larger
                        font.weight: Font.DemiBold
                        color: Appearance.colors.colOnLayer0
                    }
                    // 사용자
                    Row {
                        visible: !root.powerRow
                        x: 12
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 12
                        spacing: 10
                        Rectangle {
                            id: avatarBox
                            width: 44; height: 44; radius: 22
                            color: Appearance.colors.colPrimaryContainer
                            Image { id: avatarImg; anchors.fill: parent; source: session.avatar || ""; visible: false; fillMode: Image.PreserveAspectCrop; layer.enabled: true }
                            MultiEffect { anchors.fill: parent; source: avatarImg; visible: avatarImg.status === Image.Ready; maskEnabled: true; maskSource: avatarMask }
                            Item { id: avatarMask; anchors.fill: parent; visible: false; layer.enabled: true; Rectangle { anchors.fill: parent; radius: 22 } }
                            MaterialSymbol { anchors.centerIn: parent; visible: avatarImg.status !== Image.Ready; text: "person"; fill: 1; iconSize: 26; color: Appearance.colors.colOnPrimaryContainer }
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            StyledText { text: session.userName || "사용자"; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
                            StyledText { text: "켜진 지 • " + root.uptimeText(session.uptime); font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colOnLayer0; opacity: 0.7 }
                        }
                    }
                    // 버튼
                    Rectangle {
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 8
                        width: btnRow.implicitWidth + 8
                        height: 44
                        radius: 22
                        color: ColorUtils.transparentize(Appearance.colors.colLayer1Base, 0.25)
                        Row {
                            id: btnRow
                            anchors.centerIn: parent
                            spacing: 2
                            Repeater {
                                model: root.powerRow
                                    ? [ { i: "lock", t: "잠금", a: "lock" }, { i: "bedtime", t: "절전", a: "sleep" }, { i: "logout", t: "로그아웃", a: "signout" },
                                        { i: "restart_alt", t: "다시 시작", a: "restart" }, { i: "power_settings_new", t: "시스템 종료", a: "shutdown" }, { i: "close", t: "닫기", a: "back" } ]
                                    : [ { i: "restart_alt", t: "YASB 다시 불러오기", a: "reload" }, { i: "settings", t: "설정", a: "settings" }, { i: "mode_off_on", t: "전원", a: "power" } ]
                                delegate: RippleButton {
                                    id: bannerBtn
                                    required property var modelData
                                    implicitWidth: 36; implicitHeight: 36; buttonRadius: 18
                                    colBackgroundHover: Appearance.colors.colLayer1Hover
                                    tooltip: modelData.t
                                    onClicked: {
                                        const a = modelData.a
                                        if (a === "reload") root.run(root.settings.reloadCommand)
                                        else if (a === "settings") { popup.close(); GlobalStates.settingsRequested() }
                                        else if (a === "power") { popup.close(); GlobalStates.openSession(root.bar.screenName) }
                                        else if (a === "back") root.powerRow = false
                                        else { popup.close(); session.run(a) }
                                    }
                                    MaterialSymbol { anchors.centerIn: parent; text: bannerBtn.modelData.i; iconSize: 20
                                        color: bannerBtn.modelData.a === "shutdown" ? Appearance.colors.colError : Appearance.colors.colOnLayer1 }
                                }
                            }
                        }
                    }
                }

                // ------------------------------------------------ 빠른 설정 (5칸 격자)
                Rectangle {
                    id: toggles
                    width: parent.width
                    height: toggleCol.implicitHeight + 12
                    radius: Appearance.rounding.normal
                    color: Appearance.colors.colLayer1
                    readonly property real sp: 6
                    readonly property real cellW: (width - 12 - sp * 4) / 5
                    function w(n) { return cellW * n + sp * (n - 1) }
                    Column {
                        id: toggleCol
                        x: 6; y: 6
                        spacing: toggles.sp
                        Row {
                            spacing: toggles.sp
                            QuickToggle {
                                width: toggles.w(2); expanded: true; hasMenu: true
                                icon: root.netIcon; name: "인터넷"; status: root.netStatus
                                toggled: root.primaryNet.kind === "ethernet" || wifi.enabled
                                onToggleRequested: wifi.setEnabled(!wifi.enabled)
                                onMenuRequested: { wifi.scan(); wifiDialog.shown = true }
                            }
                            QuickToggle {
                                width: toggles.w(2); expanded: true; hasMenu: true
                                icon: bt.radioOn ? ((bt.connected || []).length ? "bluetooth_connected" : "bluetooth") : "bluetooth_disabled"
                                name: "블루투스"; status: root.btStatus
                                toggled: bt.radioOn
                                onToggleRequested: bt.setRadio(!bt.radioOn)
                                onMenuRequested: { bt.scan(); btDialog.shown = true }
                            }
                            QuickToggle {
                                width: toggles.w(1)
                                icon: "do_not_disturb_on"; name: "방해 금지"
                                available: dnd.available
                                toggled: dnd.active
                                onToggleRequested: dnd.toggle("priority")
                            }
                        }
                        Row {
                            spacing: toggles.sp
                            QuickToggle {
                                width: toggles.w(1); hasMenu: true
                                icon: mic.muted ? "mic_off" : "mic"; name: "마이크"
                                available: mic.available
                                toggled: !mic.muted
                                onToggleRequested: mic.toggleMute()
                                onMenuRequested: micDialog.shown = true
                            }
                            QuickToggle {
                                width: toggles.w(1)
                                icon: "dark_mode"; name: "어두운 모드"
                                toggled: Config.store.darkMode
                                onToggleRequested: { Config.store.darkMode = !Config.store.darkMode; winTheme.setDark(Config.store.darkMode) }
                            }
                            QuickToggle {
                                width: toggles.w(1)
                                icon: "bolt"; name: "최고 성능"
                                available: PowerModes.supported
                                toggled: root.performance
                                onToggleRequested: {
                                    const m = root.performance ? "balanced" : "performance"
                                    PowerModes.setMode(m, "ac"); PowerModes.setMode(m, "dc")
                                }
                            }
                            QuickToggle {
                                width: toggles.w(2); expanded: true; hasMenu: true
                                icon: root.volumeIcon; name: "소리"; status: speaker.deviceName || "출력 장치 없음"
                                available: speaker.available
                                toggled: !speaker.muted
                                onToggleRequested: speaker.toggleMute()
                                onMenuRequested: { speaker.refreshApps(); audioDialog.shown = true }
                            }
                        }
                    }
                }

                // ------------------------------------------------ 밝기 / 소리 / 마이크
                Rectangle {
                    visible: Config.store.sidebarShowSliders
                    width: parent.width
                    height: visible ? sliderCol.implicitHeight + 8 : 0
                    radius: Appearance.rounding.normal
                    color: Appearance.colors.colLayer1
                    Column {
                        id: sliderCol
                        x: 12; y: 4
                        width: parent.width - 24
                        StyledSlider {
                            visible: bright.available
                            width: parent.width; trackHeight: 26
                            icon: "brightness_medium"
                            value: bright.brightness / 100
                            onMoved: (v) => bright.setBrightness(Math.round(v * 100))
                        }
                        StyledSlider {
                            width: parent.width; trackHeight: 26
                            icon: root.volumeIcon
                            value: speaker.volume / 100
                            onMoved: (v) => speaker.setVolume(Math.round(v * 100))
                        }
                        StyledSlider {
                            visible: Config.store.sidebarShowMicSlider && mic.available
                            width: parent.width; trackHeight: 26
                            icon: mic.muted ? "mic_off" : "mic"
                            value: mic.volume / 100
                            onMoved: (v) => mic.setVolume(Math.round(v * 100))
                        }
                    }
                }

                // ------------------------------------------------ 미디어
                MediaCard {
                    visible: Config.store.sidebarShowMedia && nowPlaying.available && nowPlaying.title !== ""
                    width: parent.width
                    height: visible ? implicitHeight : 0
                    player: nowPlaying
                }

                // ------------------------------------------------ 알림
                Rectangle {
                    id: notifCard
                    width: parent.width
                    height: Math.max(120, surface.height - root.pad * 2 - y - (bottomGroup.visible ? bottomGroup.height + sections.spacing : 0))
                    radius: Appearance.rounding.normal
                    color: Appearance.colors.colLayer1
                    clip: true

                    ListView {
                        id: notifList
                        x: 5; y: 5
                        width: parent.width - 10
                        height: parent.height - statusRow.height - 15
                        spacing: 5
                        clip: true
                        model: root.groups
                        delegate: NotificationGroup {
                            required property var modelData
                            width: notifList.width
                            items: modelData
                            center: notif
                        }
                        add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 } }
                        displaced: Transition { NumberAnimation { property: "y"; duration: 250; easing.type: Easing.OutCubic } }
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                    }
                    Column {
                        anchors.centerIn: notifList
                        visible: root.groups.length === 0
                        spacing: 6
                        MaterialSymbol { anchors.horizontalCenter: parent.horizontalCenter; text: "notifications_active"; iconSize: 64; color: Appearance.colors.colOutlineVariant }
                        StyledText {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: notif.allowed ? "알림 없음" : "알림을 읽을 권한이 없어요"
                            color: Appearance.colors.colSubtext
                        }
                        RippleButton {
                            anchors.horizontalCenter: parent.horizontalCenter
                            visible: !notif.allowed
                            implicitWidth: permText.implicitWidth + 28; implicitHeight: 34; buttonRadius: 17
                            colBackground: Appearance.colors.colSecondaryContainer
                            colBackgroundHover: Appearance.colors.colSecondaryContainerHover
                            onClicked: root.run('start "" ms-settings:privacy-notifications')
                            StyledText { id: permText; anchors.centerIn: parent; text: "권한 설정 열기"; color: Appearance.colors.colOnSecondaryContainer }
                        }
                    }
                    // 상태 줄: 방해 금지 / 개수 / 모두 지우기
                    Row {
                        id: statusRow
                        x: 5
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 5
                        width: parent.width - 10
                        height: 36
                        spacing: 4
                        // end4 의 "조용히" 버튼: end4 알림 팝업만 끈다 (알림은 여기 계속 쌓임)
                        RippleButton {
                            implicitWidth: 52; implicitHeight: 36; buttonRadius: 18
                            toggled: Config.store.notificationsSilent
                            colBackground: Appearance.colors.colLayer2
                            colBackgroundHover: Appearance.colors.colLayer2Hover
                            tooltip: Config.store.notificationsSilent ? "알림 팝업 켜기" : "알림 팝업 끄기"
                            onClicked: Config.store.notificationsSilent = !Config.store.notificationsSilent
                            MaterialSymbol { anchors.centerIn: parent; text: "notifications_paused"; iconSize: 20; fill: Config.store.notificationsSilent ? 1 : 0
                                color: Config.store.notificationsSilent ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer2 }
                        }
                        Rectangle {
                            width: parent.width - 52 * 2 - 8
                            height: 36; radius: 18
                            color: Appearance.colors.colLayer2
                            StyledText { anchors.centerIn: parent; text: "알림 " + (notif.notifications || []).length + "개"; color: Appearance.colors.colOnLayer2 }
                        }
                        RippleButton {
                            implicitWidth: 52; implicitHeight: 36; buttonRadius: 18
                            colBackground: Appearance.colors.colLayer2
                            colBackgroundHover: Appearance.colors.colLayer2Hover
                            tooltip: "모두 지우기"
                            onClicked: notif.clearAll()
                            MaterialSymbol { anchors.centerIn: parent; text: "delete_sweep"; iconSize: 20; color: Appearance.colors.colOnLayer2 }
                        }
                    }
                }

                // ------------------------------------------------ 달력 / 할 일 / 타이머
                Rectangle {
                    id: bottomGroup
                    visible: Config.store.sidebarShowBottom
                    width: parent.width
                    readonly property bool collapsed: Config.store.sidebarBottomCollapsed
                    height: collapsed ? 50 : root.settings.bottomExpandedHeight
                    Behavior on height { NumberAnimation { duration: Appearance.animation.elementResize.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementResize.bezierCurve } }
                    radius: Appearance.rounding.normal
                    color: Appearance.colors.colLayer1
                    clip: true

                    Row {
                        id: tabRow
                        x: 6; y: 6
                        spacing: 4
                        Repeater {
                            model: [{ i: "calendar_month", t: "달력" }, { i: "checklist", t: "할 일" }, { i: "timer", t: "타이머" }]
                            delegate: RippleButton {
                                id: tabBtn
                                required property var modelData
                                required property int index
                                readonly property bool active: Config.store.sidebarBottomTab === index
                                toggled: active
                                implicitHeight: 38
                                implicitWidth: tabInner.implicitWidth + 24
                                buttonRadius: 19
                                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                                colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                                colBackgroundHover: Appearance.colors.colLayer1Hover
                                onClicked: { Config.store.sidebarBottomTab = index; Config.store.sidebarBottomCollapsed = false }
                                Row {
                                    id: tabInner
                                    anchors.centerIn: parent
                                    spacing: 6
                                    MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: tabBtn.modelData.i; iconSize: 20; fill: tabBtn.active ? 1 : 0
                                        color: tabBtn.active ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1 }
                                    StyledText { anchors.verticalCenter: parent.verticalCenter; text: tabBtn.modelData.t
                                        color: tabBtn.active ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1 }
                                }
                            }
                        }
                    }
                    RippleButton {
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        y: 6
                        implicitWidth: 38; implicitHeight: 38; buttonRadius: 19
                        colBackgroundHover: Appearance.colors.colLayer1Hover
                        tooltip: bottomGroup.collapsed ? "펼치기" : "접기"
                        onClicked: Config.store.sidebarBottomCollapsed = !Config.store.sidebarBottomCollapsed
                        MaterialSymbol { anchors.centerIn: parent; text: "expand_more"; iconSize: 22; color: Appearance.colors.colOnLayer1
                            rotation: bottomGroup.collapsed ? 180 : 0
                            Behavior on rotation { NumberAnimation { duration: 200 } } }
                    }
                    Item {
                        x: 12
                        y: tabRow.y + tabRow.height + 10
                        width: parent.width - 24
                        height: root.settings.bottomExpandedHeight - y - 12
                        opacity: bottomGroup.collapsed ? 0 : 1
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                        CalendarWidget { anchors.fill: parent; visible: Config.store.sidebarBottomTab === 0 }
                        TodoWidget { anchors.fill: parent; visible: Config.store.sidebarBottomTab === 1 }
                        TimerWidget { anchors.fill: parent; visible: Config.store.sidebarBottomTab === 2 }
                    }
                }
            }

            // ================================================ 대화 상자
            // Wi-Fi
            SidebarDialog {
                id: wifiDialog
                title: "Wi-Fi"
                showSwitch: true
                switchChecked: wifi.enabled
                onSwitchToggled: wifi.setEnabled(!wifi.enabled)
                onClosed: shown = false
                property string askFor: ""
                ListView {
                    anchors.fill: parent
                    clip: true
                    spacing: 4
                    model: wifi.networks
                    header: StyledText {
                        width: parent ? parent.width : 0
                        height: visible ? 26 : 0
                        visible: wifi.scanning || wifi.connecting || wifi.error !== ""
                        text: wifi.error !== "" ? wifi.error : wifi.connecting ? (wifi.connectingTo + " 연결 중...") : "찾는 중..."
                        color: wifi.error !== "" ? Appearance.colors.colError : Appearance.colors.colSubtext
                        font.pixelSize: Appearance.font.pixelSize.smaller
                    }
                    delegate: Rectangle {
                        id: wifiItem
                        // WifiNetworks.networks 는 목록 모델이라 역할 이름으로 받는다
                        required property string ssid
                        required property int quality
                        required property bool secured
                        required property bool connected
                        required property bool known
                        readonly property bool asking: wifiDialog.askFor === ssid
                        width: ListView.view.width
                        height: asking ? 100 : 48
                        radius: Appearance.rounding.small
                        color: wma.containsMouse ? Appearance.colors.colLayer3Hover : (connected ? Appearance.colors.colSecondaryContainer : "transparent")
                        MouseArea {
                            id: wma
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (wifiItem.connected) return
                                if (wifiItem.known || !wifiItem.secured) wifi.connectTo(wifiItem.ssid, "", true)
                                else wifiDialog.askFor = wifiItem.ssid
                            }
                        }
                        Row {
                            x: 12; y: 12
                            spacing: 10
                            MaterialSymbol { text: wifiItem.quality >= 80 ? "signal_wifi_4_bar" : wifiItem.quality >= 60 ? "network_wifi_3_bar" : wifiItem.quality >= 40 ? "network_wifi_2_bar" : "network_wifi_1_bar"
                                iconSize: 22; color: Appearance.colors.colOnSurface }
                            StyledText { text: wifiItem.ssid || "(숨겨진 네트워크)"; color: Appearance.colors.colOnSurface; width: wifiDialog.width - 170; elide: Text.ElideRight }
                        }
                        Row {
                            anchors.right: parent.right; anchors.rightMargin: 12; y: 12
                            spacing: 6
                            StyledText { visible: wifiItem.connected; text: "연결됨"; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colPrimary }
                            MaterialSymbol { visible: wifiItem.secured; text: "lock"; iconSize: 18; color: Appearance.colors.colSubtext }
                            RippleButton {
                                visible: wifiItem.connected
                                implicitWidth: 26; implicitHeight: 26; buttonRadius: 13
                                tooltip: "연결 끊기"
                                onClicked: wifi.disconnectNetwork()
                                MaterialSymbol { anchors.centerIn: parent; text: "close"; iconSize: 16; color: Appearance.colors.colOnSurface }
                            }
                        }
                        // 암호 입력
                        Rectangle {
                            visible: wifiItem.asking
                            x: 12; y: 54
                            width: parent.width - 24; height: 38
                            radius: 19
                            color: Appearance.colors.colLayer2
                            border.width: 2; border.color: Appearance.colors.colPrimary
                            TextField {
                                id: pw
                                x: 14; width: parent.width - 60
                                anchors.verticalCenter: parent.verticalCenter
                                echoMode: TextInput.Password
                                placeholderText: "암호"
                                placeholderTextColor: Appearance.colors.colSubtext
                                color: Appearance.colors.colOnLayer2
                                background: null
                                onVisibleChanged: if (visible) { text = ""; forceActiveFocus() }
                                onAccepted: { wifi.connectTo(wifiItem.ssid, text, true); wifiDialog.askFor = "" }
                            }
                            RippleButton {
                                anchors.right: parent.right; anchors.rightMargin: 4
                                anchors.verticalCenter: parent.verticalCenter
                                implicitWidth: 30; implicitHeight: 30; buttonRadius: 15
                                colBackground: Appearance.colors.colPrimary
                                colBackgroundHover: Appearance.colors.colPrimaryHover
                                onClicked: { wifi.connectTo(wifiItem.ssid, pw.text, true); wifiDialog.askFor = "" }
                                MaterialSymbol { anchors.centerIn: parent; text: "check"; iconSize: 18; color: Appearance.colors.colOnPrimary }
                            }
                        }
                    }
                }
            }

            // 블루투스
            SidebarDialog {
                id: btDialog
                title: "블루투스"
                showSwitch: true
                switchChecked: bt.radioOn
                onSwitchToggled: bt.setRadio(!bt.radioOn)
                onClosed: shown = false

                // 인라인 component 는 바깥 id(bt 등)를 못 보므로 Component 로 둔다
                Component {
                    id: btRowDelegate
                Rectangle {
                    id: btItem
                    // BluetoothMonitor.devices / nearby 는 목록 모델이라 역할 이름으로 받는다
                    required property string address
                    required property string name
                    required property string kind
                    required property bool connected
                    required property bool known
                    required property int battery
                    width: btCol.width
                    height: 52
                    radius: Appearance.rounding.small
                    color: bma.containsMouse ? Appearance.colors.colLayer3Hover : (connected ? Appearance.colors.colSecondaryContainer : "transparent")
                    MouseArea {
                        id: bma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { if (btItem.connected) bt.disconnectDevice(btItem.address); else bt.connectDevice(btItem.address) }
                    }
                    MaterialSymbol {
                        x: 12; anchors.verticalCenter: parent.verticalCenter
                        iconSize: 22; color: Appearance.colors.colOnSurface
                        text: {
                            const k = (btItem.kind || "").toLowerCase()
                            return k.indexOf("head") >= 0 || k.indexOf("audio") >= 0 ? "headphones" : k.indexOf("mouse") >= 0 ? "mouse"
                                 : k.indexOf("keyboard") >= 0 ? "keyboard" : k.indexOf("phone") >= 0 ? "phone_android" : "bluetooth"
                        }
                    }
                    Column {
                        x: 46; anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 100
                        StyledText { width: parent.width; elide: Text.ElideRight; text: btItem.name || btItem.address; color: Appearance.colors.colOnSurface }
                        StyledText {
                            font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext
                            text: (btItem.connected ? "연결됨" : btItem.known ? "등록됨" : "주변 기기")
                                + (btItem.battery >= 0 ? "  \u2022  배터리 " + btItem.battery + "%" : "")
                        }
                    }
                    StyledText {
                        anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
                        visible: bt.pending === btItem.address
                        text: "..."
                        color: Appearance.colors.colPrimary
                    }
                }
                }

                Flickable {
                    anchors.fill: parent
                    clip: true
                    contentHeight: btCol.implicitHeight
                    Column {
                        id: btCol
                        width: parent.width
                        spacing: 4
                        StyledText {
                            visible: bt.busy || bt.error !== ""
                            text: bt.error !== "" ? bt.error : "찾는 중..."
                            color: bt.error !== "" ? Appearance.colors.colError : Appearance.colors.colSubtext
                            font.pixelSize: Appearance.font.pixelSize.smaller
                        }
                        Repeater { model: bt.devices; delegate: btRowDelegate }
                        StyledText {
                            topPadding: 8
                            visible: bt.nearby.count > 0
                            text: "주변 기기"
                            font.weight: Font.DemiBold
                            color: Appearance.colors.colSubtext
                        }
                        Repeater { model: bt.nearby; delegate: btRowDelegate }
                    }
                }
            }

            // 소리 출력 + 앱별 볼륨
            SidebarDialog {
                id: audioDialog
                title: "소리 출력"
                onClosed: shown = false
                cardHeight: surface.height * 0.72
                Flickable {
                    anchors.fill: parent
                    clip: true
                    contentHeight: audioCol.implicitHeight
                    Column {
                        id: audioCol
                        width: parent.width
                        spacing: 4
                        Repeater {
                            model: speaker.devices || []
                            delegate: RippleButton {
                                id: devBtn
                                required property var modelData
                                width: audioCol.width; implicitHeight: 44
                                buttonRadius: Appearance.rounding.small
                                colBackgroundHover: Appearance.colors.colLayer3Hover
                                onClicked: speaker.setDevice(modelData.id)
                                MaterialSymbol { x: 10; anchors.verticalCenter: parent.verticalCenter; iconSize: 22; fill: devBtn.modelData.current ? 1 : 0
                                    text: devBtn.modelData.current ? "radio_button_checked" : "radio_button_unchecked"
                                    color: devBtn.modelData.current ? Appearance.colors.colPrimary : Appearance.colors.colOnSurface }
                                StyledText { x: 44; width: parent.width - 54; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight
                                    text: devBtn.modelData.name; color: Appearance.colors.colOnSurface }
                            }
                        }
                        StyledText {
                            topPadding: 10; bottomPadding: 4
                            text: "앱별 볼륨"
                            font.weight: Font.DemiBold
                            color: Appearance.colors.colSubtext
                            visible: (speaker.apps || []).length > 0
                        }
                        Repeater {
                            model: speaker.apps || []
                            delegate: Item {
                                id: appRow
                                required property var modelData
                                width: audioCol.width; height: 52
                                Image { x: 6; anchors.verticalCenter: parent.verticalCenter; width: 28; height: 28; sourceSize: Qt.size(56, 56); source: appRow.modelData.icon || "" }
                                Column {
                                    x: 44; width: parent.width - 52
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: -6
                                    StyledText { text: appRow.modelData.name; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colOnSurface }
                                    StyledSlider {
                                        width: parent.width; trackHeight: 10
                                        value: appRow.modelData.volume / 100
                                        onMoved: (v) => speaker.setAppVolume(appRow.modelData.key, Math.round(v * 100))
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 마이크 입력
            SidebarDialog {
                id: micDialog
                title: "마이크 입력"
                onClosed: shown = false
                Column {
                    anchors.fill: parent
                    spacing: 4
                    StyledSlider {
                        width: parent.width; trackHeight: 26
                        icon: mic.muted ? "mic_off" : "mic"
                        value: mic.volume / 100
                        onMoved: (v) => mic.setVolume(Math.round(v * 100))
                    }
                    Repeater {
                        model: mic.devices || []
                        delegate: RippleButton {
                            id: micBtn
                            required property var modelData
                            width: parent.width; implicitHeight: 44
                            buttonRadius: Appearance.rounding.small
                            colBackgroundHover: Appearance.colors.colLayer3Hover
                            onClicked: mic.setDevice(modelData.id)
                            MaterialSymbol { x: 10; anchors.verticalCenter: parent.verticalCenter; iconSize: 22; fill: micBtn.modelData.current ? 1 : 0
                                text: micBtn.modelData.current ? "radio_button_checked" : "radio_button_unchecked"
                                color: micBtn.modelData.current ? Appearance.colors.colPrimary : Appearance.colors.colOnSurface }
                            StyledText { x: 44; width: parent.width - 54; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight
                                text: micBtn.modelData.name; color: Appearance.colors.colOnSurface }
                        }
                    }
                }
            }
        }
    }
}

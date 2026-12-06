// end4 DynamicIsland 의 YASB 이식본: 바 가운데 알약이 상황에 따라 모양을 바꾼다. GPL-3.0
//   우선순위: 볼륨·밝기 OSD > 새 알림 > 미디어 > 평소(사진·시계·상태)
//   - 미디어: 도는 앨범 아트 + 실제 소리 막대, 마우스를 올리거나 곡이 바뀌면 제목이 펼쳐진다
//   - 다른 상태가 같이 있으면 오른쪽에 작은 동그라미(배지)로 보이고, 누르면 그 상태를 본다
//   누르기: 평소 = 오른쪽 사이드바, 미디어 = 미디어 패널, 알림 = 그 앱 열기
// config.yaml 의 center 에 넣는다 (E4Clock 대신 써도 된다).
import QtQuick
import QtQuick.Effects
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property int notificationMs: 4500
        property int osdMs: 1500
        property int trackInfoMs: 4000
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    readonly property real pillH: 32
    PowerSession { id: session }
    AudioOutput { id: speaker }
    AudioInput { id: mic }
    NowPlaying { id: nowPlaying; positionInterval: 2000 }
    NotificationCenter { id: center; onNotificationsChanged: root.checkNotifs() }
    AudioLevels { id: levels; source: Config.store.audioSource !== "" ? Config.store.audioSource : "auto"; bands: 6; framerate: Math.max(10, Math.min(60, Config.store.barVizFps)); running: root.mode === "media" && nowPlaying.playing }

    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    // ---------------------------------------------------------------- 상태
    readonly property bool hasMedia: nowPlaying.available && nowPlaying.title !== ""
    property bool osdOn: false
    property bool notifOn: false
    property var notif: ({})
    property string manual: ""          // 배지로 고른 상태
    readonly property var activeList: {
        const l = []
        if (osdOn) l.push("osd")
        if (notifOn) l.push("notification")
        if (hasMedia) l.push("media")
        return l
    }
    readonly property string mode: manual !== "" && activeList.indexOf(manual) >= 0 ? manual : (activeList.length ? activeList[0] : "idle")
    readonly property var badges: activeList.filter(x => x !== mode && x !== "osd")

    // 볼륨 OSD
    property bool primed: false
    property string lastVol: ""
    Timer { interval: 2500; running: true; onTriggered: { root.lastVol = speaker.volume + "/" + speaker.muted; root.primed = true } }
    Connections {
        target: speaker
        function onVolumeChanged() {
            const v = speaker.volume + "/" + speaker.muted
            if (v === root.lastVol) return
            root.lastVol = v
            if (!root.primed) return
            root.osdOn = true; root.manual = ""; osdTimer.restart()
        }
    }
    Timer { id: osdTimer; interval: root.settings.osdMs; onTriggered: root.osdOn = false }

    // 새 알림
    property var known: ({})
    property bool notifPrimed: false
    Component.onCompleted: { const k = {}; for (const n of center.notifications) k[n.id] = true; known = k; notifPrimed = true }
    function checkNotifs() {
        if (!notifPrimed) return
        const k = known
        let fresh = null
        for (const n of center.notifications) { if (!k[n.id]) { k[n.id] = true; if (Date.now() - n.time < 60000) fresh = n } }
        known = k
        if (fresh && !Config.store.notificationsSilent) { notif = fresh; notifOn = true; manual = ""; notifTimer.restart() }
    }
    Timer { id: notifTimer; interval: root.settings.notificationMs; onTriggered: root.notifOn = false }

    // 곡이 바뀌면 잠깐 제목을 펼친다
    property bool trackInfo: false
    // NowPlaying 은 곡 정보가 바뀌면 playerChanged 를 보낸다
    property string lastTitle: ""
    Connections {
        target: nowPlaying
        function onPlayerChanged() {
            if (nowPlaying.title === root.lastTitle) return
            root.lastTitle = nowPlaying.title
            if (root.hasMedia) { root.trackInfo = true; trackTimer.restart() }
        }
    }
    Timer { id: trackTimer; interval: root.settings.trackInfoMs; onTriggered: root.trackInfo = false }
    readonly property bool mediaWide: mode === "media" && (trackInfo || hover.hovered)

    // ---------------------------------------------------------------- 폭
    TextMetrics { id: titleM; font.family: Appearance.font.family.main; font.pixelSize: Appearance.font.pixelSize.smaller; text: nowPlaying.title }
    readonly property real pillW: {
        switch (mode) {
        case "osd": return 150
        case "notification": return 260
        case "media": return mediaWide ? Math.min(300, 96 + titleM.advanceWidth) : 140
        default: return 150
        }
    }
    implicitWidth: pill.width + (badges.length ? badges.length * (pillH + 6) : 0) + 4
    implicitHeight: Appearance.sizes.baseBarHeight

    HoverHandler { id: hover }

    Rectangle {
        id: pill
        anchors.verticalCenter: parent.verticalCenter
        x: 2
        width: root.pillW
        height: root.pillH
        radius: height / 2
        color: Appearance.colors.colLayer1
        clip: true
        Behavior on width { NumberAnimation { duration: Appearance.animation.elementMove.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMove.bezierCurve } }

        // ------------------------------------------ 평소
        Item {
            anchors.fill: parent
            opacity: root.mode === "idle" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 180 } }
            Rectangle {
                id: avatar
                x: 4; anchors.verticalCenter: parent.verticalCenter
                width: root.pillH - 8; height: width; radius: width / 2
                color: Appearance.colors.colPrimaryContainer
                Image { id: avImg; anchors.fill: parent; source: session.avatar || ""; visible: false; fillMode: Image.PreserveAspectCrop; layer.enabled: true }
                MultiEffect { anchors.fill: parent; source: avImg; visible: avImg.status === Image.Ready; maskEnabled: true; maskSource: avMask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
                Item { id: avMask; anchors.fill: parent; visible: false; layer.enabled: true; Rectangle { anchors.fill: parent; radius: width / 2 } }
                MaterialSymbol { anchors.centerIn: parent; visible: avImg.status !== Image.Ready; text: "person"; fill: 1; iconSize: 16; color: Appearance.colors.colOnPrimaryContainer }
            }
            Row {
                anchors.right: parent.right; anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; visible: mic.available && mic.muted; text: "mic_off"; iconSize: 16; color: Appearance.colors.colOnLayer1 }
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; visible: Config.store.notificationsSilent; text: "notifications_paused"; iconSize: 16; color: Appearance.colors.colOnLayer1 }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Qt.formatTime(root.now, Config.store.clock24h ? "HH:mm" : "h:mm")
                    font.pixelSize: Appearance.font.pixelSize.normal
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                    color: Appearance.colors.colOnLayer1
                }
            }
        }

        // ------------------------------------------ 미디어
        Item {
            anchors.fill: parent
            opacity: root.mode === "media" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 180 } }
            Item {
                id: disc
                x: 4; anchors.verticalCenter: parent.verticalCenter
                width: root.pillH - 8; height: width
                Image { id: artImg; anchors.fill: parent; source: root.hasMedia ? nowPlaying.thumbnail : ""; fillMode: Image.PreserveAspectCrop; visible: false; layer.enabled: true; asynchronous: true }
                MultiEffect { anchors.fill: parent; source: artImg; visible: artImg.status === Image.Ready; maskEnabled: true; maskSource: discMask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
                Item { id: discMask; anchors.fill: parent; visible: false; layer.enabled: true; Rectangle { anchors.fill: parent; radius: width / 2 } }
                Rectangle { anchors.fill: parent; radius: width / 2; visible: artImg.status !== Image.Ready; color: Appearance.colors.colSecondaryContainer
                    MaterialSymbol { anchors.centerIn: parent; text: "music_note"; fill: 1; iconSize: 14; color: Appearance.colors.colOnSecondaryContainer } }
                RotationAnimation on rotation { running: nowPlaying.playing && root.mode === "media"; from: 0; to: 360; duration: 8000; loops: Animation.Infinite }
            }
            StyledText {
                x: disc.x + disc.width + 8
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - x - 50
                visible: root.mediaWide
                elide: Text.ElideRight
                text: nowPlaying.title
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colOnLayer1
            }
            // 소리 막대 (실제 출력 소리)
            Row {
                anchors.right: parent.right; anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Repeater {
                    model: 6
                    delegate: Rectangle {
                        required property int index
                        readonly property real lv: levels.levels && levels.levels.length > index ? levels.levels[index] : 0
                        anchors.verticalCenter: parent.verticalCenter
                        width: 3; radius: 1.5
                        height: nowPlaying.playing ? 4 + lv * 14 : 4
                        color: Appearance.colors.colPrimary
                        Behavior on height { NumberAnimation { duration: 80 } }
                    }
                }
            }
        }

        // ------------------------------------------ 알림
        Item {
            anchors.fill: parent
            opacity: root.mode === "notification" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 180 } }
            Rectangle {
                id: nIcon
                x: 4; anchors.verticalCenter: parent.verticalCenter
                width: root.pillH - 8; height: width; radius: width / 2
                color: Appearance.colors.colSecondaryContainer
                Image { id: nImg; anchors.centerIn: parent; width: 16; height: 16; sourceSize: Qt.size(32, 32); source: String(root.notif.logo || root.notif.icon || ""); fillMode: Image.PreserveAspectFit }
                MaterialSymbol { anchors.centerIn: parent; visible: nImg.status !== Image.Ready; text: "notifications"; fill: 1; iconSize: 14; color: Appearance.colors.colOnSecondaryContainer }
            }
            Column {
                x: nIcon.x + nIcon.width + 8
                width: parent.width - x - 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: -3
                StyledText { width: parent.width; elide: Text.ElideRight; text: root.notif.title || root.notif.appName || ""; font.pixelSize: Appearance.font.pixelSize.smaller; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer1 }
                StyledText { width: parent.width; elide: Text.ElideRight; text: root.notif.body || root.notif.appName || ""; font.pixelSize: Appearance.font.pixelSize.smallest + 1; color: Appearance.colors.colSubtext }
            }
        }

        // ------------------------------------------ 볼륨
        Item {
            anchors.fill: parent
            opacity: root.mode === "osd" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
            MaterialSymbol {
                id: vIcon
                x: 10; anchors.verticalCenter: parent.verticalCenter
                text: speaker.muted || speaker.volume === 0 ? "volume_off" : speaker.volume < 50 ? "volume_down" : "volume_up"
                fill: 1; iconSize: 18; color: Appearance.colors.colOnLayer1
            }
            Rectangle {
                x: vIcon.x + vIcon.width + 8
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - x - 40; height: 6; radius: 3
                color: Appearance.colors.colSecondaryContainer
                Rectangle { width: parent.width * (speaker.muted ? 0 : speaker.volume / 100); height: parent.height; radius: 3; color: Appearance.colors.colPrimary
                    Behavior on width { NumberAnimation { duration: 120 } } }
            }
            StyledText {
                anchors.right: parent.right; anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: speaker.muted ? "-" : speaker.volume
                font.pixelSize: Appearance.font.pixelSize.smaller
                font.features: { "tnum": 1 }
                color: Appearance.colors.colOnLayer1
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onClicked: (e) => {
                if (root.mode === "media") {
                    if (e.button === Qt.MiddleButton) nowPlaying.playPause()
                    else if (e.button === Qt.RightButton) nowPlaying.next()
                    else GlobalStates.toggleMediaPanel(root.bar.screenName, root.mapToGlobal(root.width / 2, 0).x)
                } else if (root.mode === "notification") {
                    if (root.notif.id !== undefined) center.activate(root.notif.id)
                    root.notifOn = false
                } else GlobalStates.toggleSidebarRight(root.bar.screenName)
            }
        }
    }

    // 배지: 지금 안 보이는 다른 상태
    Row {
        x: pill.x + pill.width + 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        Repeater {
            model: root.badges
            delegate: RippleButton {
                id: badge
                required property string modelData
                implicitWidth: root.pillH; implicitHeight: root.pillH
                buttonRadius: root.pillH / 2
                colBackground: Appearance.colors.colLayer1
                colBackgroundHover: Appearance.colors.colLayer1Hover
                onClicked: root.manual = modelData
                MaterialSymbol { anchors.centerIn: parent; text: badge.modelData === "media" ? "music_note" : "notifications"; fill: 1; iconSize: 16; color: Appearance.colors.colOnLayer1 }
            }
        }
    }
}

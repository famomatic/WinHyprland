// end4 SystemIcons: 알림 팝업 꺼짐 / 마이크 꺼짐 / 블루투스 / 네트워크 / 소리 상태 아이콘. GPL-3.0
// 누르면 end4 오른쪽 사이드바. 휠로 볼륨 조절.
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        // true 면 end4 오른쪽 사이드바를 연다 (E4SidebarRight 가 config.yaml hidden 에 있어야 함). false 면 clickCommand 실행
        property bool opensSidebar: true
        property string clickCommand: 'start "" "ms-actioncenter:controlcenter/&showFooter=true"'
        property int volumeStep: 2
        // Windows 배너를 끄려고 방해 금지를 늘 켜 두는 경우 false 로 두면 그 아이콘을 숨긴다
        property bool showWindowsDnd: false
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    AudioOutput { id: speaker }
    AudioInput { id: mic }
    DoNotDisturb { id: dnd }
    NetworkConnections { id: net }
    BluetoothMonitor { id: bt }
    Process { id: runner; shell: true; command: root.settings.clickCommand }

    readonly property string volumeIcon: {
        if (!speaker.available || speaker.muted || speaker.volume === 0) return "volume_off"
        if (speaker.volume < 34) return "volume_mute"
        if (speaker.volume < 67) return "volume_down"
        return "volume_up"
    }
    readonly property string networkIcon: {
        const p = net.primary || {}
        if (p.kind === "ethernet") return p.connectivity === "internet" ? "lan" : "settings_ethernet"
        if (p.kind === "wifi") {
            if (p.connectivity !== "internet") return "signal_wifi_statusbar_not_connected"
            const s = p.signal
            if (s >= 80) return "signal_wifi_4_bar"
            if (s >= 60) return "network_wifi_3_bar"
            if (s >= 40) return "network_wifi_2_bar"
            if (s >= 20) return "network_wifi_1_bar"
            return "signal_wifi_0_bar"
        }
        if (p.kind === "mobile") return "signal_cellular_alt"
        if (p.kind === "other") return "vpn_lock"
        return "signal_wifi_off"
    }

    implicitWidth: group.implicitWidth
    implicitHeight: group.implicitHeight

    component Ico: MaterialSymbol {
        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
        iconSize: Appearance.font.pixelSize.larger
        color: Appearance.colors.colOnLayer1
    }

    BarGroup {
        id: group
        padding: 10
        spacing: 6
        Ico { visible: Config.store.notificationsSilent; text: "notifications_paused" }
        Ico { visible: root.settings.showWindowsDnd && dnd.active; text: "do_not_disturb_on" }
        Ico { visible: mic.available && mic.muted; text: "mic_off" }
        Ico { visible: bt.radioOn; text: bt.connected.length > 0 ? "bluetooth_connected" : "bluetooth" }
        Ico { text: root.networkIcon }
        Ico { text: root.volumeIcon }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: (e) => {
            if (e.button === Qt.MiddleButton) speaker.toggleMute()
            else { if (root.settings.opensSidebar) GlobalStates.toggleSidebarRight(root.bar.screenName); else runner.run() }
        }
        onWheel: (w) => {
            const step = root.settings.volumeStep * (w.angleDelta.y > 0 ? 1 : -1)
            speaker.setVolume(Math.max(0, Math.min(100, speaker.volume + step)))
        }
    }
    StyledToolTip {
        shown: hoverArea.hovered
        text: "소리 " + speaker.volume + "%" + (net.primary && net.primary.name ? "  ·  " + net.primary.name : "")
    }
    HoverHandler { id: hoverArea }
}

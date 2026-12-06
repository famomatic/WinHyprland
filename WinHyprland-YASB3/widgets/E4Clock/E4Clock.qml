// end4 ClockWidget (가로형): "14:32 • 12월 5일 (토)". 누르면 end4 오른쪽 사이드바. GPL-3.0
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
        property string dateFormat: "M월 d일 (ddd)"
        property string clickCommand: 'start "" ms-actioncenter:'
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }
    Process { id: runner; shell: true; command: root.settings.clickCommand }
    readonly property var ko: Qt.locale("ko_KR")
    readonly property string timeText: Qt.formatTime(now, Config.store.clock24h
        ? (Config.store.showSeconds ? "HH:mm:ss" : "HH:mm")
        : (Config.store.showSeconds ? "h:mm:ss AP" : "h:mm AP"))

    implicitWidth: group.implicitWidth
    implicitHeight: group.implicitHeight

    BarGroup {
        id: group
        padding: 12
        spacing: 6
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.timeText
            font.pixelSize: Appearance.font.pixelSize.large
            font.features: { "tnum": 1 }
            color: Appearance.colors.colOnLayer1
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: "•"
            color: Appearance.colors.colSubtext
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.now.toLocaleDateString(root.ko, root.settings.dateFormat)
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colOnLayer1
        }
    }
    // end4 ClockWidgetPopup: 마우스를 올리면 날짜, 달력, 켜진 시간, 남은 할 일
    PowerSession { id: session }
    HoverHandler { id: hover }
    HoverPopup {
        bar: root.bar
        anchorItem: root
        hovered: hover.hovered
        Column {
            spacing: 8
            width: 300
            Row {
                spacing: 8
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "calendar_month"; iconSize: 22; fill: 1; color: Appearance.colors.colPrimary }
                StyledText { anchors.verticalCenter: parent.verticalCenter; text: root.now.toLocaleDateString(root.ko, "yyyy년 M월 d일 dddd"); font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
            }
            CalendarWidget { width: 300; height: implicitHeight }
            Rectangle { width: 300; height: 1; color: Appearance.colors.colOutlineVariant }
            Row {
                spacing: 6
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "schedule"; iconSize: 18; color: Appearance.colors.colSubtext }
                StyledText { anchors.verticalCenter: parent.verticalCenter; color: Appearance.colors.colSubtext; font.pixelSize: Appearance.font.pixelSize.smaller
                    text: { session.uptime; const sec = Math.floor(session.uptime || 0); return "켜진 지 " + Math.floor(sec / 3600) + "시간 " + Math.floor(sec % 3600 / 60) + "분" } }
            }
            Row {
                spacing: 6
                readonly property int todo: { try { return JSON.parse(Config.store.todoJson).filter(x => !x.done).length } catch (e) { return 0 } }
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "checklist"; iconSize: 18; color: Appearance.colors.colSubtext }
                StyledText { anchors.verticalCenter: parent.verticalCenter; color: Appearance.colors.colSubtext; font.pixelSize: Appearance.font.pixelSize.smaller
                    text: parent.todo > 0 ? "남은 할 일 " + parent.todo + "개" : "남은 할 일 없음" }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: { if (root.settings.opensSidebar) GlobalStates.toggleSidebarRight(root.bar.screenName); else runner.run() }
    }
}

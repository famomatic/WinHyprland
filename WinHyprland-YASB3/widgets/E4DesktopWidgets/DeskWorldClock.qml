// end4-pC 배경 세계 시계: 2x2 (큰 시간 + 도시 카드 넷) / 4x1 (아날로그 시계 1~4개, 가로 또는 세로). GPL-3.0
import QtQuick
import Yasb
import "../../end4"

Card {
    id: root
    readonly property string mode: Config.store.desktopWorldClockSize === "4x1" ? "4x1" : "2x2"
    readonly property int count: Math.max(1, Math.min(4, Config.store.desktopWorldClockCount))
    readonly property bool vertical: Config.store.desktopWorldClockVertical
    plain: mode === "4x1"
    implicitWidth: mode === "2x2" ? 276 : vertical ? 132 : count * 132 + (count - 1) * 12
    implicitHeight: mode === "2x2" ? 252 : vertical ? count * 120 + (count - 1) * 12 : 120

    TimeZones { id: tz }
    WeatherForecast { id: weather }
    property int tick: 0
    Timer { interval: 1000; running: root.visible; repeat: true; onTriggered: root.tick++ }
    readonly property var zones: Config.store.desktopWorldZones.split(",").map(z => z.trim()).filter(z => z !== "")
    function cityOf(z) { return String(z).split("/").pop().replace(/_/g, " ") }
    function fmt(z, p) { root.tick; return tz.format(z, p, "ko_KR") }
    function hourOf(z) { return parseInt(fmt(z, "H")) || 0 }
    function isDay(z) { const h = hourOf(z); return h >= 6 && h < 18 }
    readonly property color onC: Appearance.colors.colOnPrimaryContainer

    // ---- 2x2
    Item {
        visible: root.mode === "2x2"
        anchors.fill: parent
        anchors.margins: 14
        Row {
            id: hdr
            spacing: 4
            MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "location_on"; fill: 1; iconSize: 16; color: root.onC }
            StyledText { anchors.verticalCenter: parent.verticalCenter; text: weather.location && weather.location.name ? weather.location.name : "..."
                font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
        }
        StyledText { id: bigTime; y: hdr.height + 2; text: { root.tick; return Qt.formatTime(new Date(), Config.store.clock24h ? "HH:mm" : "h:mm") }
            font.pixelSize: 42; font.weight: Font.Bold; font.features: { "tnum": 1 }; color: root.onC }
        StyledText { anchors.right: parent.right; anchors.baseline: bigTime.baseline; text: { root.tick; return new Date().toLocaleDateString(Qt.locale("ko_KR"), "M월 d일 ddd") }
            opacity: 0.7; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
        Grid {
            anchors.bottom: parent.bottom
            columns: 2
            spacing: 8
            Repeater {
                model: root.zones.slice(0, 4)
                delegate: Rectangle {
                    id: cc
                    required property string modelData
                    readonly property bool day: root.isDay(modelData)
                    width: 120; height: 54
                    radius: Appearance.rounding.large
                    color: day ? Appearance.colors.colPrimary : ColorUtils.transparentize(Appearance.colors.colLayer0, 0.8)
                    readonly property color fg: day ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer0
                    Column {
                        x: 10; anchors.verticalCenter: parent.verticalCenter
                        StyledText { width: 76; elide: Text.ElideRight; text: root.cityOf(cc.modelData); font.pixelSize: Appearance.font.pixelSize.smallest + 1; color: cc.fg; opacity: 0.85 }
                        StyledText { text: root.fmt(cc.modelData, Config.store.clock24h ? "HH:mm" : "h:mm"); font.weight: Font.Bold; font.features: { "tnum": 1 }; color: cc.fg }
                    }
                    MaterialSymbol { anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                        text: cc.day ? "sunny" : "bedtime"; fill: 1; iconSize: 18; color: cc.fg }
                }
            }
        }
    }

    // ---- 4x1: 아날로그 시계들
    Grid {
        visible: root.mode === "4x1"
        columns: root.vertical ? 1 : root.count
        spacing: 12
        Repeater {
            model: root.mode === "4x1" ? root.zones.slice(0, root.count) : []
            delegate: Item {
                id: face
                required property string modelData
                readonly property bool day: root.isDay(modelData)
                readonly property int hh: root.hourOf(modelData)
                readonly property int mm: parseInt(root.fmt(modelData, "m")) || 0
                width: 132; height: 120
                readonly property color fg: day ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer0
                Rectangle {
                    id: dial
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 96; height: 96; radius: 48
                    color: face.day ? Appearance.colors.colPrimary : (Config.store.desktopBlurWidgets ? "transparent" : Appearance.colors.colPrimaryContainer)
                    border.width: !face.day && Config.store.desktopBlurWidgets ? 2 : 0
                    border.color: Appearance.colors.colOnLayer0
                    Item { anchors.fill: parent; rotation: (face.hh % 12 + face.mm / 60) * 30
                        Rectangle { x: parent.width / 2 - 3; y: parent.height / 2 - 26; width: 6; height: 29; radius: 3; color: face.fg } }
                    Item { anchors.fill: parent; rotation: face.mm * 6
                        Rectangle { x: parent.width / 2 - 2; y: parent.height / 2 - 36; width: 4; height: 39; radius: 2; color: face.fg } }
                    Rectangle { anchors.centerIn: parent; width: 8; height: 8; radius: 4; color: face.fg }
                }
                StyledText { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom
                    text: root.cityOf(face.modelData); font.pixelSize: Appearance.font.pixelSize.smallest + 1
                    color: Qt.alpha(Appearance.colors.colOnLayer0, 0.75); style: Text.Raised; styleColor: Qt.rgba(0, 0, 0, 0.4) }
            }
        }
    }
}

// end4-pC 배경 시계 "daily": badge(기본) / morning / script / bold 네 가지 꾸밈. GPL-3.0
import QtQuick
import Yasb
import "../../end4"

Item {
    id: root
    property string variant: Config.store.desktopClockDailyVariant
    property color colText: Appearance.colors.colOnSurface
    property date now: new Date()
    Timer { interval: 1000; running: root.visible; repeat: true; onTriggered: root.now = new Date() }
    readonly property var loc: Qt.locale("ko_KR")
    readonly property string time: Qt.formatTime(now, Config.store.clock24h ? "HH:mm" : "h:mm AP")
    readonly property string greet: { const h = now.getHours(); return h < 5 ? "늦은 밤이에요" : h < 12 ? "좋은 아침이에요" : h < 18 ? "좋은 오후예요" : "좋은 저녁이에요" }
    WeatherForecast { id: weather }
    BatteryMonitor { id: bat; updateInterval: 60000 }
    readonly property var wv: weather.values || ({})
    readonly property bool hasWeather: weather.hasLocation && wv.temp !== undefined
    readonly property string weatherLine: hasWeather ? wv.temp + " · " + GlobalStates.weatherKo(wv.condition_text) + " · 최저 " + wv.min_temp + " / 최고 " + wv.max_temp : ""
    function iconOf(cond) {
        const k = String(cond || "default").replace(/(Day|Night)$/, "")
        const n = String(cond || "").endsWith("Night")
        return k === "sunny" ? "sunny" : k === "clear" ? "clear_night" : k === "cloudy" ? (n ? "partly_cloudy_night" : "partly_cloudy_day")
            : k === "foggy" ? "foggy" : k === "drizzle" ? "grain" : k === "rainy" ? "rainy" : k === "snowy" ? "weather_snowy" : k === "thunderstorm" ? "thunderstorm" : "cloud"
    }
    readonly property string family: Appearance.hasFont("Google Sans Flex") ? "Google Sans Flex" : Appearance.font.family.main
    readonly property string cursive: Appearance.hasFont("Caveat") ? "Caveat" : Appearance.hasFont("Segoe Script") ? "Segoe Script" : family

    readonly property Item cur: variant === "morning" ? morning : variant === "script" ? script : variant === "bold" ? bold : badge
    implicitWidth: cur.implicitWidth
    implicitHeight: cur.implicitHeight

    // ---- badge (기본)
    Column {
        id: badge
        visible: root.cur === badge
        spacing: 14
        ShapeIcon { size: 130; shape: "Cookie12Sided"; color: Appearance.colors.colSecondaryContainer
            icon: root.iconOf(weather.condition); iconColor: Appearance.colors.colOnSecondaryContainer }
        Row {
            spacing: 10
            Text { text: Qt.formatDate(root.now, "dd"); font.family: root.family; font.pixelSize: 64; font.weight: Font.Medium; color: root.colText }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: -4
                Text { text: root.loc.dayName(root.now.getDay(), Locale.ShortFormat); font.family: root.family; font.pixelSize: 20; color: root.colText }
                Text { text: root.loc.monthName(root.now.getMonth(), Locale.LongFormat); font.family: root.family; font.pixelSize: 20; color: root.colText }
            }
        }
        Text { text: root.greet; font.family: root.family; font.pixelSize: 38; font.weight: Font.Light; color: root.colText }
        Column {
            visible: root.hasWeather
            Text { text: GlobalStates.weatherKo(root.wv.condition_text); font.family: root.family; font.pixelSize: Appearance.font.pixelSize.larger; font.weight: Font.Medium; color: root.colText }
            Text { width: 320; wrapMode: Text.Wrap; text: root.weatherLine; font.family: root.family; font.pixelSize: Appearance.font.pixelSize.normal; color: root.colText }
        }
        Row {
            spacing: 8
            ShapeIcon { size: 52; shape: "Cookie9Sided"; color: Appearance.colors.colPrimaryContainer; icon: "schedule"; iconColor: Appearance.colors.colOnPrimaryContainer }
            Rectangle {
                height: 52; width: tp.implicitWidth + 40; radius: 26
                color: Appearance.colors.colPrimaryContainer
                Text { id: tp; anchors.centerIn: parent; text: root.time; font.family: root.family; font.pixelSize: Appearance.font.pixelSize.larger; font.weight: Font.DemiBold
                    color: Appearance.colors.colOnPrimaryContainer }
            }
        }
    }

    // ---- morning
    Column {
        id: morning
        visible: root.cur === morning
        spacing: 10
        Text { text: root.greet; font.family: root.cursive; font.pixelSize: 56; font.weight: Font.Light; font.italic: true; color: root.colText }
        Text {
            width: 300; wrapMode: Text.Wrap
            text: "오늘은 " + root.loc.dayName(root.now.getDay(), Locale.LongFormat) + ", " + (root.now.getMonth() + 1) + "월 " + root.now.getDate() + "일"
                + (root.hasWeather ? ", " + GlobalStates.weatherKo(root.wv.condition_text) + " " + root.wv.temp : "")
            font.family: root.family; font.pixelSize: 26; font.weight: Font.Bold; color: root.colText
        }
        Rectangle { width: 90; height: 2; color: root.colText; opacity: 0.6 }
        Text { visible: bat.available; text: "배터리 " + (bat.data ? Math.round(bat.data.percent || 0) : 0) + "%"; font.family: root.family; font.pixelSize: Appearance.font.pixelSize.small; color: root.colText }
        Row {
            spacing: 10
            ShapeIcon { anchors.verticalCenter: parent.verticalCenter; size: 28; shape: "Cookie9Sided"; color: Appearance.colors.colPrimary; icon: "schedule"; iconColor: Appearance.colors.colOnPrimary }
            Text { anchors.verticalCenter: parent.verticalCenter; text: root.time.toUpperCase(); font.family: root.family; font.pixelSize: Appearance.font.pixelSize.larger
                font.weight: Font.DemiBold; font.letterSpacing: 3; color: root.colText }
        }
    }

    // ---- script
    Column {
        id: script
        visible: root.cur === script
        spacing: 8
        Row {
            spacing: 10
            ShapeIcon { anchors.verticalCenter: parent.verticalCenter; size: 40; shape: "Cookie9Sided"; color: Appearance.colors.colSecondaryContainer; icon: "schedule"; iconColor: Appearance.colors.colOnSecondaryContainer }
            Text { anchors.verticalCenter: parent.verticalCenter; text: root.time; font.family: root.family; font.pixelSize: 28; font.weight: Font.DemiBold; color: root.colText }
        }
        Text { text: root.loc.dayName(root.now.getDay(), Locale.LongFormat) + "."; font.family: root.cursive; font.pixelSize: 84; font.italic: true; color: Appearance.colors.colPrimary }
        Rectangle {
            height: 32; width: dp.implicitWidth + 24; radius: Appearance.rounding.small
            color: Appearance.colors.colSecondaryContainer
            Text { id: dp; anchors.centerIn: parent; text: Qt.formatDate(root.now, "yyyy. M. d."); font.family: root.family; font.pixelSize: Appearance.font.pixelSize.normal
                color: Appearance.colors.colOnSecondaryContainer }
        }
        Text { visible: root.hasWeather; width: 300; wrapMode: Text.Wrap; text: root.weatherLine; font.family: root.family; font.pixelSize: Appearance.font.pixelSize.normal; color: root.colText }
    }

    // ---- bold: 주색 카드
    Rectangle {
        id: bold
        visible: root.cur === bold
        implicitWidth: 300
        implicitHeight: boldCol.implicitHeight + 48
        radius: Appearance.rounding.verylarge
        color: Appearance.colors.colPrimary
        Column {
            id: boldCol
            x: 24; y: 24
            width: parent.width - 48
            spacing: 2
            Text { text: root.now.getDate(); font.family: root.family; font.pixelSize: Appearance.font.pixelSize.normal; font.weight: Font.Bold; color: Appearance.colors.colOnPrimary }
            Text { text: (root.now.getMonth() + 1) + "월."; font.family: root.family; font.pixelSize: 96; font.weight: Font.Black; color: Appearance.colors.colOnPrimary }
            Text { text: "오늘은 " + root.loc.dayName(root.now.getDay(), Locale.LongFormat); font.family: root.family; font.pixelSize: Appearance.font.pixelSize.larger
                font.weight: Font.Bold; color: Appearance.colors.colOnPrimary }
            Text { visible: root.hasWeather; width: parent.width; elide: Text.ElideRight; text: root.wv.temp + " · " + GlobalStates.weatherKo(root.wv.condition_text)
                opacity: 0.8; font.family: root.family; font.pixelSize: Appearance.font.pixelSize.normal; color: Appearance.colors.colOnPrimary }
            Item { width: 1; height: 8 }
            Text { text: root.time; opacity: 0.8; font.family: root.family; font.pixelSize: Appearance.font.pixelSize.normal; color: Appearance.colors.colOnPrimary }
            Rectangle { width: 40; height: 2; color: Appearance.colors.colOnPrimary; opacity: 0.8 }
        }
    }
}

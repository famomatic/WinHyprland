// end4-pC 배경 날씨: 크기 칸 1x1 / 1x2 / 1x3 / 2x2 / 2x3. 위치는 YASB 날씨 위젯과 같은 곳을 쓴다. GPL-3.0
// (원본의 "가시거리" 는 Open-Meteo 현재 값에 없어 자외선 지수로 대신한다)
import QtQuick
import Yasb
import "../../end4"

Card {
    id: root
    property string sizeMode: Config.store.desktopWeatherSize
    readonly property string mode: ["1x1", "1x2", "1x3", "2x2", "2x3"].indexOf(sizeMode) >= 0 ? sizeMode : "1x3"
    implicitWidth: mode === "1x1" ? 132 : (mode === "1x2" || mode === "2x2") ? 276 : 420
    implicitHeight: (mode === "2x2" || mode === "2x3") ? 252 : 120

    WeatherForecast { id: weather }
    readonly property var v: weather.values || ({})
    readonly property color onC: Appearance.colors.colOnPrimaryContainer
    readonly property color tileC: ColorUtils.transparentize(Appearance.colors.colLayer0, 0.8)
    function iconOf(cond) {
        const k = String(cond || "default").replace(/(Day|Night)$/, "")
        const n = String(cond || "").endsWith("Night")
        switch (k) {
        case "sunny": return "sunny"
        case "clear": return "clear_night"
        case "cloudy": return n ? "partly_cloudy_night" : "partly_cloudy_day"
        case "foggy": return "foggy"
        case "drizzle": return "grain"
        case "rainy": return "rainy"
        case "snowy": return "weather_snowy"
        case "thunderstorm": return "thunderstorm"
        default: return "cloud"
        }
    }
    readonly property string icon: iconOf(weather.condition)
    readonly property string desc: GlobalStates.weatherKo(v.condition_text)
    readonly property string city: weather.location && weather.location.name ? weather.location.name : (v.location || "")

    component Pill: Rectangle {
        id: pill
        property string icon
        property string label
        property string value
        property bool big: false
        radius: Appearance.rounding.large
        color: ColorUtils.transparentize(Appearance.colors.colLayer0, 0.8)
        Row {
            visible: !pill.big
            anchors.centerIn: parent
            spacing: 4
            MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: pill.icon; iconSize: 16; color: Appearance.colors.colOnPrimaryContainer }
            StyledText { anchors.verticalCenter: parent.verticalCenter; text: pill.value; font.pixelSize: Appearance.font.pixelSize.smaller; font.weight: Font.DemiBold; color: Appearance.colors.colOnPrimaryContainer }
        }
        Column {
            visible: pill.big
            anchors.left: parent.left; anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            Row {
                spacing: 4
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: pill.icon; iconSize: 14; color: Appearance.colors.colOnPrimaryContainer; opacity: 0.7 }
                StyledText { anchors.verticalCenter: parent.verticalCenter; text: pill.label; font.pixelSize: Appearance.font.pixelSize.smallest + 1; color: Appearance.colors.colOnPrimaryContainer; opacity: 0.7 }
            }
            StyledText { text: pill.value; font.weight: Font.DemiBold; color: Appearance.colors.colOnPrimaryContainer }
        }
    }

    // 위치가 없을 때
    StyledText {
        anchors.centerIn: parent
        width: parent.width - 24
        visible: !weather.hasLocation
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: root.mode === "1x1" ? "날씨 위치 없음" : "날씨 위치가 없어요. YASB 날씨 위젯에서 도시를 정해 주세요"
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: root.onC
    }

    Item {
        anchors.fill: parent
        visible: weather.hasLocation

        // ---- 1x1
        Item {
            visible: root.mode === "1x1"
            anchors.fill: parent
            anchors.margins: 14
            ShapeIcon { anchors.right: parent.right; anchors.top: parent.top; size: 34; shape: "Cookie9Sided"; icon: root.icon }
            Column {
                anchors.left: parent.left; anchors.bottom: parent.bottom
                StyledText { text: root.v.temp || "--"; font.pixelSize: 30; font.weight: Font.Bold; color: root.onC }
                StyledText { width: 104; elide: Text.ElideRight; text: root.city; opacity: 0.6; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
            }
        }

        // ---- 1x2
        Row {
            visible: root.mode === "1x2"
            anchors.fill: parent
            anchors.margins: 10
            spacing: 12
            Rectangle {
                width: 100; height: parent.height
                radius: Appearance.rounding.verylarge - 6
                color: ColorUtils.transparentize(Appearance.colors.colLayer0, 0.75)
                Column {
                    anchors.centerIn: parent
                    MaterialSymbol { anchors.horizontalCenter: parent.horizontalCenter; text: root.icon; fill: 1; iconSize: 50; color: Appearance.colors.colPrimary }
                    StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: root.v.temp || "--"; font.pixelSize: 24; font.weight: Font.Bold; color: root.onC }
                }
            }
            Column {
                width: parent.width - 112
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                StyledText { width: parent.width; elide: Text.ElideRight; text: root.city; font.weight: Font.DemiBold; color: root.onC }
                StyledText { width: parent.width; elide: Text.ElideRight; text: root.desc; opacity: 0.7; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
                Item { width: 1; height: 4 }
                Row {
                    spacing: 6
                    Pill { width: (parent.parent.width - 6) / 2; height: 34; icon: "humidity_percentage"; value: root.v.humidity || "-" }
                    Pill { width: (parent.parent.width - 6) / 2; height: 34; icon: "rainy"; value: root.v.rain_chance || "-" }
                }
            }
        }

        // ---- 1x3
        Column {
            visible: root.mode === "1x3"
            anchors.fill: parent
            anchors.margins: 14
            spacing: 8
            Item {
                width: parent.width; height: 50
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10
                    StyledText { anchors.verticalCenter: parent.verticalCenter; text: root.v.temp || "--"; font.pixelSize: 40; font.weight: Font.Bold; color: root.onC }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        StyledText { text: root.desc; font.weight: Font.DemiBold; color: root.onC }
                        StyledText { text: root.city; opacity: 0.6; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
                    }
                }
                ShapeIcon { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; size: 50; shape: "Cookie9Sided"; icon: root.icon }
            }
            Row {
                spacing: 6
                Pill { width: (root.width - 28 - 18) / 4; height: 38; icon: "humidity_percentage"; value: root.v.humidity || "-" }
                Pill { width: (root.width - 28 - 18) / 4; height: 38; icon: "rainy"; value: root.v.rain_chance || "-" }
                Pill { width: (root.width - 28 - 18) / 4; height: 38; icon: "air"; value: String(root.v.wind || "-").replace(" km/h", "") }
                Pill { width: (root.width - 28 - 18) / 4; height: 38; icon: "light_mode"; value: "UV " + (root.v.uv || "-") }
            }
        }

        // ---- 2x2
        Column {
            visible: root.mode === "2x2"
            anchors.fill: parent
            anchors.margins: 14
            spacing: 8
            Row {
                spacing: 10
                ShapeIcon { size: 48; shape: "Cookie9Sided"; icon: root.icon }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    StyledText { text: root.v.temp || "--"; font.pixelSize: 30; font.weight: Font.Bold; color: root.onC }
                    StyledText { text: root.desc; opacity: 0.7; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
                }
            }
            Row {
                spacing: 4
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "location_on"; iconSize: 14; color: root.onC; opacity: 0.7 }
                StyledText { anchors.verticalCenter: parent.verticalCenter; text: root.city; opacity: 0.7; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
            }
            Grid {
                columns: 2
                spacing: 6
                readonly property real tw: (root.width - 28 - 6) / 2
                readonly property real th: (root.height - 28 - 48 - 20 - 16 - 6) / 2
                Pill { big: true; width: parent.tw; height: parent.th; icon: "humidity_percentage"; label: "습도"; value: root.v.humidity || "-" }
                Pill { big: true; width: parent.tw; height: parent.th; icon: "rainy"; label: "비"; value: root.v.rain_chance || "-" }
                Pill { big: true; width: parent.tw; height: parent.th; icon: "air"; label: "바람"; value: root.v.wind || "-" }
                Pill { big: true; width: parent.tw; height: parent.th; icon: "light_mode"; label: "자외선"; value: root.v.uv || "-" }
            }
        }

        // ---- 2x3
        Column {
            visible: root.mode === "2x3"
            anchors.fill: parent
            anchors.margins: 14
            spacing: 8
            Item {
                width: parent.width; height: 70
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    Row {
                        spacing: 8
                        StyledText { text: root.v.temp || "--"; font.pixelSize: 42; font.weight: Font.Bold; color: root.onC }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            StyledText { text: root.city; font.weight: Font.DemiBold; color: root.onC }
                            StyledText { text: root.desc; opacity: 0.7; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
                        }
                    }
                    StyledText { text: "체감 " + (root.v.feelslike || "-"); opacity: 0.6; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
                }
                ShapeIcon { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; size: 52; shape: "Cookie9Sided"; icon: root.icon }
            }
            Grid {
                columns: 3
                spacing: 6
                readonly property real tw: (root.width - 28 - 12) / 3
                readonly property real th: (root.height - 28 - 70 - 8 - 6) / 2
                Pill { big: true; width: parent.tw; height: parent.th; icon: "humidity_percentage"; label: "습도"; value: root.v.humidity || "-"; radius: 18 }
                Pill { big: true; width: parent.tw; height: parent.th; icon: "air"; label: "바람"; value: root.v.wind || "-"; radius: 18 }
                Pill { big: true; width: parent.tw; height: parent.th; icon: "rainy"; label: "비 올 확률"; value: root.v.rain_chance || "-"; radius: 18 }
                Pill { big: true; width: parent.tw; height: parent.th; icon: "light_mode"; label: "자외선"; value: root.v.uv || "-"; radius: 18 }
                Pill { big: true; width: parent.tw; height: parent.th; icon: "wb_twilight"; label: "해 뜸"; value: root.v.sunrise || "-"; radius: 18 }
                Pill { big: true; width: parent.tw; height: parent.th; icon: "bedtime"; label: "해 짐"; value: root.v.sunset || "-"; radius: 18 }
            }
        }
    }
}

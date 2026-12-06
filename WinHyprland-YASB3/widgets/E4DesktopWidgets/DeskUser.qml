// end4-pC 배경 사용자 카드: 1x1 사진 / 1x2 인사 / 2x2 흐린 배경 + 단추 상자 (기본) / 2x3 배너 + 켜진 시간. GPL-3.0
import QtQuick
import QtQuick.Effects
import QtCore
import Yasb
import "../../end4"

Card {
    id: root
    property string sizeMode: Config.store.desktopUserCardSize
    readonly property string mode: ["1x1", "1x2", "2x2", "2x3"].indexOf(sizeMode) >= 0 ? sizeMode : "2x2"
    implicitWidth: mode === "1x1" ? 132 : mode === "2x3" ? 420 : 276
    implicitHeight: mode === "2x2" || mode === "2x3" ? 252 : 120

    PowerSession { id: ses }
    // 켜진 시간은 refresh() 를 불러야 채워진다
    Timer { interval: 60000; running: true; repeat: true; triggeredOnStart: true; onTriggered: ses.refresh() }
    WeatherForecast { id: weather }
    property date now: new Date()
    Timer { interval: 60000; running: true; repeat: true; onTriggered: root.now = new Date() }
    readonly property string name: ses.userName || "사용자"
    readonly property string greet: { const h = now.getHours(); return h < 5 ? "늦은 밤이에요" : h < 12 ? "좋은 아침이에요" : h < 18 ? "좋은 오후예요" : "좋은 저녁이에요" }
    readonly property int up: Math.floor(ses.uptime || 0)
    readonly property string quip: weather.hasLocation && weather.values ? "바깥은 " + weather.values.temp + ", " + GlobalStates.weatherKo(weather.values.condition_text) : root.greet
    readonly property string wallPath: GlobalStates.wallUrl
    readonly property color onC: Appearance.colors.colOnPrimaryContainer
    function fileUrl(p) { return p === "" ? "" : /^[a-z]+:/i.test(p) && !/^[a-zA-Z]:[\\\/]/.test(p) ? p : "file:///" + String(p).replace(/\\/g, "/") }
    // 프리셋 사진이 있으면 그것, 없으면 Windows 계정 사진
    readonly property string avatar: Config.store.desktopUserAvatar !== "" ? fileUrl(Config.store.desktopUserAvatar) : String(ses.avatar || "")
    readonly property string bannerSrc: Config.store.desktopUserBanner !== "" ? fileUrl(Config.store.desktopUserBanner) : wallPath

    component Avatar: Item {
        id: av
        property real size: 64
        property color ring: "transparent"
        property real ringW: 0
        property string src: ""
        width: size; height: size
        Rectangle { anchors.fill: parent; radius: width / 2; color: av.ring; visible: av.ringW > 0 }
        ShapedImage {
            anchors.fill: parent; anchors.margins: av.ringW
            shape: "Circle"
            source: av.src
            decodeWidth: 256
            MaterialSymbol { anchors.centerIn: parent; visible: !parent.ready; text: "person"; fill: 1; iconSize: parent.width * 0.55; color: Appearance.colors.colOnPrimaryContainer }
        }
    }
    component SmallBtn: RippleButton {
        id: sb
        property string icon
        implicitWidth: 40; implicitHeight: 40; buttonRadius: 20
        colBackground: ColorUtils.transparentize(Appearance.colors.colPrimary, 0.8)
        colBackgroundHover: ColorUtils.transparentize(Appearance.colors.colPrimary, 0.65)
        MaterialSymbol { anchors.centerIn: parent; text: sb.icon; iconSize: 20; color: Appearance.colors.colOnPrimaryContainer }
    }

    // ---- 1x1: 사진만
    Item {
        visible: root.mode === "1x1"
        anchors.fill: parent
        Item { id: big; anchors.fill: parent; visible: false; layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
            Rectangle { anchors.fill: parent; color: Appearance.colors.colPrimaryContainer }
            Image { id: bigImg; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 256; source: root.mode === "1x1" ? root.avatar : "" } }
        Item { id: bigMask; anchors.fill: parent; visible: false; layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale)); Rectangle { anchors.fill: parent; radius: root.radius } }
        MultiEffect { anchors.fill: parent; source: big; maskEnabled: true; maskSource: bigMask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
        MaterialSymbol { anchors.centerIn: parent; visible: bigImg.status !== Image.Ready; text: "person"; fill: 1; iconSize: 60; color: root.onC }
    }

    // ---- 1x2: 사진 + 인사
    Row {
        visible: root.mode === "1x2"
        anchors.fill: parent; anchors.margins: 12
        spacing: 12
        Rectangle {
            width: 96; height: 96; radius: Appearance.rounding.large
            color: Appearance.colors.colLayer0
            Avatar { anchors.centerIn: parent; size: 80; src: root.mode === "1x2" ? root.avatar : "" }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 108
            StyledText { width: parent.width; elide: Text.ElideRight; text: "안녕하세요, " + root.name + "님"; font.weight: Font.Bold; color: root.onC }
            StyledText { width: parent.width; elide: Text.ElideRight; text: root.greet; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
            StyledText { text: root.now.toLocaleDateString(Qt.locale("ko_KR"), "M월 d일 dddd"); opacity: 0.6; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
        }
    }

    // ---- 2x2: 흐린 배경화면 + 아래 상자
    Item {
        visible: root.mode === "2x2"
        anchors.fill: parent
        Loader { anchors.fill: parent; active: root.mode === "2x2" && !root.glass; sourceComponent: Glass { radius: root.radius } }
        Rectangle { anchors.fill: parent; radius: root.radius; color: ColorUtils.transparentize(Appearance.colors.colLayer1, 0.45) }
        Rectangle { anchors.fill: parent; radius: root.radius; color: ColorUtils.transparentize(Appearance.colors.colScrim, 0.9) }
        Rectangle {
            id: box
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom; anchors.bottomMargin: 18
            width: 240; height: 118
            radius: Appearance.rounding.large
            color: Appearance.colors.colPrimaryContainer
            StyledText { x: 14; y: 44; width: parent.width - 28; elide: Text.ElideRight; text: root.quip; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
            Row {
                anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 10
                spacing: 6
                SmallBtn { icon: "lock"; onClicked: ses.run("lock") }
                SmallBtn { icon: "settings"; onClicked: GlobalStates.settingsRequested() }
                SmallBtn { icon: "power_settings_new"; onClicked: GlobalStates.sessionRequested("") }
            }
        }
        Avatar { x: box.x + 14; y: box.y - 37; size: 74; ring: Appearance.colors.colLayer1; ringW: 4; src: root.mode === "2x2" ? root.avatar : "" }
        Column {
            x: box.x + 14 + 74 + 8; y: box.y - 34
            StyledText { text: root.name; font.weight: Font.Bold; color: Appearance.colors.colOnLayer1 }
            StyledText { text: "켜진 지 · " + Math.floor(root.up / 3600) + "시간 " + Math.floor(root.up % 3600 / 60) + "분"
                font.pixelSize: Appearance.font.pixelSize.smallest + 1; color: Appearance.colors.colOnLayer1; opacity: 0.8 }
        }
    }

    // ---- 2x3: 배너 + 켜진 시간
    Item {
        visible: root.mode === "2x3"
        anchors.fill: parent
        Item { id: banner; width: parent.width; height: parent.height * 0.62; visible: false; layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
            Image {
                id: bannerImg
                anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false; sourceSize.width: 840
                source: root.mode === "2x3" ? root.bannerSrc : ""
            } }
        Item { id: bannerMask; width: banner.width; height: banner.height; visible: false; layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
            Rectangle { anchors.fill: parent; radius: root.radius }
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: root.radius } }
        MultiEffect { width: banner.width; height: banner.height; source: banner; maskEnabled: true; maskSource: bannerMask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
        RippleButton {
            anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 10
            implicitWidth: 36; implicitHeight: 36; buttonRadius: 18
            colBackground: ColorUtils.transparentize(Appearance.colors.colLayer0, 0.15)
            onClicked: GlobalStates.settingsRequested()
            MaterialSymbol { anchors.centerIn: parent; text: "settings"; iconSize: 20; color: Appearance.colors.colOnLayer0 }
        }
        Avatar { x: 16; y: banner.height - 40; size: 72; ring: Appearance.colors.colLayer1; ringW: 4; src: root.mode === "2x3" ? root.avatar : "" }
        StyledText { x: 98; y: banner.height + 6; text: root.name; font.weight: Font.Bold; font.pixelSize: Appearance.font.pixelSize.larger; color: root.onC }
        Row {
            x: 16; anchors.bottom: parent.bottom; anchors.bottomMargin: 14
            spacing: 12
            Repeater {
                model: [[Math.floor(root.up / 86400), "일"], [Math.floor(root.up % 86400 / 3600), "시간"], [Math.floor(root.up % 3600 / 60), "분"]]
                delegate: Row {
                    required property var modelData
                    required property int index
                    spacing: 12
                    Rectangle { visible: index > 0; width: 1; height: 26; anchors.verticalCenter: parent.verticalCenter; color: Qt.alpha(root.onC, 0.15) }
                    Column {
                        StyledText { text: modelData[0]; font.weight: Font.Bold; color: root.onC }
                        StyledText { text: modelData[1]; opacity: 0.6; font.pixelSize: Appearance.font.pixelSize.smallest + 1; color: root.onC }
                    }
                }
            }
        }
        Row {
            anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 12
            spacing: 6
            SmallBtn { icon: "lock"; onClicked: ses.run("lock") }
            SmallBtn { icon: "power_settings_new"; onClicked: GlobalStates.sessionRequested("") }
        }
    }
}

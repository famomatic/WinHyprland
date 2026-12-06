// end4 왼쪽 사이드바 (sidebarLeft)의 YASB 이식본. GPL-3.0
// 바 맨 왼쪽 버튼이나 단축키(기본 Ctrl+Alt+A)로 연다. 페이지: 홈 / AI / 번역 / 미디어 / 스포츠 / 애니(전체 연령만)
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property string hotkey: "ctrl+alt+a"
        property real gap: 6
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0

    readonly property var pages: [
        { key: "ai", icon: "neurology", name: "AI" },
        { key: "translator", icon: "translate", name: "번역" },
        { key: "media", icon: "music_note", name: "미디어" },
        { key: "sports", icon: "sports", name: "스포츠" },
        { key: "anime", icon: "bookmark_heart", name: "애니" }
    ]
    readonly property string page: ["home", "ai", "translator", "media", "sports", "anime"].indexOf(Config.store.sidebarLeftPage) >= 0 ? Config.store.sidebarLeftPage : "home"
    readonly property var current: pages.find(p => p.key === page) || { key: "home", icon: "home", name: "홈" }
    NowPlaying { id: nowPlaying; positionInterval: 10000 }

    function goTo(key) {
        Config.store.sidebarLeftPage = key
        Qt.callLater(focusPage)
    }
    function focusPage() {
        if (page === "ai") aiPage.focusInput()
        else if (page === "translator") trPage.focusInput()
        else if (page === "anime") animePage.focusInput()
    }

    Instantiator {
        model: root.primary && root.settings.hotkey !== "" ? 1 : 0
        delegate: Hotkey { keys: root.settings.hotkey; onActivated: root.toggle() }
    }
    Connections {
        target: GlobalStates
        function onSidebarLeftRequested(screenName, action) {
            if (screenName !== root.bar.screenName) { if (popup.visible) popup.close(); return }
            if (action === "close") { if (popup.visible) popup.close() }
            else root.toggle()
        }
    }
    function toggle() {
        if (popup.visible) { popup.close(); return }
        const s = root.Screen
        const g = settings.gap
        popup.width = Math.min(Appearance.sizes.sidebarWidth, s.width - g * 2)
        popup.x = Math.round(s.virtualX + g)
        popup.y = Math.round(root.bar.mapToGlobal(0, root.bar.height).y + g)
        popup.height = Math.round(s.virtualY + s.height - popup.y - g)
        popup.open()
        Qt.callLater(focusPage)
    }

    BackdropPopup {
        id: popup
        property real reveal: 0
        title: "end4 Left Sidebar"
        anchor: root
        theme: root.theme
        backdropItem: surface
        font.family: Appearance.font.family.main
        enter: NumberAnimation { target: popup; property: "reveal"; to: 1; duration: Appearance.animation.elementMoveEnter.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve }
        exit: NumberAnimation { target: popup; property: "reveal"; to: 0; duration: Appearance.animation.elementMoveExit.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveExit.bezierCurve }
        onVisibleChanged: if (!visible) reveal = 0

        Rectangle {
            id: surface
            width: parent.width
            height: parent.height
            x: (popup.reveal - 1) * 60
            opacity: popup.reveal
            radius: Appearance.rounding.screenRounding - root.settings.gap + 5
            color: Appearance.colors.colUiBackground
            border.width: 1
            border.color: ColorUtils.transparentize(Appearance.colors.colLayer0Border, 0.5)

            // ------------------------------------------------ 머리줄: 지금 페이지 / 다른 페이지 버튼
            Item {
                id: header
                x: 12; y: 10
                width: parent.width - 24
                height: 44
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    RippleButton {
                        visible: root.page !== "home"
                        anchors.verticalCenter: parent.verticalCenter
                        implicitWidth: 36; implicitHeight: 36; buttonRadius: 18
                        colBackgroundHover: Appearance.colors.colLayer1Hover
                        tooltip: "홈"
                        onClicked: root.goTo("home")
                        MaterialSymbol { anchors.centerIn: parent; text: "arrow_back"; iconSize: 22; color: Appearance.colors.colOnLayer0 }
                    }
                    MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: root.current.icon; iconSize: Appearance.font.pixelSize.huge; fill: 1; color: Appearance.colors.colPrimary }
                    StyledText { anchors.verticalCenter: parent.verticalCenter; text: root.current.name; font.pixelSize: Appearance.font.pixelSize.huge; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
                }
                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Repeater {
                        model: root.pages.filter(p => p.key !== root.page)
                        delegate: RippleButton {
                            id: pageBtn
                            required property var modelData
                            implicitWidth: 36; implicitHeight: 36; buttonRadius: 18
                            colBackgroundHover: Appearance.colors.colLayer1Hover
                            tooltip: modelData.name
                            onClicked: root.goTo(modelData.key)
                            MaterialSymbol { anchors.centerIn: parent; text: pageBtn.modelData.icon; iconSize: 20; color: Appearance.colors.colOnLayer0 }
                        }
                    }
                }
            }

            // ------------------------------------------------ 페이지 (모두 살아 있고 보이는 것만 바뀐다: 대화가 유지된다)
            Item {
                id: pagesArea
                x: 12
                y: header.y + header.height + 8
                width: parent.width - 24
                height: parent.height - y - 12

                HomePage {
                    anchors.fill: parent
                    visible: root.page === "home"
                    pages: root.pages
                    subtitles: ({
                        "ai": Config.store.aiApiKey === "" && Config.store.aiProvider !== "openai" ? "API 키를 넣어 주세요" : (Config.store.aiModel || "모델 자동"),
                        "translator": (Config.store.translatorSource === "auto" ? "자동" : Config.store.translatorSource) + " → " + Config.store.translatorTarget,
                        "media": nowPlaying.title !== "" ? nowPlaying.title : "재생 중인 곡 없음",
                        "sports": "축구 경기·순위",
                        "anime": "애니 그림 검색"
                    })
                    onPageRequested: (key) => root.goTo(key)
                }
                AiChatPage { id: aiPage; anchors.fill: parent; visible: root.page === "ai" }
                TranslatorPage { id: trPage; anchors.fill: parent; visible: root.page === "translator" }
                MediaPage { anchors.fill: parent; visible: root.page === "media"; active: popup.visible && root.page === "media" }
                SportsPage { anchors.fill: parent; visible: root.page === "sports"; active: popup.visible && root.page === "sports" }
                AnimePage { id: animePage; anchors.fill: parent; visible: root.page === "anime"; active: popup.visible && root.page === "anime" }
            }
        }
    }
}

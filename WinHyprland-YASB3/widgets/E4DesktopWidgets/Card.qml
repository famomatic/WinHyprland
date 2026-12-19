// end4-pC WidgetCard 흉내: colPrimaryContainer 바탕, 아주 둥근 모서리. 유리 바탕(흐린 배경화면)과 그림자 설정을 따른다. GPL-3.0
import QtQuick
import QtQuick.Effects
import "../../end4"

Item {
    id: card
    property color tone: Appearance.colors.colPrimaryContainer
    property real radius: Appearance.rounding.verylarge
    property bool plain: false
    // 유리 바탕일 때 색을 얼마나 비칠지 (0 = 그대로, 1 = 완전 투명)
    property real glassAlpha: 0.55
    // 원본 WidgetCard: blurWidgets 면 흐린 배경화면 + colLayer1 55% 덧칠, glass 면 흐린 배경 + 주색 빛 + 밝은 테두리
    readonly property bool frosted: Config.store.desktopGlass && !plain
    readonly property bool glass: (Config.store.desktopBlurWidgets || Config.store.desktopGlass) && !plain
    default property alias content: inner.data

    // 그림자 (유리 바탕이면 카드가 어두워지므로 뺀다)
    Item {
        visible: !card.plain && !card.glass && Config.store.desktopWidgetShadow
        x: 0; y: 5
        width: card.width; height: card.height
        Rectangle { id: shSrc; anchors.fill: parent; radius: card.radius; color: Appearance.colors.colShadow; visible: false; layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale)) }
        MultiEffect { anchors.fill: parent; source: shSrc; blurEnabled: true; blur: 1; blurMax: 28; opacity: 0.4 }
    }
    Loader {
        active: card.glass
        anchors.fill: parent
        sourceComponent: Glass { radius: card.radius }
    }
    Rectangle {
        anchors.fill: parent
        visible: !card.plain
        radius: card.radius
        color: card.frosted ? ColorUtils.transparentize(Appearance.colors.colPrimaryContainer, 0.7)
            : card.glass ? ColorUtils.transparentize(Appearance.colors.colLayer1, GlobalStates.liveOn ? 0.62 : 0.45) : card.tone
        border.width: card.frosted ? 1.5 : 0
        border.color: Qt.rgba(1, 1, 1, 0.28)
    }
    // 유리 카드 위쪽 광택
    Rectangle {
        anchors.fill: parent
        visible: card.frosted
        radius: card.radius
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.14) }
            GradientStop { position: 0.35; color: Qt.rgba(1, 1, 1, 0.0) }
        }
    }
    Item { id: inner; anchors.fill: parent }
}

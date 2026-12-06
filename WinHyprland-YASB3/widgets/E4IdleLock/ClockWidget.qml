// end4-pC 배경 시계 위젯: 모양(cookie / digital / pixel / daily) 하나 + 아래 한마디(quote). GPL-3.0
// 잠금(대기) 화면에서도 같은 부품을 쓴다 (style 로 모양을 정한다).
import QtQuick
import QtQuick.Effects
import "../../end4"

Item {
    id: root
    property string style: Config.store.desktopClockStyle
    NamedColors { id: pal }
    readonly property Item cur: style === "digital" ? digital : style === "pixel" ? pixel : style === "daily" ? daily : cookie
    readonly property bool quoteOn: Config.store.desktopClockQuote && Config.store.desktopClockQuoteText !== ""
    implicitWidth: Math.max(cur.implicitWidth, quoteOn ? quoteBox.width : 0)
    implicitHeight: cur.implicitHeight + (quoteOn ? quoteBox.height + 10 : 0)

    CookieClock { id: cookie; visible: root.cur === cookie; size: 230 }
    DigitalClock { id: digital; visible: root.cur === digital; tint: pal.get(Config.store.desktopClockColor, Appearance.colors.colOnSecondaryContainer) }
    DailyClock { id: daily; visible: root.cur === daily; colText: pal.get(Config.store.desktopClockColor, Appearance.colors.colOnSurface) }
    PixelClock { id: pixel; visible: root.cur === pixel; vertical: Config.store.desktopClockPixelVertical; scaleBy: Config.store.desktopClockFontSize / 110 }

    // 한마디: 따옴표 아이콘 + 글, 보조색 상자
    Rectangle {
        id: quoteBox
        visible: root.quoteOn
        y: root.cur.implicitHeight + 10
        width: quoteRow.implicitWidth + 16
        height: quoteRow.implicitHeight + 8
        radius: Appearance.rounding.small
        color: Appearance.colors.colSecondaryContainer
        layer.enabled: visible; layer.smooth: true
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: Appearance.colors.colShadow; shadowBlur: 0.4; shadowVerticalOffset: 2; shadowOpacity: 0.4 }
        Row {
            id: quoteRow
            anchors.centerIn: parent
            spacing: 4
            MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "format_quote"; fill: 1; iconSize: Appearance.font.pixelSize.huge; color: Appearance.colors.colOnSecondaryContainer }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Config.store.desktopClockQuoteText
                font.family: Config.store.desktopClockQuoteFollow && Config.store.desktopClockFont !== "" ? Config.store.desktopClockFont : Appearance.font.family.main
                font.pixelSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colOnSecondaryContainer
            }
        }
    }
}

// end4 SidebarHomePage: 인사, 큰 시계, 기능 카드. GPL-3.0
import QtQuick
import Yasb
import "../../end4"

Item {
    id: root
    signal pageRequested(string key)
    property var pages: []
    property var subtitles: ({})
    PowerSession { id: session }
    property date now: new Date()
    Timer { interval: 1000; running: root.visible; repeat: true; onTriggered: root.now = new Date() }
    readonly property string greeting: {
        const h = now.getHours()
        return h < 5 ? "늦은 밤이에요" : h < 12 ? "좋은 아침이에요" : h < 18 ? "좋은 오후예요" : "좋은 저녁이에요"
    }

    Column {
        id: head
        width: parent.width
        spacing: 2
        topPadding: 10
        Row {
            spacing: 8
            MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "waving_hand"; fill: 1; iconSize: 24; color: Appearance.colors.colPrimary }
            StyledText { anchors.verticalCenter: parent.verticalCenter; text: root.greeting + (session.userName ? ", " + session.userName : "")
                font.pixelSize: Appearance.font.pixelSize.larger; color: Appearance.colors.colOnLayer0 }
        }
        StyledText {
            text: Qt.formatTime(root.now, "HH:mm")
            font.pixelSize: 64
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
            color: Appearance.colors.colOnLayer0
        }
        StyledText {
            text: root.now.toLocaleDateString(Qt.locale("ko_KR"), "yyyy년 M월 d일 dddd")
            color: Appearance.colors.colSubtext
        }
    }

    Grid {
        y: head.height + 24
        width: parent.width
        columns: 2
        spacing: 10
        Repeater {
            model: root.pages
            delegate: RippleButton {
                id: card
                required property var modelData
                width: (root.width - 10) / 2
                implicitHeight: 110
                buttonRadius: Appearance.rounding.large
                colBackground: Appearance.colors.colLayer1
                colBackgroundHover: Appearance.colors.colLayer1Hover
                onClicked: root.pageRequested(modelData.key)
                Rectangle {
                    x: 14; y: 14
                    width: 40; height: 40; radius: 20
                    color: Appearance.colors.colSecondaryContainer
                    MaterialSymbol { anchors.centerIn: parent; text: card.modelData.icon; iconSize: 22; fill: 1; color: Appearance.colors.colOnSecondaryContainer }
                }
                Column {
                    x: 14
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 12
                    width: parent.width - 28
                    StyledText { text: card.modelData.name; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer1 }
                    StyledText { width: parent.width; elide: Text.ElideRight; text: root.subtitles[card.modelData.key] || ""
                        font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
                }
            }
        }
    }
}

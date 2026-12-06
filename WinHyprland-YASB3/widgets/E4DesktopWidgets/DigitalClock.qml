// end4-pC 배경 시계 "digital": 큰 시간 (세로면 시 위, 분 아래) 과 긴 날짜. 글꼴·크기·굵기·너비·둥글기·색은 설정. GPL-3.0
import QtQuick
import "../../end4"

Item {
    id: root
    property color tint: Appearance.colors.colOnSecondaryContainer
    property date now: new Date()
    Timer { interval: 1000; running: root.visible; repeat: true; onTriggered: root.now = new Date() }
    readonly property int size: Config.store.desktopClockFontSize
    readonly property bool vertical: Config.store.desktopClockVertical
    // 굵은 글자는 글자 상자 밖으로 조금 나가므로 여유를 둔다
    readonly property real pad: Math.round(size * 0.08)
    implicitWidth: col.implicitWidth + pad * 2
    implicitHeight: col.implicitHeight + pad
    readonly property string family: Config.store.desktopClockFont !== "" && Appearance.hasFont(Config.store.desktopClockFont) ? Config.store.desktopClockFont
        : Appearance.hasFont("Google Sans Flex") ? "Google Sans Flex" : Appearance.font.family.main

    component TimeText: Text {
        font.pixelSize: Config.store.desktopClockFontSize
        font.weight: Math.max(100, Math.min(900, Config.store.desktopClockFontWeight))
        font.features: { "tnum": 1 }
        font.variableAxes: { "wght": Math.max(100, Math.min(1000, Config.store.desktopClockFontWeight)), "wdth": Config.store.desktopClockFontWidth, "ROND": Config.store.desktopClockFontRound }
        horizontalAlignment: Text.AlignHCenter
    }
    Column {
        id: col
        x: root.pad
        spacing: 0
        TimeText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.vertical ? Qt.formatTime(root.now, Config.store.clock24h ? "HH" : "hh") : Qt.formatTime(root.now, Config.store.clock24h ? "HH:mm" : "h:mm")
            font.family: root.family
            color: root.tint
        }
        Item {
            visible: root.vertical
            anchors.horizontalCenter: parent.horizontalCenter
            width: minText.implicitWidth
            height: Math.max(0, minText.implicitHeight - root.size * 0.42)
            TimeText {
                id: minText
                y: -root.size * 0.42
                text: Qt.formatTime(root.now, "mm")
                font.family: root.family
                color: root.tint
            }
        }
        Item {
            visible: Config.store.desktopClockShowDate
            anchors.horizontalCenter: parent.horizontalCenter
            width: dateText.implicitWidth
            height: Math.max(0, dateText.implicitHeight - root.size * 0.12)
            StyledText {
                id: dateText
                y: -root.size * 0.12
                text: root.now.toLocaleDateString(Qt.locale("ko_KR"), "M월 d일 dddd")
                font.pixelSize: Math.max(14, Math.round(root.size * 0.22))
                color: root.tint
            }
        }
    }
}

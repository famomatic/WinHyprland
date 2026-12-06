// end4 왼쪽 사이드바 미디어 페이지: 플레이어 카드 + 큰 싱크 가사. GPL-3.0
import QtQuick
import Yasb
import "../../end4"

Item {
    id: root
    property bool active: false
    NowPlaying { id: nowPlaying; positionInterval: root.active ? 500 : 10000 }
    readonly property bool has: nowPlaying.available && nowPlaying.title !== ""
    Lyrics {
        id: lyrics
        active: root.active && Config.store.mediaLyrics
        visibleUse: root.active
        title: nowPlaying.title
        artist: nowPlaying.artist
        duration: nowPlaying.duration
        position: nowPlaying.position
        playing: nowPlaying.playing
    }

    MediaCard {
        id: card
        width: parent.width
        player: nowPlaying
    }
    Rectangle {
        y: card.height + 10
        width: parent.width
        height: parent.height - y
        radius: Appearance.rounding.normal
        color: Appearance.colors.colLayer1
        clip: true
        ListView {
            id: lyricList
            anchors.fill: parent
            anchors.margins: 10
            visible: lyrics.synced
            clip: true
            interactive: false
            model: lyrics.lines
            currentIndex: Math.max(0, lyrics.current)
            highlightRangeMode: ListView.StrictlyEnforceRange
            preferredHighlightBegin: height / 2 - 22
            preferredHighlightEnd: height / 2 + 22
            highlightMoveDuration: 450
            highlightMoveVelocity: -1
            delegate: Item {
                id: line
                required property var modelData
                required property int index
                readonly property bool cur: index === lyrics.current
                width: lyricList.width
                height: lt.implicitHeight + 12
                StyledText {
                    id: lt
                    anchors.centerIn: parent
                    width: parent.width - 16
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: line.modelData.text !== "" ? line.modelData.text : "♪"
                    font.pixelSize: line.cur ? Appearance.font.pixelSize.huge : Appearance.font.pixelSize.larger
                    font.weight: line.cur ? Font.Bold : Font.Normal
                    color: line.cur ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
                    opacity: line.cur ? 1 : Math.max(0.2, 0.65 - Math.abs(line.index - lyrics.current) * 0.1)
                    Behavior on opacity { NumberAnimation { duration: 250 } }
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (nowPlaying.canSeek) nowPlaying.seek(line.modelData.t) }
            }
        }
        Flickable {
            anchors.fill: parent
            anchors.margins: 14
            visible: lyrics.status === "plain"
            clip: true
            contentHeight: plain.implicitHeight
            StyledText { id: plain; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: lyrics.plain; color: Appearance.colors.colOnLayer1 }
        }
        Column {
            anchors.centerIn: parent
            visible: !lyrics.synced && lyrics.status !== "plain"
            spacing: 6
            MaterialSymbol { anchors.horizontalCenter: parent.horizontalCenter; text: "lyrics"; iconSize: 48; color: Appearance.colors.colOutlineVariant }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: !Config.store.mediaLyrics ? "가사 꺼짐 (미디어 패널에서 켜기)" : !root.has ? "재생 중인 곡이 없어요" : lyrics.status === "loading" ? "가사를 찾는 중..." : "가사를 찾지 못했어요"
                color: Appearance.colors.colSubtext
            }
        }
    }
}

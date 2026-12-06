// end4 Media: 재생 위치 원형 게이지 안에 재생/정지 아이콘, 옆에 "제목 • 아티스트". GPL-3.0
// end4 처럼: 왼쪽 클릭 미디어 패널(가사), 가운데 클릭 재생/정지, 오른쪽 클릭 다음 곡, 마우스 뒤로/앞으로 버튼 이전/다음 곡, 휠로 플레이어 전환
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property int maxTextWidth: 300
        property string noMediaText: "재생 중인 미디어 없음"
        property bool hideWhenIdle: false
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    NowPlaying { id: player; positionInterval: 1000 }
    readonly property bool hasMedia: player.available && player.title !== ""
    readonly property string label: hasMedia
        ? (player.artist ? player.title + " • " + player.artist : player.title)
        : settings.noMediaText

    visible: hasMedia || !settings.hideWhenIdle
    implicitWidth: visible ? group.implicitWidth : 0
    implicitHeight: group.implicitHeight

    BarGroup {
        id: group
        padding: 6
        spacing: 6
        CircularProgress {
            anchors.verticalCenter: parent.verticalCenter
            implicitSize: 22
            lineWidth: Appearance.rounding.unsharpen
            value: player.duration > 0 ? player.position / player.duration : 0
            colPrimary: Appearance.colors.colOnSecondaryContainer
            colSecondary: Appearance.colors.colSecondaryContainer
            MaterialSymbol {
                anchors.centerIn: parent
                fill: 1
                text: player.playing ? "pause" : "music_note"
                iconSize: Appearance.font.pixelSize.normal - 2
                color: Appearance.colors.colOnSecondaryContainer
            }
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, root.settings.maxTextWidth)
            elide: Text.ElideRight
            text: root.label
            animateChange: true
            color: root.hasMedia ? Appearance.colors.colOnLayer1 : Appearance.colors.colSubtext
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton | Qt.BackButton | Qt.ForwardButton
        onClicked: (e) => {
            if (e.button === Qt.RightButton || e.button === Qt.ForwardButton) player.next()
            else if (e.button === Qt.BackButton) player.previous()
            else if (e.button === Qt.MiddleButton) player.playPause()
            else GlobalStates.toggleMediaPanel(root.bar.screenName, root.mapToGlobal(root.width / 2, 0).x)
        }
        onWheel: (w) => player.switchSession(w.angleDelta.y > 0 ? 1 : -1)
    }
}

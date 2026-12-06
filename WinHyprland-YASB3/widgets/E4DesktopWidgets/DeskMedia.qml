// end4-pC 배경 미디어: 크기 칸 1x1 / 1x2 / 1x3 (+가사) / 2x2 / 2x3 (가사 패널). GPL-3.0
import QtQuick
import QtQuick.Effects
import Yasb
import "../../end4"

Card {
    id: root
    property var player: null
    property string sizeMode: Config.store.desktopMediaSize
    readonly property string mode: ["1x1", "1x2", "1x3", "2x2", "2x3"].indexOf(sizeMode) >= 0 ? sizeMode : "1x3"
    readonly property bool lyricsOn: (mode === "1x3" && Config.store.desktopMediaLyrics) || mode === "2x3"
    implicitWidth: mode === "1x1" ? 132 : (mode === "1x2" || mode === "2x2") ? 276 : 420
    implicitHeight: mode === "2x2" || mode === "2x3" ? 252 : (mode === "1x3" && Config.store.desktopMediaLyrics ? 384 : 120)

    readonly property bool has: player && player.available && player.title !== ""
    readonly property string art: has ? String(player.thumbnail || "") : ""
    // 같은 파일 주소를 곡마다 덮어쓰는 플레이어는 Qt 가 옛 그림을 쓰거나 못 읽은 채로 두므로, 파일 주소에는 곡 제목을 붙여 다시 읽게 한다 (인터넷 주소는 그대로)
    readonly property string artSrc: art.indexOf("file:") === 0 ? art + "?" + encodeURIComponent(title) : art
    readonly property string artist: has ? (player.artist || player.appName || "") : ""
    readonly property string title: has ? player.title : "재생 중인 미디어 없음"
    readonly property color onC: Appearance.colors.colOnPrimaryContainer
    // 커버를 못 읽으면(프리셋을 바꾸는 중이거나 플레이어가 파일을 아직 쓰는 중) 1.5초 뒤 최대 3번 다시 읽는다
    property int artRetries: 0
    onArtChanged: artRetries = 0
    function retryArt() {
        if (art === "" || artRetries >= 3) return
        artRetries++
        retryTimer.restart()
    }
    Timer {
        id: retryTimer
        interval: 1500
        onTriggered: {
            for (const im of [artImg, thumbImg]) { im.source = ""; im.source = Qt.binding(() => root.artSrc) }
        }
    }

    Lyrics {
        id: lyrics
        active: root.lyricsOn && root.has && root.visible
        visibleUse: root.lyricsOn
        title: root.has ? root.player.title : ""
        artist: root.has ? root.player.artist : ""
        duration: root.has ? root.player.duration : 0
        position: root.has ? root.player.position : 0
        playing: root.has && root.player.playing
    }

    // 카드 모양으로 잘린 그림 판 (1x1, 1x2, 1x3, 2x2 의 앨범 그림)
    Item {
        id: artLayer
        anchors.fill: parent
        visible: false
        layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
        Rectangle { anchors.fill: parent; color: "transparent" }
        Rectangle {
            x: 0; y: 0
            width: root.mode === "1x1" ? root.width : root.mode === "2x2" ? root.width : 120
            height: root.mode === "1x1" ? root.height : root.mode === "2x2" ? 150 : 120
            color: Appearance.colors.colSurfaceContainerLow
            MaterialSymbol { anchors.centerIn: parent; visible: artImg.status !== Image.Ready; text: "music_note"; fill: 1; iconSize: 40; color: Appearance.colors.colOnSecondaryContainer }
            Image {
                id: artImg
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize.width: 400
                cache: false
                source: root.artSrc
                onStatusChanged: if (status === Image.Error) root.retryArt()
            }
            // 1x1 아래쪽 어둡게
            Rectangle {
                visible: root.mode === "1x1"
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.4; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.75) }
                }
            }
        }
    }
    Item { id: cardMask; anchors.fill: parent; visible: false; layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale)); Rectangle { anchors.fill: parent; radius: root.radius } }
    MultiEffect {
        anchors.fill: parent
        visible: root.mode !== "2x3"
        source: artLayer
        maskEnabled: true
        maskSource: cardMask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }

    // 재생 단추 (쿠키 모양)
    component PlayBtn: Item {
        id: pb
        property var player
        property real size: 40
        property color shapeColor: Appearance.colors.colPrimary
        property color glyphColor: Appearance.colors.colOnPrimary
        implicitWidth: size; implicitHeight: size
        ShapeItem { anchors.fill: parent; shape: "Cookie12Sided"; color: pb.shapeColor; scale: ma.pressed ? 0.9 : 1
            Behavior on scale { NumberAnimation { duration: 120 } } }
        MaterialSymbol { anchors.centerIn: parent; text: pb.player && pb.player.playing ? "pause" : "play_arrow"; fill: 1; iconSize: pb.size * 0.55; color: pb.glyphColor }
        MouseArea { id: ma; anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (e) => { if (!pb.player) return; if (e.button === Qt.RightButton) pb.player.next(); else pb.player.playPause() } }
    }
    component IconBtn: RippleButton {
        id: ib
        property string icon
        property color glyph: Appearance.colors.colOnPrimaryContainer
        implicitWidth: 32; implicitHeight: 32; buttonRadius: 16
        MaterialSymbol { anchors.centerIn: parent; text: ib.icon; fill: 1; iconSize: 22; color: ib.glyph }
    }

    // ---- 1x1: 그림 위에 단추만
    Row {
        visible: root.mode === "1x1"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 8
        spacing: 2
        IconBtn { anchors.verticalCenter: parent.verticalCenter; icon: "skip_previous"; glyph: "#ffffff"; onClicked: if (root.has) root.player.previous() }
        PlayBtn { anchors.verticalCenter: parent.verticalCenter; player: root.has ? root.player : null; size: 38; shapeColor: Qt.rgba(1, 1, 1, 0.9); glyphColor: "#000000" }
        IconBtn { anchors.verticalCenter: parent.verticalCenter; icon: "skip_next"; glyph: "#ffffff"; onClicked: if (root.has) root.player.next() }
    }

    // ---- 1x2 / 1x3: 오른쪽 글자
    Item {
        visible: root.mode === "1x2" || root.mode === "1x3"
        x: 132; y: 0
        width: root.width - 132 - 12; height: 120
        Column {
            y: 16
            width: parent.width
            StyledText { width: parent.width; elide: Text.ElideRight; text: root.has ? root.artist : root.title; font.weight: Font.Bold; color: root.onC }
            StyledText { width: parent.width; elide: Text.ElideRight; visible: root.has; text: root.title; opacity: 0.7; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
        }
        // 1x2: 가운데 아래 단추
        Row {
            visible: root.mode === "1x2"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom; anchors.bottomMargin: 10
            spacing: 4
            IconBtn { anchors.verticalCenter: parent.verticalCenter; icon: "skip_previous"; onClicked: if (root.has) root.player.previous() }
            PlayBtn { anchors.verticalCenter: parent.verticalCenter; player: root.has ? root.player : null; size: 38 }
            IconBtn { anchors.verticalCenter: parent.verticalCenter; icon: "skip_next"; onClicked: if (root.has) root.player.next() }
        }
        // 1x3: 오른쪽 아래 단추 알약
        Rectangle {
            visible: root.mode === "1x3"
            anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.bottomMargin: 12
            width: pillRow.implicitWidth + 12; height: 44; radius: 22
            color: ColorUtils.transparentize(Appearance.colors.colLayer0, 0.8)
            Row {
                id: pillRow
                anchors.centerIn: parent
                spacing: 2
                IconBtn { anchors.verticalCenter: parent.verticalCenter; icon: "lyrics"; glyph: Config.store.desktopMediaLyrics ? Appearance.colors.colPrimary : Appearance.colors.colOnPrimaryContainer
                    onClicked: Config.store.desktopMediaLyrics = !Config.store.desktopMediaLyrics }
                PlayBtn { anchors.verticalCenter: parent.verticalCenter; player: root.has ? root.player : null; size: 36 }
                IconBtn { anchors.verticalCenter: parent.verticalCenter; icon: "skip_next"; onClicked: if (root.has) root.player.next() }
            }
        }
    }

    // ---- 2x2: 위 그림, 아래 글자와 단추
    Item {
        visible: root.mode === "2x2"
        y: 150; width: root.width; height: root.height - 150
        Column {
            x: 14; y: 8; width: parent.width - 28
            StyledText { width: parent.width; elide: Text.ElideRight; text: root.has ? root.artist : root.title; font.weight: Font.Bold; color: root.onC }
            StyledText { width: parent.width; elide: Text.ElideRight; visible: root.has; text: root.title; opacity: 0.7; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom; anchors.bottomMargin: 8
            spacing: 8
            IconBtn { anchors.verticalCenter: parent.verticalCenter; icon: "skip_previous"; onClicked: if (root.has) root.player.previous() }
            PlayBtn { anchors.verticalCenter: parent.verticalCenter; player: root.has ? root.player : null; size: 44 }
            IconBtn { anchors.verticalCenter: parent.verticalCenter; icon: "skip_next"; onClicked: if (root.has) root.player.next() }
        }
    }

    // ---- 2x3: 머리 (작은 그림 + 제목) + 가사
    Item {
        visible: root.mode === "2x3"
        anchors.fill: parent
        Rectangle {
            id: thumb
            x: 14; y: 14; width: 54; height: 54; radius: 14
            color: Appearance.colors.colPrimaryContainer
            clip: true
            Image { anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false; sourceSize.width: 160; source: root.artSrc; visible: false; id: thumbImg; onStatusChanged: if (status === Image.Error) root.retryArt(); layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale)) }
            Item { id: thumbMask; anchors.fill: parent; visible: false; layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale)); Rectangle { anchors.fill: parent; radius: 14 } }
            MaterialSymbol { anchors.centerIn: parent; visible: thumbImg.status !== Image.Ready; text: "music_note"; fill: 1; iconSize: 28; color: Appearance.colors.colOnPrimaryContainer }
            MultiEffect { anchors.fill: parent; source: thumbImg; maskEnabled: true; maskSource: thumbMask; maskThresholdMin: 0.5; maskSpreadAtMin: 1; visible: thumbImg.status === Image.Ready }
        }
        Column {
            x: thumb.x + thumb.width + 12
            anchors.verticalCenter: thumb.verticalCenter
            width: parent.width - x - 64
            StyledText { width: parent.width; elide: Text.ElideRight; text: root.title; font.weight: Font.Bold; font.italic: true; color: root.onC }
            StyledText { width: parent.width; elide: Text.ElideRight; text: root.artist; opacity: 0.7; font.pixelSize: Appearance.font.pixelSize.smaller; color: root.onC }
        }
        PlayBtn { anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: thumb.verticalCenter; player: root.has ? root.player : null; size: 44 }
    }

    // ---- 가사 (1x3 아래, 2x3 아래)
    Rectangle {
        visible: root.lyricsOn
        x: 12
        y: root.mode === "2x3" ? 82 : 132
        width: root.width - 24
        height: root.height - y - 12
        radius: Appearance.rounding.large
        color: ColorUtils.transparentize(Appearance.colors.colLayer0, 0.8)
        clip: true
        // 왼쪽 사이드바 미디어 페이지와 같다: 지금 줄이 가운데로 부드럽게 스크롤되고, 줄을 누르면 그 위치로 이동, 시간 정보 없는 가사는 스크롤
        ListView {
            id: lyricList
            anchors.fill: parent
            anchors.margins: 8
            visible: lyrics.synced
            clip: true
            interactive: false
            model: lyrics.lines
            currentIndex: Math.max(0, lyrics.current)
            highlightRangeMode: ListView.StrictlyEnforceRange
            preferredHighlightBegin: height / 2 - 18
            preferredHighlightEnd: height / 2 + 18
            highlightMoveDuration: 450
            highlightMoveVelocity: -1
            delegate: Item {
                id: line
                required property var modelData
                required property int index
                readonly property bool cur: index === lyrics.current
                width: lyricList.width
                height: lt.implicitHeight + 10
                StyledText {
                    id: lt
                    anchors.centerIn: parent
                    width: parent.width - 12
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: line.modelData.text !== "" ? line.modelData.text : "♪"
                    font.pixelSize: line.cur ? Appearance.font.pixelSize.larger : Appearance.font.pixelSize.small
                    font.weight: line.cur ? Font.Bold : Font.Normal
                    color: line.cur ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
                    opacity: line.cur ? 1 : Math.max(0.2, 0.65 - Math.abs(line.index - lyrics.current) * 0.1)
                    Behavior on opacity { NumberAnimation { duration: 250 } }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (root.has && root.player && root.player.canSeek) root.player.seek(line.modelData.t)
                }
            }
        }
        Flickable {
            anchors.fill: parent
            anchors.margins: 12
            visible: lyrics.status === "plain"
            clip: true
            contentHeight: plainText.implicitHeight
            StyledText { id: plainText; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: lyrics.plain; color: Appearance.colors.colOnLayer1 }
        }
        StyledText {
            anchors.centerIn: parent
            visible: !lyrics.synced && lyrics.status !== "plain"
            width: parent.width - 24
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            maximumLineCount: 6
            elide: Text.ElideRight
            text: !root.has ? "재생 중인 곡이 없어요" : lyrics.status === "loading" ? "가사 찾는 중..." : lyrics.status === "plain" ? lyrics.plain : "가사를 찾지 못했어요"
            color: Appearance.colors.colSubtext
        }
    }
}

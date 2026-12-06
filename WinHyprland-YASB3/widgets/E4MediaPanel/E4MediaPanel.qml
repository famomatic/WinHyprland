// end4 MediaControls 의 YASB 이식본: 바의 미디어(E4Media)를 왼쪽 클릭하면 아래로 열리는 플레이어 + 싱크 가사. GPL-3.0
// 가사는 LRCLIB(lrclib.net)에서 받는다. 패널이 열려 있을 때만 받고, 곡마다 한 번만 받는다.
// config.yaml 바의 hidden 자리에 넣는다.
import QtQuick
import QtQuick.Effects
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property int width: Appearance.sizes.mediaControlsWidth + 40
        property int lyricsHeight: 250
        property int gap: 6
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0

    NowPlaying { id: player; positionInterval: popup.visible ? 500 : 10000 }
    readonly property bool has: player.available && player.title !== ""
    function mmss(s) { s = Math.max(0, Math.floor(s || 0)); const m = Math.floor(s / 60), r = s % 60; return m + ":" + (r < 10 ? "0" : "") + r }

    Lyrics {
        id: lyrics
        active: Config.store.mediaLyrics && popup.visible
        visibleUse: popup.visible
        title: player.title
        artist: player.artist
        duration: player.duration
        position: player.position
        playing: player.playing
    }

    Connections {
        target: GlobalStates
        function onMediaPanelRequested(screenName, centerX) {
            if (screenName !== root.bar.screenName) { if (popup.visible) popup.close(); return }
            if (popup.visible) { popup.close(); return }
            root.place(centerX)
            popup.open()
        }
    }
    function place(cx) {
        const s = root.Screen
        popup.width = settings.width
        let x = cx - popup.width / 2
        x = Math.max(s.virtualX + settings.gap, Math.min(x, s.virtualX + s.width - popup.width - settings.gap))
        popup.x = Math.round(x)
        popup.y = Math.round(root.bar.mapToGlobal(0, root.bar.height).y + settings.gap)
    }

    BackdropPopup {
        id: popup
        property real reveal: 0
        title: "end4 Media"
        anchor: root
        theme: root.theme
        backdropItem: surface
        height: surface.implicitHeight
        font.family: Appearance.font.family.main
        enter: NumberAnimation { target: popup; property: "reveal"; to: 1; duration: Appearance.animation.elementMoveEnter.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve }
        exit: NumberAnimation { target: popup; property: "reveal"; to: 0; duration: Appearance.animation.elementMoveExit.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveExit.bezierCurve }
        onVisibleChanged: if (!visible) reveal = 0

        Rectangle {
            id: surface
            width: parent.width
            height: implicitHeight
            implicitHeight: col.implicitHeight + 20
            y: (1 - popup.reveal) * -20
            opacity: popup.reveal
            radius: Appearance.rounding.large
            color: Appearance.colors.colUiBackground
            border.width: 1
            border.color: ColorUtils.transparentize(Appearance.colors.colLayer0Border, 0.5)
            focus: true
            Keys.onEscapePressed: popup.close()

            Column {
                id: col
                x: 10; y: 10
                width: parent.width - 20
                spacing: 10

                // ------------------------------------------------ 플레이어
                Rectangle {
                    id: card
                    width: parent.width
                    height: 184
                    radius: Appearance.rounding.normal
                    color: Appearance.colors.colLayer1
                    clip: true

                    // 흐린 앨범 아트 배경: 카드보다 크게 흐린 뒤 둥근 모양으로 잘라 가장자리 번짐(사각 테두리)을 없앤다
                    Item {
                        anchors.fill: parent
                        visible: bgImg.status === Image.Ready
                        opacity: 0.55
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            maskEnabled: true
                            maskSource: bgMask
                            maskThresholdMin: 0.5
                            maskSpreadAtMin: 1
                        }
                        Item {
                            id: bgArt
                            anchors.fill: parent
                            anchors.margins: -48
                            visible: false
                            layer.enabled: true
                            Image {
                                id: bgImg
                                anchors.fill: parent
                                fillMode: Image.PreserveAspectCrop
                                source: root.has ? player.thumbnail : ""
                                asynchronous: true
                            }
                        }
                        MultiEffect {
                            anchors.fill: bgArt
                            source: bgArt
                            autoPaddingEnabled: false
                            blurEnabled: true; blur: 1; blurMax: 64
                            saturation: 0.2
                        }
                    }
                    Item {
                        id: bgMask
                        anchors.fill: parent; visible: false; layer.enabled: true
                        Rectangle { anchors.fill: parent; radius: card.radius }
                    }
                    Rectangle { anchors.fill: parent; radius: card.radius; color: ColorUtils.transparentize(Appearance.colors.colLayer0Base, 0.4) }

                    // 앨범 아트
                    Rectangle {
                        id: art
                        x: 12; y: 12
                        width: card.height - 24; height: width
                        radius: Appearance.rounding.small
                        color: Appearance.colors.colSecondaryContainer
                        Image { id: artImg; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; source: root.has ? player.thumbnail : ""; asynchronous: true; visible: false; layer.enabled: true }
                        MultiEffect { anchors.fill: parent; source: artImg; visible: artImg.status === Image.Ready; maskEnabled: true; maskSource: artMask }
                        Item { id: artMask; anchors.fill: parent; visible: false; layer.enabled: true; Rectangle { anchors.fill: parent; radius: art.radius } }
                        MaterialSymbol { anchors.centerIn: parent; visible: artImg.status !== Image.Ready; text: "music_note"; fill: 1; iconSize: 56; color: Appearance.colors.colOnSecondaryContainer }
                    }

                    // 제목 / 아티스트 / 앱
                    Column {
                        x: art.x + art.width + 14
                        y: 14
                        width: card.width - x - 14
                        spacing: 2
                        StyledText {
                            width: parent.width
                            text: root.has ? player.title : "재생 중인 미디어 없음"
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            font.pixelSize: Appearance.font.pixelSize.larger
                            font.weight: Font.DemiBold
                            color: Appearance.colors.colOnLayer1
                        }
                        StyledText {
                            width: parent.width
                            elide: Text.ElideRight
                            text: root.has ? player.artist : ""
                            color: Appearance.colors.colSubtext
                        }
                        Row {
                            spacing: 4
                            topPadding: 4
                            RippleButton {
                                visible: root.has && player.appName !== ""
                                implicitHeight: 24
                                implicitWidth: appLabel.implicitWidth + 36
                                buttonRadius: 12
                                colBackground: Appearance.colors.colSecondaryContainer
                                colBackgroundHover: Appearance.colors.colSecondaryContainerHover
                                tooltip: "앱 열기"
                                onClicked: player.openApp()
                                Row {
                                    anchors.centerIn: parent
                                    spacing: 4
                                    MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "open_in_new"; iconSize: 14; color: Appearance.colors.colOnSecondaryContainer }
                                    StyledText { id: appLabel; anchors.verticalCenter: parent.verticalCenter; text: player.appName; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colOnSecondaryContainer }
                                }
                            }
                            RippleButton {
                                visible: player.sessionCount > 1
                                implicitHeight: 24
                                implicitWidth: sessLabel.implicitWidth + 36
                                buttonRadius: 12
                                colBackground: Appearance.colors.colLayer2
                                colBackgroundHover: Appearance.colors.colLayer2Hover
                                tooltip: "다른 플레이어로"
                                onClicked: player.switchSession(1)
                                Row {
                                    anchors.centerIn: parent
                                    spacing: 2
                                    StyledText { id: sessLabel; anchors.verticalCenter: parent.verticalCenter; text: "플레이어 " + player.sessionCount + "개"; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colOnLayer2 }
                                    MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "chevron_right"; iconSize: 16; color: Appearance.colors.colOnLayer2 }
                                }
                            }
                        }
                    }

                    // 진행 막대 + 버튼
                    Item {
                        x: art.x + art.width + 14
                        width: card.width - x - 14
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 10
                        height: 76
                        StyledText {
                            anchors.left: parent.left
                            y: 0
                            text: root.mmss(lyrics.estimated)
                            font.pixelSize: Appearance.font.pixelSize.smallest + 1
                            font.features: { "tnum": 1 }
                            color: Appearance.colors.colSubtext
                        }
                        StyledText {
                            anchors.right: parent.right
                            y: 0
                            text: root.mmss(player.duration)
                            font.pixelSize: Appearance.font.pixelSize.smallest + 1
                            font.features: { "tnum": 1 }
                            color: Appearance.colors.colSubtext
                        }
                        StyledSlider {
                            y: 10
                            width: parent.width
                            trackHeight: 6
                            showPercent: false
                            value: player.duration > 0 ? Math.min(1, lyrics.estimated / player.duration) : 0
                            onMoved: (v) => { if (player.canSeek) player.seek(v * player.duration) }
                        }
                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            spacing: 6
                            RippleButton {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: player.canShuffle
                                toggled: player.shuffle
                                implicitWidth: 34; implicitHeight: 34; buttonRadius: 17
                                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                                colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                                colBackgroundHover: Appearance.colors.colLayer2Hover
                                tooltip: "섞기"
                                onClicked: player.toggleShuffle()
                                MaterialSymbol { anchors.centerIn: parent; text: "shuffle"; iconSize: 20; color: player.shuffle ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1 }
                            }
                            RippleButton {
                                anchors.verticalCenter: parent.verticalCenter
                                implicitWidth: 38; implicitHeight: 38; buttonRadius: 19
                                colBackgroundHover: Appearance.colors.colLayer2Hover
                                onClicked: player.previous()
                                MaterialSymbol { anchors.centerIn: parent; text: "skip_previous"; fill: 1; iconSize: 26; color: Appearance.colors.colOnLayer1 }
                            }
                            RippleButton {
                                anchors.verticalCenter: parent.verticalCenter
                                implicitWidth: 56; implicitHeight: 42
                                buttonRadius: player.playing ? Appearance.rounding.normal : 21
                                colBackground: Appearance.colors.colPrimary
                                colBackgroundHover: Appearance.colors.colPrimaryHover
                                colRipple: Appearance.colors.colPrimaryActive
                                onClicked: player.playPause()
                                MaterialSymbol { anchors.centerIn: parent; text: player.playing ? "pause" : "play_arrow"; fill: 1; iconSize: 28; color: Appearance.colors.colOnPrimary }
                            }
                            RippleButton {
                                anchors.verticalCenter: parent.verticalCenter
                                implicitWidth: 38; implicitHeight: 38; buttonRadius: 19
                                colBackgroundHover: Appearance.colors.colLayer2Hover
                                onClicked: player.next()
                                MaterialSymbol { anchors.centerIn: parent; text: "skip_next"; fill: 1; iconSize: 26; color: Appearance.colors.colOnLayer1 }
                            }
                            RippleButton {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: player.canRepeat
                                toggled: player.repeat !== "none"
                                implicitWidth: 34; implicitHeight: 34; buttonRadius: 17
                                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                                colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                                colBackgroundHover: Appearance.colors.colLayer2Hover
                                tooltip: player.repeat === "track" ? "한 곡 반복" : player.repeat === "list" ? "전체 반복" : "반복 안 함"
                                onClicked: player.cycleRepeat()
                                MaterialSymbol { anchors.centerIn: parent; text: player.repeat === "track" ? "repeat_one" : "repeat"; iconSize: 20
                                    color: player.repeat !== "none" ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1 }
                            }
                        }
                    }
                }

                // ------------------------------------------------ 가사
                Rectangle {
                    id: lyricsCard
                    width: parent.width
                    height: Config.store.mediaLyrics ? root.settings.lyricsHeight : 44
                    Behavior on height { NumberAnimation { duration: Appearance.animation.elementResize.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementResize.bezierCurve } }
                    radius: Appearance.rounding.normal
                    color: Appearance.colors.colLayer1
                    clip: true

                    Row {
                        x: 14; y: 12
                        spacing: 6
                        MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "lyrics"; iconSize: 20; color: Appearance.colors.colOnLayer1 }
                        StyledText { anchors.verticalCenter: parent.verticalCenter; text: "가사"; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer1 }
                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: Config.store.mediaLyrics
                            text: lyrics.status === "loading" ? "• 찾는 중" : lyrics.status === "plain" ? "• 시간 정보 없음" : lyrics.synced ? "• LRCLIB" : ""
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            color: Appearance.colors.colSubtext
                        }
                    }
                    StyledSwitch {
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        y: 6
                        scale: 0.85
                        checked: Config.store.mediaLyrics
                        onToggled: Config.store.mediaLyrics = !Config.store.mediaLyrics
                    }

                    Item {
                        id: lyricsArea
                        x: 10; y: 44
                        width: parent.width - 20
                        height: parent.height - y - 10
                        visible: Config.store.mediaLyrics

                        // 싱크 가사: 지금 줄이 가운데로 미끄러진다
                        ListView {
                            id: lyricList
                            anchors.fill: parent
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
                                id: lineItem
                                required property var modelData
                                required property int index
                                readonly property int dist: Math.abs(index - lyrics.current)
                                readonly property bool isCurrent: index === lyrics.current
                                width: lyricList.width
                                height: lineText.implicitHeight + 10
                                StyledText {
                                    id: lineText
                                    anchors.centerIn: parent
                                    width: parent.width - 20
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.Wrap
                                    text: lineItem.modelData.text !== "" ? lineItem.modelData.text : "♪"
                                    font.pixelSize: lineItem.isCurrent ? Appearance.font.pixelSize.larger : Appearance.font.pixelSize.normal
                                    font.weight: lineItem.isCurrent ? Font.DemiBold : Font.Normal
                                    color: lineItem.isCurrent ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer1
                                    opacity: lineItem.isCurrent ? 1 : Math.max(0.25, 0.7 - lineItem.dist * 0.12)
                                    Behavior on opacity { NumberAnimation { duration: 250 } }
                                    Behavior on color { ColorAnimation { duration: 250 } }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: if (player.canSeek) player.seek(lineItem.modelData.t)
                                }
                            }
                        }
                        // 시간 정보 없는 가사
                        Flickable {
                            anchors.fill: parent
                            visible: lyrics.status === "plain"
                            clip: true
                            contentHeight: plainText.implicitHeight
                            StyledText {
                                id: plainText
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.Wrap
                                text: lyrics.plain
                                color: Appearance.colors.colOnLayer1
                            }
                        }
                        // 상태
                        Column {
                            anchors.centerIn: parent
                            visible: !lyrics.synced && lyrics.status !== "plain"
                            spacing: 6
                            Item {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 44; height: 44
                                MaterialSymbol {
                                    anchors.centerIn: parent
                                    visible: lyrics.status !== "loading"
                                    text: "music_note"; iconSize: 44
                                    color: Appearance.colors.colOutlineVariant
                                }
                                MaterialSymbol {
                                    anchors.centerIn: parent
                                    visible: lyrics.status === "loading"
                                    text: "lyrics"; iconSize: 44
                                    color: Appearance.colors.colOutlineVariant
                                    SequentialAnimation on rotation {
                                        running: lyrics.status === "loading"
                                        loops: Animation.Infinite
                                        NumberAnimation { from: -12; to: 12; duration: 600; easing.type: Easing.InOutSine }
                                        NumberAnimation { from: 12; to: -12; duration: 600; easing.type: Easing.InOutSine }
                                    }
                                }
                            }
                            StyledText {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: !root.has ? "재생 중인 곡이 없어요" : lyrics.status === "loading" ? "가사를 찾는 중..." : "가사를 찾지 못했어요"
                                color: Appearance.colors.colSubtext
                            }
                        }
                    }
                }
            }
        }
    }
}

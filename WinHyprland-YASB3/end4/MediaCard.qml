// end4 Player: 흐린 앨범 아트 배경, 앨범 아트, 제목/아티스트, 진행 막대, 이전/재생/다음. GPL-3.0
import QtQuick
import QtQuick.Effects
import Yasb

Rectangle {
    id: root
    property var player: null   // NowPlaying
    readonly property bool has: player && player.available && player.title !== ""
    function mmss(s) { s = Math.max(0, Math.floor(s)); const m = Math.floor(s / 60), r = s % 60; return m + ":" + (r < 10 ? "0" : "") + r }

    implicitHeight: 136
    radius: Appearance.rounding.normal
    color: Appearance.colors.colLayer1
    clip: true

    // 흐린 앨범 아트 배경: 카드보다 크게 흐린 뒤 둥근 모양으로 잘라 가장자리 번짐(사각 테두리)을 없앤다
    Item {
        anchors.fill: parent
        visible: bgImg.status === Image.Ready
        opacity: 0.5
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
                source: root.has ? root.player.thumbnail : ""
                asynchronous: true
            }
        }
        MultiEffect {
            anchors.fill: bgArt
            source: bgArt
            autoPaddingEnabled: false
            blurEnabled: true; blur: 1; blurMax: 48
            saturation: 0.1
        }
    }
    Item {
        id: bgMask
        anchors.fill: parent; visible: false; layer.enabled: true
        Rectangle { anchors.fill: parent; radius: root.radius }
    }
    Rectangle { anchors.fill: parent; radius: root.radius; color: ColorUtils.transparentize(Appearance.colors.colLayer0Base, 0.45) }

    // 앨범 아트
    Rectangle {
        id: art
        x: 12; y: 12
        width: root.height - 24; height: width
        radius: Appearance.rounding.verysmall
        color: Appearance.colors.colSecondaryContainer
        Image {
            id: artImg
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            source: root.has ? root.player.thumbnail : ""
            asynchronous: true
            visible: false
            layer.enabled: true
        }
        MultiEffect {
            anchors.fill: parent
            source: artImg
            visible: artImg.status === Image.Ready
            maskEnabled: true
            maskSource: artMask
        }
        Item {
            id: artMask
            anchors.fill: parent; visible: false; layer.enabled: true
            Rectangle { anchors.fill: parent; radius: art.radius }
        }
        MaterialSymbol {
            anchors.centerIn: parent
            visible: artImg.status !== Image.Ready
            text: "music_note"; iconSize: 40; fill: 1
            color: Appearance.colors.colOnSecondaryContainer
        }
    }

    Column {
        x: art.x + art.width + 14
        y: 14
        width: root.width - x - 14
        spacing: 0
        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: root.has ? root.player.title : "재생 중인 미디어 없음"
            font.pixelSize: Appearance.font.pixelSize.large
            font.weight: Font.DemiBold
            color: Appearance.colors.colOnLayer1
        }
        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: root.has ? (root.player.artist || root.player.appName) : ""
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
        }
    }

    Item {
        x: art.x + art.width + 14
        width: root.width - x - 14
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10
        height: 62

        StyledSlider {
            id: prog
            width: parent.width
            trackHeight: 4
            showPercent: false
            value: root.has && root.player.duration > 0 ? root.player.position / root.player.duration : 0
            onMoved: (v) => { if (root.has && root.player.canSeek) root.player.seek(v * root.player.duration) }
        }
        StyledText {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6
            text: root.has ? root.mmss(root.player.position) + " / " + root.mmss(root.player.duration) : ""
            font.pixelSize: Appearance.font.pixelSize.smallest + 1
            font.features: { "tnum": 1 }
            color: Appearance.colors.colSubtext
        }
        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: 4
            RippleButton {
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: 32; implicitHeight: 32; buttonRadius: 16
                colBackgroundHover: Appearance.colors.colLayer2Hover
                onClicked: if (root.has) root.player.previous()
                MaterialSymbol { anchors.centerIn: parent; text: "skip_previous"; fill: 1; iconSize: 22; color: Appearance.colors.colOnLayer1 }
            }
            RippleButton {
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: 44; implicitHeight: 36
                buttonRadius: root.has && root.player.playing ? Appearance.rounding.normal : 18
                colBackground: Appearance.colors.colPrimary
                colBackgroundHover: Appearance.colors.colPrimaryHover
                colRipple: Appearance.colors.colPrimaryActive
                onClicked: if (root.has) root.player.playPause()
                MaterialSymbol { anchors.centerIn: parent; text: root.has && root.player.playing ? "pause" : "play_arrow"; fill: 1; iconSize: 24; color: Appearance.colors.colOnPrimary }
            }
            RippleButton {
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: 32; implicitHeight: 32; buttonRadius: 16
                colBackgroundHover: Appearance.colors.colLayer2Hover
                onClicked: if (root.has) root.player.next()
                MaterialSymbol { anchors.centerIn: parent; text: "skip_next"; fill: 1; iconSize: 22; color: Appearance.colors.colOnLayer1 }
            }
        }
    }
}

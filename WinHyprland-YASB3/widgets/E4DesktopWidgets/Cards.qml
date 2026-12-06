// end4-pC 배경 위젯 나머지를 kind 에 따라 하나 그린다: 달력, 메모, 할 일, 타이머, 세계 시계, 소리 막대, 사용자 카드,
// 사진(돌아가며), 사진 카드, 모양 사진, 스티커, 문구. 크기는 원본과 같은 칸(132x120, 사이 12)을 쓴다. GPL-3.0
import QtQuick
import QtQuick.Effects
import Yasb
import "../../end4"

Item {
    id: root
    property string kind: "calendar"
    implicitWidth: loader.item ? loader.item.implicitWidth : 100
    implicitHeight: loader.item ? loader.item.implicitHeight : 100
    NamedColors { id: pal }
    function sizeOf(mode, def) { const m = String(mode).match(/^(\d+)x(\d+)$/); const r = m ? [+m[1], +m[2]] : def
        return { w: r[1] * 132 + (r[1] - 1) * 12, h: r[0] * 120 + (r[0] - 1) * 12 } }
    function fileUrl(p) { return p === "" ? "" : /^file:/.test(p) ? p : "file:///" + String(p).replace(/\\/g, "/") }

    Loader {
        id: loader
        sourceComponent: root.kind === "calendar" ? calendarC : root.kind === "notes" ? notesC : root.kind === "todo" ? todoC
            : root.kind === "timers" ? timersC : root.kind === "worldclock" ? worldC : root.kind === "visualizer" ? vizC
            : root.kind === "usercard" ? userC : root.kind === "images" ? imagesC : root.kind === "sticker" ? stickerC
            : root.kind === "customimage" ? shapeImgC : root.kind === "imagecard" ? imageCardC : textC
    }

    Component { id: calendarC; DeskCalendar { sizeMode: Config.store.desktopCalendarSize } }
    Component { id: notesC; DeskList { kind: "notes" } }
    Component { id: todoC; DeskList { kind: "todo" } }
    Component { id: timersC; DeskTimers {} }
    Component { id: worldC; DeskWorldClock {} }
    Component { id: vizC; Visualizer {} }
    Component { id: userC; DeskUser {} }
    Component { id: stickerC; Sticker {} }

    // 모양 사진: 그림을 Material 모양으로 (그림자는 같은 모양). 끌어다 놓기, 휠로 크기
    Component {
        id: shapeImgC
        Item {
            id: si
            readonly property string p: Config.store.desktopCustomImagePath
            implicitWidth: Config.store.desktopCustomImageSize
            implicitHeight: Config.store.desktopCustomImageSize
            Behavior on implicitWidth { NumberAnimation { duration: 150 } }
            Behavior on implicitHeight { NumberAnimation { duration: 150 } }
            Item {
                anchors.fill: parent
                visible: Config.store.desktopWidgetShadow
                ShapeItem { id: siShadow; anchors.fill: parent; shape: Config.store.desktopCustomImageShape; color: Appearance.colors.colShadow; ownLayer: false; visible: false; layer.enabled: true; layer.smooth: true }
                MultiEffect { anchors.fill: parent; anchors.topMargin: 4; anchors.bottomMargin: -4; source: siShadow; blurEnabled: true; blur: 1; blurMax: 24; opacity: 0.45 }
            }
            ShapedImage {
                anchors.fill: parent
                shape: Config.store.desktopCustomImageShape
                source: root.fileUrl(si.p)
                MaterialSymbol { anchors.centerIn: parent; visible: !parent.ready; text: siDrop.hover ? "download" : "image"; fill: siDrop.hover ? 1 : 0
                    iconSize: parent.width / 3; color: siDrop.hover ? Appearance.colors.colPrimary : Appearance.colors.colOnPrimaryContainer }
            }
            ImageDrop { id: siDrop; anchors.fill: parent; onPicked: (p) => Config.store.desktopCustomImagePath = p }
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.NoButton; enabled: !Config.store.desktopWidgetsLocked
                onWheel: (w) => Config.store.desktopCustomImageSize = Math.max(80, Math.min(800, Config.store.desktopCustomImageSize + (w.angleDelta.y > 0 ? 10 : -10))) }
        }
    }

    // 사진 카드 / 돌아가는 사진: 카드 모양으로 꽉 채운 그림
    component PhotoCard: Card {
        id: pc
        property string src: ""
        property string emptyText: ""
        property bool dropTarget: false
        signal dropped(string path)
        plain: true
        Item { id: pcSrc; anchors.fill: parent; visible: false; layer.enabled: true; layer.smooth: true
            Image { id: pcImg; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 1200; source: pc.src } }
        Item { id: pcMask; anchors.fill: parent; visible: false; layer.enabled: true; layer.smooth: true; Rectangle { anchors.fill: parent; radius: pc.radius } }
        MultiEffect { anchors.fill: parent; source: pcSrc; visible: pcImg.status === Image.Ready; maskEnabled: true; maskSource: pcMask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
        Rectangle { anchors.fill: parent; radius: pc.radius; visible: pcImg.status !== Image.Ready; color: ColorUtils.transparentize(Appearance.colors.colPrimaryContainer, 0.3) }
        Column {
            anchors.centerIn: parent
            visible: pcImg.status !== Image.Ready
            spacing: 4
            MaterialSymbol { anchors.horizontalCenter: parent.horizontalCenter; text: pcDrop.hover ? "download" : "image"; fill: pcDrop.hover ? 1 : 0; iconSize: 40
                color: pcDrop.hover ? Appearance.colors.colPrimary : Appearance.colors.colOnPrimaryContainer }
            StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: pc.emptyText; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colOnPrimaryContainer }
        }
        ImageDrop { id: pcDrop; anchors.fill: parent; enabled: pc.dropTarget; onPicked: (p) => pc.dropped(p) }
    }
    Component {
        id: imageCardC
        PhotoCard {
            readonly property var sz: root.sizeOf(Config.store.desktopImageCardSize, [2, 2])
            implicitWidth: sz.w; implicitHeight: sz.h
            src: root.fileUrl(Config.store.desktopImageCardPath)
            emptyText: "그림을 끌어다 놓으세요"
            dropTarget: true
            onDropped: (p) => Config.store.desktopImageCardPath = p
        }
    }
    Component {
        id: imagesC
        PhotoCard {
            id: ic
            implicitWidth: 276; implicitHeight: 252
            WallpaperLibrary {
                id: pics
                folders: Config.store.desktopImagesFolder !== "" ? [Config.store.desktopImagesFolder] : []
                Component.onCompleted: refresh()
            }
            property int idx: 0
            Timer { interval: Math.max(1, Config.store.desktopImagesMinutes) * 60000; running: true; repeat: true
                onTriggered: if (pics.images.length) ic.idx = Math.floor(Math.random() * pics.images.length) }
            src: pics.images.length ? root.fileUrl(String(pics.images[ic.idx % pics.images.length].path)) : ""
            emptyText: "설정 앱에서 사진 폴더를 고르세요"
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onClicked: if (pics.images.length) ic.idx = (ic.idx + 1) % pics.images.length }
        }
    }

    // 문구: 두 번 클릭하면 고치기 (Ctrl+Enter 저장, Esc 취소). 휠로 글자 크기. 그림자는 원본처럼 아래로 번지는 그림자
    Component {
        id: textC
        Item {
            id: tc
            property bool editing: false
            implicitWidth: Math.max(60, edit.implicitWidth + 8)
            implicitHeight: edit.implicitHeight + 4
            readonly property color col: pal.get(Config.store.desktopCustomTextColor, Appearance.colors.colOnSurface)
            // 그림자는 글자와 따로 그린다. 글자 자체를 레이어(텍스처)에 넣으면 배율로 키울 때 비트맵처럼 늘어나 흐려진다.
            // 그림자는 어차피 번지므로 해상도가 낮아도 된다.
            Text {
                visible: Config.store.desktopCustomTextShadow
                x: edit.x; y: edit.y + 2
                width: edit.width; height: edit.height
                text: edit.text
                font: edit.font
                horizontalAlignment: edit.horizontalAlignment
                color: Appearance.colors.colShadow
                opacity: 0.6
                layer.enabled: visible; layer.smooth: true
                layer.effect: MultiEffect { blurEnabled: true; blur: 0.5; blurMax: 16 }
            }
            TextEdit {
                id: edit
                x: 4; y: 2
                renderType: Text.QtRendering
                font.hintingPreference: Font.PreferNoHinting
                readOnly: !tc.editing
                selectByMouse: tc.editing
                text: Config.store.desktopCustomTextValue
                font.family: Config.store.desktopCustomTextFont !== "" && Appearance.hasFont(Config.store.desktopCustomTextFont) ? Config.store.desktopCustomTextFont : Appearance.font.family.main
                font.pixelSize: Config.store.desktopCustomTextSize
                font.weight: Font.Bold
                horizontalAlignment: Config.store.desktopCustomTextAlign === "left" ? TextEdit.AlignLeft : Config.store.desktopCustomTextAlign === "right" ? TextEdit.AlignRight : TextEdit.AlignHCenter
                color: tc.col
                Keys.onPressed: (e) => {
                    if (!tc.editing) return
                    if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && (e.modifiers & Qt.ControlModifier)) { Config.store.desktopCustomTextValue = edit.text; tc.editing = false; e.accepted = true }
                    else if (e.key === Qt.Key_Escape) { edit.text = Qt.binding(() => Config.store.desktopCustomTextValue); tc.editing = false; e.accepted = true }
                }
            }
            Rectangle { anchors.fill: parent; visible: tc.editing; color: "transparent"; radius: Appearance.rounding.normal; border.width: 2; border.color: Appearance.colors.colPrimary }
            TapHandler { onDoubleTapped: { tc.editing = true; edit.forceActiveFocus() } }
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.NoButton; enabled: !Config.store.desktopWidgetsLocked
                onWheel: (w) => Config.store.desktopCustomTextSize = Math.max(12, Math.min(400, Config.store.desktopCustomTextSize + (w.angleDelta.y > 0 ? 2 : -2))) }
        }
    }
}

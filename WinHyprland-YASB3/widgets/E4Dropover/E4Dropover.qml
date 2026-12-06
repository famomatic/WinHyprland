// end4 Dropover (DropShelfPanel) 의 YASB 이식본: 파일을 잠깐 올려 두는 선반. GPL-3.0
// 화면 오른쪽 가장자리 가운데의 얇은 손잡이로 파일을 끌어 오면 선반이 열리고, 거기 놓으면 보관된다.
// 선반에서 다른 폴더/앱으로 끌어 놓을 수 있다. 두 번 누르면 열기. 손잡이를 누르면 선반을 열고 닫는다.
// 파일을 옮기거나 복사하지 않고 위치만 기억한다. 주 모니터에만 뜬다.
import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property int width: 300
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0
    readonly property bool barShown: root.Window.window ? root.Window.window.visible : false
    readonly property bool on: primary && Config.store.dropover && barShown

    property var files: { try { return JSON.parse(Config.store.dropoverJson) } catch (e) { return [] } }
    function save(list) { files = list; Config.store.dropoverJson = JSON.stringify(list) }
    function addUrls(urls) {
        const list = files.slice()
        for (const u of urls) { const s = String(u); if (list.indexOf(s) < 0) list.push(s) }
        save(list)
    }
    function nameOf(u) { return decodeURIComponent(String(u).split("/").pop()) }
    function iconOf(u) {
        const e = String(u).split(".").pop().toLowerCase()
        if (["png", "jpg", "jpeg", "gif", "webp", "bmp"].indexOf(e) >= 0) return "image"
        if (["mp3", "flac", "wav", "ogg", "m4a"].indexOf(e) >= 0) return "music_note"
        if (["zip", "7z", "rar"].indexOf(e) >= 0) return "inventory_2"
        if (String(u).indexOf(".") < 0) return "folder"
        return "note_stack"
    }
    property bool open: false
    Connections { target: GlobalStates; function onDropoverRequested() { if (root.primary) root.open = true } }
    readonly property bool hot: open || tabDrop.containsDrag || shelfDrop.containsDrag

    // 손잡이 (늘 떠 있는 얇은 띠)
    Window {
        id: tab
        visible: root.on && !root.hot
        transientParent: null
        title: "end4 Dropover tab"
        color: Qt.rgba(0, 0, 0, 0.004)
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint | Qt.WindowDoesNotAcceptFocus
        width: 8; height: 120
        x: root.Screen.virtualX + root.Screen.width - width
        y: root.Screen.virtualY + Math.round((root.Screen.height - height) / 2)
        Rectangle {
            anchors.right: parent.right; anchors.rightMargin: 2
            anchors.verticalCenter: parent.verticalCenter
            width: tabHover.hovered ? 5 : 3; height: 60; radius: 2
            color: Appearance.colors.colPrimary
            opacity: tabHover.hovered || root.files.length ? 0.8 : 0.3
        }
        HoverHandler { id: tabHover }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.open = true }
        DropArea { id: tabDrop; anchors.fill: parent; onDropped: (d) => { if (d.hasUrls) root.addUrls(d.urls); root.open = true } }
    }

    // 선반
    Window {
        id: shelf
        visible: root.on && root.hot
        transientParent: null
        title: "end4 Dropover"
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint | Qt.WindowDoesNotAcceptFocus
        width: root.settings.width + 16
        height: Math.min(root.Screen.height * 0.7, 120 + Math.max(1, root.files.length) * 48)
        x: root.Screen.virtualX + root.Screen.width - width
        y: root.Screen.virtualY + Math.round((root.Screen.height - height) / 2)

        Rectangle {
            id: panel
            x: 8
            width: root.settings.width
            height: parent.height
            radius: Appearance.rounding.large
            color: shelfDrop.containsDrag ? Appearance.colors.colSecondaryContainer : Appearance.colors.colLayer0Base
            border.width: shelfDrop.containsDrag ? 2 : 1
            border.color: shelfDrop.containsDrag ? Appearance.colors.colPrimary : Appearance.colors.colLayer0Border
            HoverHandler { id: shelfHover; onHoveredChanged: if (!hovered) closeTimer.restart(); else closeTimer.stop() }
            Timer { id: closeTimer; interval: 700; onTriggered: if (!shelfHover.hovered && !shelfDrop.containsDrag) root.open = false }

            Item {
                id: head
                x: 14; y: 10
                width: parent.width - 28; height: 34
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "inventory_2"; fill: 1; iconSize: 20; color: Appearance.colors.colPrimary }
                    StyledText { anchors.verticalCenter: parent.verticalCenter; text: "선반 " + root.files.length; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
                }
                Row {
                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    RippleButton {
                        visible: root.files.length > 0
                        implicitWidth: 30; implicitHeight: 30; buttonRadius: 15
                        colBackgroundHover: Appearance.colors.colLayer1Hover
                        tooltip: "모두 비우기"
                        onClicked: root.save([])
                        MaterialSymbol { anchors.centerIn: parent; text: "delete_sweep"; iconSize: 18; color: Appearance.colors.colOnLayer0 }
                    }
                    RippleButton {
                        implicitWidth: 30; implicitHeight: 30; buttonRadius: 15
                        colBackgroundHover: Appearance.colors.colLayer1Hover
                        onClicked: root.open = false
                        MaterialSymbol { anchors.centerIn: parent; text: "close"; iconSize: 18; color: Appearance.colors.colOnLayer0 }
                    }
                }
            }
            ListView {
                id: list
                x: 8; y: head.y + head.height + 6
                width: parent.width - 16
                height: parent.height - y - 10
                clip: true
                spacing: 4
                model: root.files
                delegate: Rectangle {
                    id: fileRow
                    required property string modelData
                    required property int index
                    width: list.width; height: 44
                    radius: Appearance.rounding.small
                    color: fileMouse.containsMouse ? Appearance.colors.colLayer1Hover : "transparent"
                    // 밖으로 끌어 놓기
                    Drag.active: fileMouse.drag.active
                    Drag.dragType: Drag.Automatic
                    Drag.supportedActions: Qt.CopyAction | Qt.MoveAction | Qt.LinkAction
                    Drag.mimeData: { "text/uri-list": fileRow.modelData }
                    MaterialSymbol { x: 10; anchors.verticalCenter: parent.verticalCenter; text: root.iconOf(fileRow.modelData); iconSize: 22; color: Appearance.colors.colPrimary }
                    StyledText { x: 42; width: parent.width - 84; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideMiddle
                        text: root.nameOf(fileRow.modelData); color: Appearance.colors.colOnLayer0 }
                    MouseArea {
                        id: fileMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        drag.target: dragDummy
                        cursorShape: Qt.OpenHandCursor
                        onDoubleClicked: Qt.openUrlExternally(fileRow.modelData)
                    }
                    Item { id: dragDummy }
                    RippleButton {
                        anchors.right: parent.right; anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        implicitWidth: 28; implicitHeight: 28; buttonRadius: 14
                        colBackgroundHover: Appearance.colors.colLayer2Hover
                        tooltip: "선반에서 빼기"
                        onClicked: root.save(root.files.filter((x, i) => i !== fileRow.index))
                        MaterialSymbol { anchors.centerIn: parent; text: "close"; iconSize: 16; color: Appearance.colors.colOnLayer0 }
                    }
                }
                StyledText {
                    anchors.centerIn: parent
                    visible: root.files.length === 0
                    text: "여기에 파일을 끌어 놓으세요"
                    color: Appearance.colors.colSubtext
                }
            }
            DropArea {
                id: shelfDrop
                anchors.fill: parent
                onDropped: (d) => { if (d.hasUrls) root.addUrls(d.urls) }
            }
        }
    }
}

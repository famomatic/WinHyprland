// end4 NotificationGroup: 앱별로 묶인 알림 카드. 접으면 최신 1개만, 펼치면 전부. GPL-3.0
// items: 같은 앱의 알림 배열 (최신순). center: NotificationCenter 서비스
import QtQuick
import QtQuick.Effects

Rectangle {
    id: root
    required property var items
    required property var center
    property bool expanded: false
    readonly property var head: items.length > 0 ? items[0] : ({})
    readonly property var shownItems: expanded ? items : items.slice(0, 1)

    function relTime(ms) {
        const d = (Date.now() - ms) / 1000
        if (d < 60) return "방금"
        if (d < 3600) return Math.floor(d / 60) + "분 전"
        if (d < 86400) return Math.floor(d / 3600) + "시간 전"
        return Qt.formatDateTime(new Date(ms), "M월 d일")
    }

    implicitHeight: col.implicitHeight + 20
    radius: Appearance.rounding.normal
    color: Appearance.colors.colLayer2
    clip: true
    Behavior on implicitHeight { NumberAnimation { duration: Appearance.animation.elementResize.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementResize.bezierCurve } }

    // 앱 아이콘
    Rectangle {
        id: appIcon
        x: 10; y: 10
        width: 38; height: 38; radius: 19
        color: Appearance.colors.colSecondaryContainer
        Image {
            id: iconImg
            anchors.centerIn: parent
            width: 24; height: 24
            sourceSize: Qt.size(48, 48)
            source: root.head.logo || root.head.icon || ""
            visible: false
            fillMode: Image.PreserveAspectFit
        }
        MultiEffect {
            anchors.fill: iconImg
            source: iconImg
            visible: iconImg.status === Image.Ready
            maskEnabled: root.head.logoCircle === true
            maskSource: circleMask
        }
        Item {
            id: circleMask
            width: 24; height: 24; visible: false; layer.enabled: true
            Rectangle { anchors.fill: parent; radius: 12 }
        }
        MaterialSymbol {
            anchors.centerIn: parent
            visible: iconImg.status !== Image.Ready
            text: "notifications"
            fill: 1
            iconSize: 20
            color: Appearance.colors.colOnSecondaryContainer
        }
    }

    Column {
        id: col
        x: appIcon.x + appIcon.width + 10
        y: 10
        width: root.width - x - 10
        spacing: 6

        // 머리줄: 앱 이름 · 시간 · 개수 · 펼치기 · 모두 지우기
        Item {
            width: parent.width
            height: 22
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                StyledText {
                    text: root.head.appName || "알림"
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, col.width - 140)
                }
                StyledText {
                    text: "• " + root.relTime(root.head.time || Date.now())
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                }
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                RippleButton {
                    visible: root.items.length > 1
                    implicitHeight: 22
                    implicitWidth: cnt.implicitWidth + 30
                    buttonRadius: 11
                    colBackground: Appearance.colors.colLayer3
                    colBackgroundHover: Appearance.colors.colLayer3Hover
                    onClicked: root.expanded = !root.expanded
                    Row {
                        anchors.centerIn: parent
                        spacing: 0
                        StyledText { id: cnt; anchors.verticalCenter: parent.verticalCenter; text: root.items.length; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colOnLayer2 }
                        MaterialSymbol {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "expand_more"; iconSize: 18; color: Appearance.colors.colOnLayer2
                            rotation: root.expanded ? 180 : 0
                            Behavior on rotation { NumberAnimation { duration: 200 } }
                        }
                    }
                }
                RippleButton {
                    implicitWidth: 22; implicitHeight: 22
                    buttonRadius: 11
                    colBackgroundHover: Appearance.colors.colLayer3Hover
                    tooltip: "이 앱 알림 지우기"
                    onClicked: {
                        if (root.head.appId) root.center.clearApp(root.head.appId)
                        else for (const n of root.items) root.center.dismiss(n.id)
                    }
                    MaterialSymbol { anchors.centerIn: parent; text: "close"; iconSize: 16; color: Appearance.colors.colOnLayer2 }
                }
            }
        }

        // 알림들
        Repeater {
            model: root.shownItems
            delegate: Rectangle {
                id: item
                required property var modelData
                required property int index
                width: col.width
                height: itemCol.implicitHeight + (root.expanded && root.items.length > 1 ? 12 : 0)
                radius: Appearance.rounding.small
                color: root.expanded && root.items.length > 1 ? (ma.containsMouse ? Appearance.colors.colLayer3Hover : Appearance.colors.colLayer3) : "transparent"

                Column {
                    id: itemCol
                    x: root.expanded && root.items.length > 1 ? 8 : 0
                    y: root.expanded && root.items.length > 1 ? 6 : 0
                    width: parent.width - x * 2
                    spacing: 2
                    StyledText {
                        width: parent.width
                        visible: text !== ""
                        text: item.modelData.title || ""
                        font.pixelSize: Appearance.font.pixelSize.small
                        font.weight: Font.DemiBold
                        color: Appearance.colors.colOnLayer2
                        elide: Text.ElideRight
                    }
                    StyledText {
                        width: parent.width
                        visible: text !== ""
                        text: item.modelData.body || ""
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colOnSurfaceVariant
                        wrapMode: Text.Wrap
                        maximumLineCount: root.expanded ? 6 : 3
                        elide: Text.ElideRight
                    }
                    Image {
                        visible: status === Image.Ready
                        width: Math.min(parent.width, 260)
                        height: visible ? Math.min(140, width * implicitHeight / Math.max(1, implicitWidth)) : 0
                        fillMode: Image.PreserveAspectCrop
                        source: item.modelData.image || item.modelData.hero || ""
                        asynchronous: true
                    }
                }
                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onClicked: (e) => {
                        if (e.button === Qt.MiddleButton) root.center.dismiss(item.modelData.id)
                        else root.center.activate(item.modelData.id)
                    }
                }
            }
        }
    }
}

// end4 NotificationPopup 의 YASB 이식본: 새 알림을 화면 오른쪽 위(바 아래)에 카드로 띄운다. GPL-3.0
//   - 아래쪽 막대가 줄어들다 다 되면 사라진다 (마우스를 올리면 멈춤)
//   - 누르면 그 앱이 열리고, X 는 팝업만 닫는다 (사이드바 알림 목록에는 남음)
//   - 포커스를 가져가지 않는다. 바가 숨어 있으면(전체 화면 게임) 띄우지 않는다
//   - 사이드바 알림 칸의 종 버튼(팝업 끄기)을 켜면 띄우지 않는다
// config.yaml 바의 hidden 자리에 넣는다 (예전 Toasts 대신). 주 모니터에서만 뜬다.
import QtQuick
import QtQuick.Effects
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property int width: Appearance.sizes.notificationPopupWidth
        property int maxVisible: 4
        property int gap: 8
        // true 면 Windows 방해 금지가 켜져 있을 때도 띄우지 않는다
        // (Windows 배너를 방해 금지로 끄고 end4 팝업만 보는 경우 false 로 둔다)
        property bool respectWindowsDnd: false
        property bool playSound: false
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0
    readonly property bool barShown: root.Window.window ? root.Window.window.visible : false

    NotificationCenter {
        id: center
        onNotificationsChanged: root.check()
    }

    property var known: ({})
    property bool primed: false
    ListModel { id: popModel }

    Component.onCompleted: {
        const k = {}
        for (const n of center.notifications) k[n.id] = true
        known = k
        primed = true
    }

    function check() {
        if (!primed) return
        const k = known
        const fresh = []
        for (const n of center.notifications) {
            if (k[n.id]) continue
            k[n.id] = true
            if (Date.now() - n.time > 60000) continue
            fresh.push(n)
        }
        known = k
        if (!primary || !barShown || fresh.length === 0) return
        if (Config.store.notificationsSilent) return
        if (settings.respectWindowsDnd && center.doNotDisturb) return
        for (const n of fresh.reverse()) {
            popModel.insert(0, {
                nid: n.id,
                appName: n.appName || "",
                title: n.title || "",
                body: n.body || "",
                icon: String(n.logo || n.icon || ""),
                round: !!n.logoCircle,
                picture: String(n.image || n.hero || "")
            })
        }
        while (popModel.count > settings.maxVisible) popModel.remove(popModel.count - 1)
        if (settings.playSound) Notifier.playSound()
        place()
        panel.visible = true
    }
    function removeId(id) {
        for (let i = 0; i < popModel.count; i++) {
            if (popModel.get(i).nid === id) { popModel.remove(i); break }
        }
        if (popModel.count === 0) panel.visible = false
    }
    function place() {
        const s = root.Screen
        panel.x = Math.round(s.virtualX + s.width - panel.width - settings.gap)
        panel.y = Math.round(root.bar.mapToGlobal(0, root.bar.height).y + settings.gap)
    }

    // 창 구조는 예전 Toasts 와 같다 (Column + Repeater). ListView 로 만든 판은 일부 환경에서 YASB 시작을 멈추게 했다.
    Window {
        id: panel
        visible: false
        transientParent: null
        title: "end4 Notifications"
        width: root.settings.width + 20
        height: Math.max(1, stack.implicitHeight)
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
            | Qt.WindowDoesNotAcceptFocus

        Column {
            id: stack
            x: 10
            width: root.settings.width
            spacing: 8

            Repeater {
                model: popModel

                delegate: Item {
                    id: toast
                    required property int nid
                    required property string appName
                    required property string title
                    required property string body
                    required property string icon
                    required property bool round
                    required property string picture

                    width: stack.width
                    height: card.height
                    // 1 = 오른쪽 밖, 0 = 제자리
                    property real slide: 1
                    property bool leaving: false
                    Component.onCompleted: slideIn.start()

                    NumberAnimation {
                        id: slideIn
                        target: toast; property: "slide"; from: 1; to: 0
                        duration: Appearance.animation.elementMoveEnter.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve
                    }
                    NumberAnimation {
                        id: slideOut
                        target: toast; property: "slide"; to: 1
                        duration: Appearance.animation.elementMoveExit.duration
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Appearance.animation.elementMoveExit.bezierCurve
                        onFinished: root.removeId(toast.nid)
                    }
                    function dismiss() {
                        if (leaving) return
                        leaving = true
                        slideIn.stop()
                        slideOut.start()
                    }

                    Timer {
                        interval: Config.store.notificationTimeout
                        running: !hover.hovered && !toast.leaving
                        onTriggered: toast.dismiss()
                    }
                    HoverHandler { id: hover }

                    Rectangle {
                        id: card
                        x: toast.slide * root.settings.width * 0.5
                        opacity: 1 - toast.slide
                        width: parent.width
                        height: content.implicitHeight + 26
                        radius: Appearance.rounding.normal
                        color: Appearance.colors.colLayer0Base
                        border.width: 1
                        border.color: ColorUtils.transparentize(Appearance.colors.colLayer0Border, 0.3)

                        // 누르면 앱 열기
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            onClicked: (e) => {
                                if (e.button === Qt.LeftButton) center.activate(toast.nid)
                                toast.dismiss()
                            }
                        }

                        Column {
                            id: content
                            x: 12; y: 12
                            width: parent.width - 24
                            spacing: 6

                            Item {
                                width: parent.width
                                height: 38

                                // 앱 아이콘 (오른쪽 사이드바 알림과 같은 방식: 둥근 바탕 위에 아이콘, 원형 로고면 동그랗게 자른다)
                                Rectangle {
                                    id: pic
                                    width: 38; height: 38; radius: 19
                                    color: Appearance.colors.colSecondaryContainer
                                    Image {
                                        id: iconImg
                                        anchors.centerIn: parent
                                        width: toast.round ? 38 : 24; height: width
                                        sourceSize: Qt.size(76, 76)
                                        source: toast.icon
                                        visible: false
                                        fillMode: toast.round ? Image.PreserveAspectCrop : Image.PreserveAspectFit
                                        asynchronous: true
                                    }
                                    MultiEffect {
                                        anchors.fill: iconImg
                                        source: iconImg
                                        visible: iconImg.status === Image.Ready
                                        maskEnabled: toast.round
                                        maskSource: picMask
                                        maskThresholdMin: 0.5
                                        maskSpreadAtMin: 1
                                    }
                                    Item {
                                        id: picMask
                                        anchors.fill: iconImg
                                        visible: false
                                        layer.enabled: true
                                        Rectangle { anchors.fill: parent; radius: width / 2 }
                                    }
                                    MaterialSymbol {
                                        anchors.centerIn: parent
                                        visible: iconImg.status !== Image.Ready
                                        text: "notifications"; fill: 1; iconSize: 20
                                        color: Appearance.colors.colOnSecondaryContainer
                                    }
                                }

                                Column {
                                    x: pic.width + 10
                                    width: parent.width - x - 34
                                    anchors.verticalCenter: parent.verticalCenter
                                    StyledText {
                                        width: parent.width; elide: Text.ElideRight
                                        text: toast.title !== "" ? toast.title : toast.appName
                                        font.pixelSize: Appearance.font.pixelSize.small
                                        font.weight: Font.DemiBold
                                        color: Appearance.colors.colOnLayer0
                                    }
                                    StyledText {
                                        width: parent.width; elide: Text.ElideRight
                                        text: (toast.appName || "알림") + " \u2022 방금"
                                        font.pixelSize: Appearance.font.pixelSize.smaller
                                        color: Appearance.colors.colSubtext
                                    }
                                }

                                // 닫기
                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    width: 28; height: 28; radius: 14
                                    color: closeArea.containsMouse ? Appearance.colors.colLayer1Hover : "transparent"
                                    MaterialSymbol { anchors.centerIn: parent; text: "close"; iconSize: 18; color: Appearance.colors.colOnLayer0 }
                                    MouseArea {
                                        id: closeArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: toast.dismiss()
                                    }
                                }
                            }
                            StyledText {
                                width: parent.width
                                visible: text !== ""
                                text: toast.body
                                wrapMode: Text.Wrap
                                maximumLineCount: 4
                                elide: Text.ElideRight
                                font.pixelSize: Appearance.font.pixelSize.smaller + 1
                                color: Appearance.colors.colOnSurfaceVariant
                            }
                            Image {
                                visible: toast.picture !== "" && status === Image.Ready
                                width: parent.width
                                height: visible ? Math.min(180, width * implicitHeight / Math.max(1, implicitWidth)) : 0
                                fillMode: Image.PreserveAspectCrop
                                source: toast.picture
                                asynchronous: true
                            }
                        }

                        // 남은 시간 막대 (마우스를 올리면 멈췄다가 처음부터)
                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 5
                            x: 12
                            height: 3; radius: 1.5
                            color: Appearance.colors.colPrimary
                            opacity: 0.8
                            width: card.width - 24
                            NumberAnimation on width {
                                from: card.width - 24
                                to: 0
                                duration: Config.store.notificationTimeout
                                running: !hover.hovered && !toast.leaving
                            }
                        }
                    }
                }
            }
        }
    }
}

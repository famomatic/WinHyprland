// %USERPROFILE%\.config\yasb\widgets\Toasts\Toasts.qml
// WinHyprland - Hyprland(swaync/mako) 스타일 알림 팝업 (YASB 3 위젯)
//
// Windows 알림 센터에 새 알림이 들어오면 화면 오른쪽 위에 둥근 반투명 카드로 띄운다.
//   - 몇 초 뒤 자동으로 사라진다 (마우스를 올리면 멈춤)
//   - 누르면 그 앱이 열리고, X는 팝업만 닫는다 (알림 센터에는 남음)
//   - 포커스를 빼앗지 않아서 게임이나 입력 중인 창을 방해하지 않는다
//   - 바가 숨어 있을 때(전체 화면 게임)는 띄우지 않는다
//
// config.yaml에서 바의 "hidden" 자리에 넣는다. 주 모니터(화면 왼쪽 위가 0,0인 모니터)에서만 뜬다.
//
// Windows 기본 알림과 겹쳐서 두 번 보이지 않게 하려면 가이드 문서 5-B절 "알림 팝업" 을 본다.

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes

Item {
    id: root

    component Settings: QtObject {
        required property Theme theme

        // 팝업이 떠 있는 시간 (밀리초)
        property int timeout: 6000
        // 한 번에 보이는 최대 개수
        property int maxVisible: 3
        // true: Windows 방해 금지가 켜져 있으면 팝업도 띄우지 않는다
        // false: 방해 금지와 상관없이 띄운다 (Windows 배너는 방해 금지로 끄고, 이 팝업만 보고 싶을 때)
        property bool respectDoNotDisturb: false
        // 새 알림이 오면 소리
        property bool playSound: false

        // 전체 크기 배율 (1 = 기본, 1.5 = 1.5배)
        property real size: 1.5
        property int width: Math.round(360 * size)
        property int marginRight: 12
        // 화면 위에서 떨어진 거리 (바 높이 + 여백)
        property int marginTop: 58

        property color color: Qt.alpha("#1e1e2e", 0.88)
        property color borderColor: Qt.alpha("#cba6f7", 0.45)
        property real radius: Math.round(16 * size)
        property color textColor: theme.colors.text
        property color subTextColor: theme.colors.textSecondary
        property color accent: theme.colors.accent
        property string textFamily: theme.popup.font.family
        property string iconFamily: theme.popup.iconFont.family
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }

    // 주 모니터의 바에서만 동작
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0
    // 바가 숨어 있으면(전체 화면) 띄우지 않음
    readonly property bool barShown: root.Window.window ? root.Window.window.visible : false

    implicitWidth: 0
    implicitHeight: 0

    NotificationCenter {
        id: center
        onNotificationsChanged: root.check()
    }

    // 이미 본 알림 id
    property var known: ({})
    property bool primed: false
    // 지금 떠 있는 팝업들
    ListModel { id: toastModel }

    Component.onCompleted: {
        // 시작할 때 이미 있던 알림은 띄우지 않는다
        const k = {}
        for (const n of center.notifications) k[n.id] = true
        known = k
        primed = true
    }
    Component.onDestruction: panel.hide()

    function check() {
        if (!primed) return
        const k = known
        const fresh = []
        for (const n of center.notifications) {
            if (k[n.id]) continue
            k[n.id] = true
            // 1분보다 오래된 알림은 새 알림으로 보지 않는다
            if (Date.now() - n.time > 60000) continue
            fresh.push(n)
        }
        known = k
        if (!primary || !barShown) return
        if (settings.respectDoNotDisturb && center.doNotDisturb) return
        if (fresh.length === 0) return

        for (const n of fresh.reverse()) {
            toastModel.insert(0, {
                nid: n.id,
                appName: n.appName || "",
                title: n.title || "",
                body: n.body || "",
                picture: String(n.hero || n.image || n.logo || n.icon || ""),
                round: !!n.logoCircle,
                photo: !!(n.hero || n.image)
            })
        }
        while (toastModel.count > settings.maxVisible)
            toastModel.remove(toastModel.count - 1)
        if (settings.playSound) Notifier.playSound()
        place()
        panel.show()
    }

    function remove(id: int) {
        for (let i = 0; i < toastModel.count; i++) {
            if (toastModel.get(i).nid === id) {
                toastModel.remove(i)
                break
            }
        }
        if (toastModel.count === 0) panel.hide()
    }

    function place() {
        const s = root.Screen
        panel.x = Math.round(s.virtualX + s.width - panel.width - settings.marginRight)
        panel.y = Math.round(s.virtualY + settings.marginTop)
    }

    // YASB의 작업 표시줄 미리보기 창과 같은 방식의 창:
    // 바 창에 묶이지 않고(transientParent: null), 테두리·그림자·포커스 없이 항상 위에 뜬다.
    Window {
        id: panel

        visible: false
        transientParent: null
        title: "YASB Toasts"
        width: root.settings.width
        height: Math.max(1, stack.implicitHeight)
        color: "transparent"
        // 포커스를 가져가지 않는 떠 있는 창
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
            | Qt.WindowDoesNotAcceptFocus

        Column {
            id: stack
            width: parent.width
            spacing: 8

            Repeater {
                model: toastModel

                delegate: Item {
                    id: toast
                    required property int nid
                    required property string appName
                    required property string title
                    required property string body
                    required property string picture
                    required property bool round
                    required property bool photo

                    width: stack.width
                    height: card.height
                    property real slide: 1

                    Component.onCompleted: slideIn.start()

                    NumberAnimation {
                        id: slideIn
                        target: toast
                        property: "slide"
                        from: 1
                        to: 0
                        duration: 260
                        easing.type: Easing.OutCubic
                    }

                    Timer {
                        interval: root.settings.timeout
                        running: !hover.hovered
                        onTriggered: root.remove(toast.nid)
                    }

                    HoverHandler { id: hover }

                    Rectangle {
                        id: card
                        x: toast.slide * 60
                        opacity: 1 - toast.slide
                        width: parent.width
                        height: Math.max(Math.round(76 * root.settings.size), textCol.implicitHeight + Math.round(24 * root.settings.size))
                        radius: root.settings.radius
                        color: root.settings.color
                        border.width: 1
                        border.color: hover.hovered ? root.settings.accent : root.settings.borderColor

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                center.activate(toast.nid)
                                root.remove(toast.nid)
                            }
                        }

                        // 그림
                        Item {
                            id: pic
                            x: Math.round(12 * root.settings.size)
                            y: Math.round(12 * root.settings.size)
                            width: Math.round(52 * root.settings.size)
                            height: Math.round(52 * root.settings.size)
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                maskEnabled: true
                                maskSource: picMask
                                maskThresholdMin: 0.5
                                maskSpreadAtMin: 1
                            }
                            Rectangle {
                                anchors.fill: parent
                                color: Qt.alpha("#cdd6f4", 0.08)
                            }
                            Image {
                                anchors.fill: parent
                                anchors.margins: toast.photo ? 0 : Math.round(9 * root.settings.size)
                                source: toast.picture
                                sourceSize: Qt.size(160, 160)
                                fillMode: toast.photo ? Image.PreserveAspectCrop : Image.PreserveAspectFit
                                asynchronous: true
                            }
                        }
                        Rectangle {
                            id: picMask
                            x: pic.x
                            y: pic.y
                            width: pic.width
                            height: pic.height
                            radius: toast.round ? width / 2 : Math.round(12 * root.settings.size)
                            visible: false
                            layer.enabled: true
                        }

                        ColumnLayout {
                            id: textCol
                            x: pic.x + pic.width + Math.round(12 * root.settings.size)
                            y: Math.round(12 * root.settings.size)
                            width: card.width - x - Math.round(40 * root.settings.size)
                            spacing: Math.round(2 * root.settings.size)

                            Text {
                                Layout.fillWidth: true
                                text: toast.appName || "알림"
                                elide: Text.ElideRight
                                color: root.settings.accent
                                font.family: root.settings.textFamily
                                font.pixelSize: Math.round(11 * root.settings.size)
                                font.weight: Font.DemiBold
                            }
                            Text {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: toast.title
                                elide: Text.ElideRight
                                color: root.settings.textColor
                                font.family: root.settings.textFamily
                                font.pixelSize: Math.round(14 * root.settings.size)
                                font.weight: Font.Bold
                            }
                            Text {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: toast.body
                                wrapMode: Text.Wrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                                color: root.settings.subTextColor
                                font.family: root.settings.textFamily
                                font.pixelSize: Math.round(12 * root.settings.size)
                            }
                        }

                        // 닫기
                        Rectangle {
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.margins: Math.round(8 * root.settings.size)
                            width: Math.round(24 * root.settings.size)
                            height: width
                            radius: width / 2
                            color: closeArea.containsMouse ? Qt.alpha("#cdd6f4", 0.14) : "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: "\ue711"
                                color: root.settings.subTextColor
                                font.family: root.settings.iconFamily
                                font.pixelSize: Math.round(10 * root.settings.size)
                            }
                            MouseArea {
                                id: closeArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.remove(toast.nid)
                            }
                        }

                        // 남은 시간 막대
                        Rectangle {
                            id: timeBar
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            anchors.margins: 1
                            anchors.leftMargin: root.settings.radius
                            height: 3
                            radius: 1.5
                            color: Qt.alpha(root.settings.accent, 0.7)
                            width: (card.width - root.settings.radius * 2)
                            NumberAnimation on width {
                                from: card.width - root.settings.radius * 2
                                to: 0
                                duration: root.settings.timeout
                                running: !hover.hovered
                            }
                        }
                    }
                }
            }
        }
    }
}

// %USERPROFILE%\.config\yasb\widgets\ControlCenter\ControlCenter.qml
// WinHyprland - 제어 센터 (YASB 3 위젯)
//
// 바에는 아이콘 하나, 누르면 패널이 열린다:
//   1. 사용자 카드: 사진, 이름, 가동 시간, 잠금 / 설정 / 전원 버튼
//   2. 슬라이더: 볼륨, 마이크, (지원하는 모니터면) 밝기
//   3. 빠른 토글: 방해 금지, 소리 끄기, 마이크 끄기, 다크 모드
//   4. 원형 게이지: CPU, RAM, GPU, VRAM
//   5. 지금 재생 중인 음악
//
// 단축키로 열려면 settings의 hotkey에 "win+alt+c" 같은 값을 넣는다.

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Shapes
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes

Item {
    id: root

    component Settings: QtObject {
        required property Theme theme

        // 팝업 전체 크기 배율 (1 = 기본)
        property real zoom: 1.2

        // 바의 아이콘 (Segoe Fluent Icons)
        property string icon: "\ue713"
        property int iconSize: theme.bar.iconFont.pixelSize
        property color iconColor: theme.colors.text
        // 패널을 여는 단축키, 예: "win+alt+c". 비우면 없음
        property string hotkey: ""

        property int popupWidth: 400
        property color popupColor: theme.popup.background
        property color popupBorderColor: theme.popup.border
        property real popupRadius: theme.popup.radius
        property real popupGap: theme.popup.gap
        property int openDuration: theme.popup.openDuration
        property int closeDuration: theme.popup.closeDuration

        property color cardColor: Qt.alpha("#45475a", 0.28)
        property color cardBorderColor: Qt.alpha("#cdd6f4", 0.06)
        property real cardRadius: 14
        property color textColor: theme.colors.text
        property color subTextColor: theme.colors.textSecondary
        property color accent: theme.colors.accent
        property color accentText: theme.colors.textOnAccent
        property color hoverColor: theme.colors.hover

        // 게이지 색
        property color cpuColor: "#89b4fa"
        property color ramColor: "#f9e2af"
        property color gpuColor: "#a6e3a1"
        property color vramColor: "#f5c2e7"

        property string textFamily: theme.popup.font.family
        property string iconFamily: theme.popup.iconFont.family
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }
    readonly property real k: settings.zoom
    readonly property string edge: bar.edge

    // ---------------------------------------------------------------- 데이터

    AudioOutput { id: speaker }
    AudioInput { id: mic }
    DoNotDisturb { id: dnd }
    WindowsTheme { id: winTheme }
    PowerSession { id: session }
    NowPlaying {
        id: player
        positionInterval: popup.visible ? 1000 : 5000
    }
    // 팝업이 닫혀 있는 동안은 드물게만 읽는다
    CpuMonitor { id: cpu; updateInterval: popup.visible ? 2000 : 15000 }
    MemoryMonitor { id: memory; updateInterval: popup.visible ? 3000 : 15000 }
    GpuMonitor { id: gpu; updateInterval: popup.visible ? 2000 : 15000 }
    DisplayBrightness {
        id: brightness
        window: root.Window.window
    }

    Hotkey {
        keys: root.settings.hotkey
        onActivated: root.togglePopup()
    }

    // ---------------------------------------------------------------- 도우미 함수

    function uptimeText(seconds: int): string {
        const d = Math.floor(seconds / 86400)
        const h = Math.floor(seconds % 86400 / 3600)
        const m = Math.floor(seconds % 3600 / 60)
        if (d > 0) return `${d}일 ${h}시간`
        if (h > 0) return `${h}시간 ${m}분`
        return `${m}분`
    }

    function clock(seconds: real): string {
        if (!(seconds > 0)) return "0:00"
        const s = Math.floor(seconds)
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`
    }

    function placePopup() {
        const start = mapToGlobal(0, 0)
        let px = start.x + width - popup.width
        let py = edge === "bottom" ? start.y - popup.height - settings.popupGap : start.y + height + settings.popupGap
        const screen = root.Screen
        px = Math.max(screen.virtualX + 8, Math.min(px, screen.virtualX + screen.width - popup.width - 8))
        py = Math.max(screen.virtualY + 8, Math.min(py, screen.virtualY + screen.desktopAvailableHeight - popup.height - 8))
        popup.x = Math.round(px)
        popup.y = Math.round(py)
    }

    function togglePopup() {
        if (popup.visible) {
            popup.close()
            return
        }
        powerRow.visible = false
        session.refresh()
        placePopup()
        popup.open()
    }

    implicitWidth: settings.iconSize + 6
    implicitHeight: settings.iconSize + 6

    Component.onDestruction: popup.hide()

    // ---------------------------------------------------------------- 바의 아이콘

    Text {
        anchors.centerIn: parent
        text: root.settings.icon
        color: popup.visible ? root.settings.accent : root.settings.iconColor
        font.family: root.theme.bar.iconFont.family
        font.pixelSize: root.settings.iconSize
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.togglePopup()
    }

    // ---------------------------------------------------------------- 작은 부품들

    // 둥근 아이콘 버튼
    component CircleButton: Item {
        id: rb
        property string glyph
        property bool checked: false
        property int size: Math.round(36 * root.k)
        property string tip
        signal clicked

        implicitWidth: size
        implicitHeight: size
        ToolTip.visible: rbArea.containsMouse && tip !== ""
        ToolTip.delay: 500
        ToolTip.text: tip

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: rb.checked ? root.settings.accent
                : rbArea.containsMouse ? Qt.alpha("#cdd6f4", 0.14) : Qt.alpha("#cdd6f4", 0.07)
            Behavior on color { ColorAnimation { duration: 150 } }
        }
        Text {
            anchors.centerIn: parent
            text: rb.glyph
            color: rb.checked ? root.settings.accentText : root.settings.textColor
            font.family: root.settings.iconFamily
            font.pixelSize: Math.round(rb.size * 0.42)
        }
        MouseArea {
            id: rbArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: rb.clicked()
        }
    }

    // 큰 원형 토글 + 이름
    component Toggle: ColumnLayout {
        id: tg
        property string glyph
        property string label
        property bool checked: false
        signal clicked
        spacing: Math.round(6 * root.k)

        CircleButton {
            Layout.alignment: Qt.AlignHCenter
            size: Math.round(52 * root.k)
            glyph: tg.glyph
            checked: tg.checked
            onClicked: tg.clicked()
        }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: tg.label
            color: tg.checked ? root.settings.textColor : root.settings.subTextColor
            font.family: root.settings.textFamily
            font.pixelSize: Math.round(11 * root.k)
        }
    }

    // 슬라이더 한 줄: [아이콘 버튼] ----●---- 숫자
    component SliderRow: RowLayout {
        id: sr
        property string glyph
        property int value: 0
        property bool muted: false
        property bool active: true
        signal moved(int value)
        signal iconClicked
        spacing: Math.round(8 * root.k)
        visible: active

        CircleButton {
            size: Math.round(32 * root.k)
            glyph: sr.glyph
            checked: !sr.muted
            onClicked: sr.iconClicked()
        }
        // 직접 그린 슬라이더: 막대가 칸을 끝까지 채운다
        Item {
            id: track
            Layout.fillWidth: true
            implicitHeight: Math.round(20 * root.k)
            opacity: sr.muted ? 0.45 : 1
            property real shown: drag.pressed ? drag.dragValue : sr.value

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: Math.round(6 * root.k)
                radius: Math.round(3 * root.k)
                color: Qt.alpha("#cdd6f4", 0.15)
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(height, parent.width * track.shown / 100)
                height: Math.round(6 * root.k)
                radius: Math.round(3 * root.k)
                color: root.settings.accent
            }
            Rectangle {
                width: Math.round(14 * root.k)
                height: Math.round(14 * root.k)
                radius: Math.round(7 * root.k)
                anchors.verticalCenter: parent.verticalCenter
                x: Math.max(0, Math.min(parent.width - width, parent.width * track.shown / 100 - width / 2))
                color: "#cdd6f4"
                border.width: 2
                border.color: root.settings.accent
                scale: drag.pressed || drag.containsMouse ? 1.15 : 1
                Behavior on scale { NumberAnimation { duration: 120 } }
            }
            MouseArea {
                id: drag
                property real dragValue: 0
                anchors.fill: parent
                anchors.topMargin: -4
                anchors.bottomMargin: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                function valueAt(px: real): int {
                    return Math.round(Math.max(0, Math.min(100, px / width * 100)))
                }
                onPressed: mouse => { dragValue = valueAt(mouse.x); sr.moved(dragValue) }
                onPositionChanged: mouse => { if (pressed) { dragValue = valueAt(mouse.x); sr.moved(dragValue) } }
                onWheel: wheel => sr.moved(Math.max(0, Math.min(100, sr.value + (wheel.angleDelta.y > 0 ? 2 : -2))))
            }
        }
        Text {
            Layout.preferredWidth: Math.round(26 * root.k)
            horizontalAlignment: Text.AlignRight
            text: sr.value
            color: root.settings.subTextColor
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: Math.round(12 * root.k)
        }
    }

    // 원형 게이지
    component Ring: Item {
        id: ring
        property real value: 0
        property color ringColor: root.settings.accent
        property string caption
        readonly property real clamped: Math.max(0, Math.min(100, value))

        implicitWidth: Math.round(72 * root.k)
        implicitHeight: Math.round(86 * root.k)

        Item {
            id: dial
            width: Math.round(68 * root.k)
            height: Math.round(68 * root.k)
            anchors.horizontalCenter: parent.horizontalCenter

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: Qt.alpha(ring.ringColor, 0.16)
                    strokeWidth: Math.round(7 * root.k)
                    capStyle: ShapePath.RoundCap
                    PathAngleArc {
                        centerX: dial.width / 2
                        centerY: dial.height / 2
                        radiusX: dial.width / 2 - 5
                        radiusY: dial.height / 2 - 5
                        startAngle: 0
                        sweepAngle: 360
                    }
                }
                ShapePath {
                    fillColor: "transparent"
                    strokeColor: ring.ringColor
                    strokeWidth: Math.round(7 * root.k)
                    capStyle: ShapePath.RoundCap
                    PathAngleArc {
                        centerX: dial.width / 2
                        centerY: dial.height / 2
                        radiusX: dial.width / 2 - 5
                        radiusY: dial.height / 2 - 5
                        startAngle: -90
                        sweepAngle: 360 * ring.clamped / 100
                    }
                }
            }
            Text {
                anchors.centerIn: parent
                text: `${Math.round(ring.clamped)}%`
                color: root.settings.textColor
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: Math.round(13 * root.k)
                font.weight: Font.Bold
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            text: ring.caption
            color: root.settings.subTextColor
            font.family: root.settings.textFamily
            font.pixelSize: Math.round(11 * root.k)
        }
    }

    // 카드 (반투명 둥근 상자)
    component Card: Rectangle {
        Layout.fillWidth: true
        radius: Math.round(root.settings.cardRadius * root.k)
        color: root.settings.cardColor
        border.width: 1
        border.color: root.settings.cardBorderColor
    }

    // ---------------------------------------------------------------- 패널

    BackdropPopup {
        id: popup
        property real reveal: 0

        title: "Control Center"
        width: Math.round(root.settings.popupWidth * root.k)
        height: content.implicitHeight + Math.round(28 * root.k)
        anchor: root
        theme: root.theme
        font.family: root.settings.textFamily
        font.pixelSize: Math.round(13 * root.k)
        backdropItem: surface
        enter: NumberAnimation { target: popup; property: "reveal"; to: 1; duration: root.settings.openDuration; easing.type: Easing.OutCubic }
        exit: NumberAnimation { target: popup; property: "reveal"; to: 0; duration: root.settings.closeDuration; easing.type: Easing.InCubic }
        onVisibleChanged: { if (!visible) reveal = 0 }
        onHeightChanged: { if (visible) root.placePopup() }

        Rectangle {
            id: surface
            anchors.fill: parent
            radius: root.settings.popupRadius
            color: root.settings.popupColor
            border.width: 1
            border.color: root.settings.popupBorderColor
            opacity: popup.reveal
            scale: 0.94 + popup.reveal * 0.06
            transformOrigin: root.edge === "bottom" ? Item.BottomRight : Item.TopRight

            ColumnLayout {
                id: content
                x: Math.round(14 * root.k)
                y: Math.round(14 * root.k)
                width: parent.width - Math.round(28 * root.k)
                spacing: Math.round(12 * root.k)

                // ---------------- 1. 사용자 카드
                Card {
                    implicitHeight: userCol.implicitHeight + Math.round(24 * root.k)

                    ColumnLayout {
                        id: userCol
                        x: Math.round(12 * root.k)
                        y: Math.round(12 * root.k)
                        width: parent.width - Math.round(24 * root.k)
                        spacing: Math.round(10 * root.k)

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Math.round(12 * root.k)

                            // 동그란 프로필 사진
                            Item {
                                Layout.preferredWidth: Math.round(52 * root.k)
                                Layout.preferredHeight: Math.round(52 * root.k)

                                Rectangle {
                                    anchors.fill: parent
                                    radius: width / 2
                                    color: Qt.alpha(root.settings.accent, 0.25)
                                    visible: avatar.status !== Image.Ready
                                }
                                Item {
                                    anchors.fill: parent
                                    visible: avatar.status === Image.Ready
                                    layer.enabled: visible
                                    layer.effect: MultiEffect {
                                        maskEnabled: true
                                        maskSource: avatarMask
                                        maskThresholdMin: 0.5
                                        maskSpreadAtMin: 1
                                    }
                                    Image {
                                        id: avatar
                                        anchors.fill: parent
                                        source: session.avatar
                                        sourceSize: Qt.size(160, 160)
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                    }
                                }
                                Rectangle {
                                    id: avatarMask
                                    anchors.fill: parent
                                    radius: width / 2
                                    visible: false
                                    layer.enabled: true
                                }
                                Rectangle {
                                    anchors.fill: parent
                                    radius: width / 2
                                    color: "transparent"
                                    border.width: 2
                                    border.color: root.settings.accent
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: Math.round(2 * root.k)
                                Text {
                                    Layout.fillWidth: true
                                    text: session.userName
                                    elide: Text.ElideRight
                                    color: root.settings.textColor
                                    font.family: root.settings.textFamily
                                    font.pixelSize: Math.round(16 * root.k)
                                    font.weight: Font.Bold
                                }
                                Text {
                                    text: `켜진 지 ${root.uptimeText(session.uptime)}`
                                    color: root.settings.subTextColor
                                    font.family: root.settings.textFamily
                                    font.pixelSize: Math.round(12 * root.k)
                                }
                            }

                            CircleButton {
                                glyph: "\ue72e"
                                tip: "잠금"
                                onClicked: { popup.close(); session.run("lock") }
                            }
                            CircleButton {
                                glyph: "\ue713"
                                tip: "Windows 설정"
                                onClicked: { popup.close(); Qt.openUrlExternally("ms-settings:") }
                            }
                            CircleButton {
                                glyph: "\ue7e8"
                                tip: "전원"
                                checked: powerRow.visible
                                onClicked: powerRow.visible = !powerRow.visible
                            }
                        }

                        // 전원 버튼을 누르면 펼쳐지는 줄
                        RowLayout {
                            id: powerRow
                            Layout.fillWidth: true
                            visible: false
                            spacing: Math.round(6 * root.k)

                            Repeater {
                                model: [
                                    { action: "sleep", label: "절전", glyph: "\ue708" },
                                    { action: "signout", label: "로그아웃", glyph: "\uf3b1" },
                                    { action: "restart", label: "다시 시작", glyph: "\ue777" },
                                    { action: "shutdown", label: "종료", glyph: "\ue7e8" }
                                ]
                                delegate: Rectangle {
                                    id: pbtn
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: Math.round(34 * root.k)
                                    radius: Math.round(10 * root.k)
                                    color: pArea.containsMouse
                                        ? (modelData.action === "shutdown" ? Qt.alpha("#f38ba8", 0.35) : Qt.alpha("#cdd6f4", 0.14))
                                        : Qt.alpha("#cdd6f4", 0.06)
                                    Text {
                                        anchors.centerIn: parent
                                        text: pbtn.modelData.label
                                        color: root.settings.textColor
                                        font.family: root.settings.textFamily
                                        font.pixelSize: Math.round(12 * root.k)
                                    }
                                    MouseArea {
                                        id: pArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: { popup.close(); session.run(pbtn.modelData.action) }
                                    }
                                }
                            }
                        }
                    }
                }

                // ---------------- 2. 슬라이더
                Card {
                    implicitHeight: sliders.implicitHeight + Math.round(20 * root.k)

                    ColumnLayout {
                        id: sliders
                        x: Math.round(12 * root.k)
                        y: Math.round(10 * root.k)
                        width: parent.width - Math.round(24 * root.k)
                        spacing: Math.round(6 * root.k)

                        SliderRow {
                            Layout.fillWidth: true
                            glyph: speaker.muted ? "\ue74f" : "\ue767"
                            value: speaker.volume
                            muted: speaker.muted
                            active: speaker.available
                            onMoved: v => speaker.setVolume(v)
                            onIconClicked: speaker.toggleMute()
                        }
                        SliderRow {
                            Layout.fillWidth: true
                            glyph: "\ue720"
                            value: mic.volume
                            muted: mic.muted
                            active: mic.available
                            onMoved: v => mic.setVolume(v)
                            onIconClicked: mic.toggleMute()
                        }
                        SliderRow {
                            Layout.fillWidth: true
                            glyph: "\ue706"
                            value: Math.max(0, brightness.brightness)
                            active: brightness.available
                            onMoved: v => brightness.setBrightness(v)
                        }
                        Text {
                            Layout.fillWidth: true
                            visible: speaker.available
                            text: `출력: ${speaker.deviceName}`
                            elide: Text.ElideRight
                            color: root.settings.subTextColor
                            font.family: root.settings.textFamily
                            font.pixelSize: Math.round(11 * root.k)
                        }
                    }
                }

                // ---------------- 3. 빠른 토글 + 4. 게이지
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Math.round(10 * root.k)

                    // 두 상자를 같은 폭, 같은 높이로
                    Card {
                        Layout.fillWidth: true
                        Layout.preferredWidth: Math.round(1 * root.k)
                        Layout.preferredHeight: Math.max(toggles.implicitHeight, gauges.implicitHeight) + Math.round(32 * root.k)

                        GridLayout {
                            id: toggles
                            anchors.centerIn: parent
                            columns: 2
                            rowSpacing: Math.round(12 * root.k)
                            columnSpacing: Math.round(16 * root.k)

                            Toggle {
                                glyph: "\ue708"
                                label: "방해 금지"
                                checked: dnd.active
                                onClicked: dnd.toggle("priority")
                            }
                            Toggle {
                                glyph: speaker.muted ? "\ue74f" : "\ue767"
                                label: "소리 끄기"
                                checked: speaker.muted
                                onClicked: speaker.toggleMute()
                            }
                            Toggle {
                                glyph: "\ue720"
                                label: "마이크 끄기"
                                checked: mic.muted
                                onClicked: mic.toggleMute()
                            }
                            Toggle {
                                glyph: "\ue793"
                                label: "다크 모드"
                                checked: winTheme.dark
                                onClicked: winTheme.toggle()
                            }
                        }
                    }

                    Card {
                        Layout.fillWidth: true
                        Layout.preferredWidth: Math.round(1 * root.k)
                        Layout.preferredHeight: Math.max(toggles.implicitHeight, gauges.implicitHeight) + Math.round(32 * root.k)

                        GridLayout {
                            id: gauges
                            anchors.centerIn: parent
                            columns: 2
                            rowSpacing: Math.round(6 * root.k)
                            columnSpacing: Math.round(12 * root.k)

                            Ring {
                                value: cpu.data.percent.total
                                ringColor: root.settings.cpuColor
                                caption: "CPU"
                            }
                            Ring {
                                value: memory.data.virtual.percent
                                ringColor: root.settings.ramColor
                                caption: "RAM"
                            }
                            Ring {
                                value: gpu.data.utilization
                                ringColor: root.settings.gpuColor
                                caption: "GPU"
                            }
                            Ring {
                                value: gpu.data.mem_total > 0 ? gpu.data.mem_used / gpu.data.mem_total * 100 : 0
                                ringColor: root.settings.vramColor
                                caption: "VRAM"
                            }
                        }
                    }
                }

                // ---------------- 5. 지금 재생 중
                Card {
                    visible: player.available
                    implicitHeight: Math.round(124 * root.k)

                    // 흐린 앨범 아트 배경
                    Item {
                        id: art
                        anchors.fill: parent
                        anchors.margins: Math.round(1 * root.k)
                        opacity: 0.35
                        visible: player.thumbnail !== ""
                        layer.enabled: visible
                        layer.effect: MultiEffect {
                            maskEnabled: true
                            maskSource: artMask
                            maskThresholdMin: 0.5
                            maskSpreadAtMin: 1
                        }
                        Image {
                            anchors.fill: parent
                            anchors.margins: -40
                            source: player.thumbnail
                            sourceSize: Qt.size(96, 96)
                            fillMode: Image.PreserveAspectCrop
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                blurEnabled: true
                                blur: 1
                                blurMax: 48
                            }
                        }
                    }
                    Rectangle {
                        id: artMask
                        anchors.fill: art
                        radius: Math.round(root.settings.cardRadius * root.k) - 1
                        visible: false
                        layer.enabled: true
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Math.round(16 * root.k)
                        anchors.rightMargin: Math.round(16 * root.k)
                        anchors.topMargin: Math.round(14 * root.k)
                        anchors.bottomMargin: Math.round(14 * root.k)
                        spacing: Math.round(14 * root.k)

                        // 앨범 아트
                        Item {
                            Layout.preferredWidth: Math.round(84 * root.k)
                            Layout.preferredHeight: Math.round(84 * root.k)
                            layer.enabled: true
                            layer.effect: MultiEffect {
                                maskEnabled: true
                                maskSource: coverMask
                                maskThresholdMin: 0.5
                                maskSpreadAtMin: 1
                            }
                            Rectangle {
                                anchors.fill: parent
                                color: Qt.alpha("#cdd6f4", 0.08)
                            }
                            Image {
                                anchors.fill: parent
                                source: player.thumbnail
                                sourceSize: Qt.size(144, 144)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                        }
                        Rectangle {
                            id: coverMask
                            width: Math.round(84 * root.k)
                            height: Math.round(84 * root.k)
                            radius: Math.round(12 * root.k)
                            visible: false
                            layer.enabled: true
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: Math.round(3 * root.k)

                            Text {
                                Layout.fillWidth: true
                                text: player.title
                                elide: Text.ElideRight
                                color: root.settings.textColor
                                font.family: root.settings.textFamily
                                font.pixelSize: Math.round(14 * root.k)
                                font.weight: Font.Bold
                            }
                            Text {
                                Layout.fillWidth: true
                                text: player.artist
                                elide: Text.ElideRight
                                color: root.settings.subTextColor
                                font.family: root.settings.textFamily
                                font.pixelSize: Math.round(12 * root.k)
                            }

                            // 진행 바
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.topMargin: Math.round(8 * root.k)
                                Layout.bottomMargin: Math.round(2 * root.k)
                                implicitHeight: Math.round(4 * root.k)
                                radius: Math.round(2 * root.k)
                                color: Qt.alpha("#cdd6f4", 0.15)
                                Rectangle {
                                    width: player.duration > 0 ? parent.width * Math.min(1, player.position / player.duration) : 0
                                    height: parent.height
                                    radius: Math.round(2 * root.k)
                                    color: root.settings.accent
                                    Behavior on width { NumberAnimation { duration: 400 } }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -6
                                    enabled: player.canSeek && player.duration > 0
                                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: mouse => player.seek(player.duration * Math.max(0, Math.min(1, (mouse.x - 6) / parent.width)))
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.topMargin: Math.round(8 * root.k)
                                spacing: Math.round(6 * root.k)

                                Text {
                                    text: root.clock(player.position)
                                    color: root.settings.subTextColor
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: Math.round(10 * root.k)
                                }
                                Item { Layout.fillWidth: true }
                                CircleButton {
                                    size: Math.round(26 * root.k)
                                    glyph: "\ue622"
                                    enabled: player.canPrevious
                                    opacity: enabled ? 1 : 0.35
                                    onClicked: player.previous()
                                }
                                CircleButton {
                                    size: Math.round(30 * root.k)
                                    glyph: player.playing ? "\ue62e" : "\uf5b0"
                                    checked: true
                                    onClicked: player.playPause()
                                }
                                CircleButton {
                                    size: Math.round(26 * root.k)
                                    glyph: "\ue623"
                                    enabled: player.canNext
                                    opacity: enabled ? 1 : 0.35
                                    onClicked: player.next()
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: root.clock(player.duration)
                                    color: root.settings.subTextColor
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: Math.round(10 * root.k)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

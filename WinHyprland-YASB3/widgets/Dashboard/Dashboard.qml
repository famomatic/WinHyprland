// %USERPROFILE%\.config\yasb\widgets\Dashboard\Dashboard.qml
// WinHyprland - 알림 센터 + 시계 + 달력 + 날씨 (YASB 3 위젯)
//
// 바에는 시계가 보이고, 누르면 한 패널이 열린다:
//   왼쪽: Windows 알림 목록 (누르면 해당 앱 열기, X로 지우기, 방해 금지, 모두 지우기)
//   오른쪽: 큰 시계, 달력(일요일 빨강/토요일 파랑, 달 넘기기), 날씨(현재 + 앞으로 7시간)
//
// 날씨 도시는 처음 열 때 검색 칸에서 고른다. (YASB 기본 날씨 위젯과 같은 도시를 공유)
// 아이콘(icons 폴더)은 YASB의 날씨 그림(MIT 라이선스)을 복사한 것이다.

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

        // 팝업 전체 크기 배율 (1 = 기본)
        property real zoom: 1.2

        // 바에 보이는 시계. Qt 날짜 형식 (HH:mm = 24시간, h:mm AP = 오전/오후)
        property string barTime: "HH:mm"
        property string barDate: "M월 d일 (ddd)"
        property string locale: "ko_KR"
        property color timeColor: theme.colors.text
        property color dateColor: theme.colors.textSecondary
        // 패널을 여는 단축키, 예: "win+n". 비우면 없음
        property string hotkey: ""

        property int popupWidth: 800
        property int popupHeight: 540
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
        property color dimTextColor: theme.colors.textDisabled
        property color accent: theme.colors.accent
        property color accentText: theme.colors.textOnAccent
        property color sundayColor: "#f38ba8"
        property color saturdayColor: "#89b4fa"
        property color tempColor: "#fab387"

        property string textFamily: theme.popup.font.family
        property string iconFamily: theme.popup.iconFont.family
        property string monoFamily: "JetBrainsMono Nerd Font"
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }
    readonly property real k: settings.zoom
    readonly property string edge: bar.edge

    // ---------------------------------------------------------------- 데이터

    TimeZones { id: tz }
    NotificationCenter { id: center }
    WeatherForecast {
        id: forecast
        hideDecimal: true
        timeFormat: "24h"
        forecastDays: 2
        updateInterval: 1800000
    }

    property string timeText: ""
    property string dateText: ""
    property string bigTime: ""
    property string bigDate: ""
    property real now: Date.now()

    function tick() {
        timeText = tz.format("local", settings.barTime, settings.locale)
        dateText = tz.format("local", settings.barDate, settings.locale)
        if (popup.visible) {
            bigTime = tz.format("local", "HH:mm", settings.locale)
            bigDate = tz.format("local", "yyyy년 M월 d일 dddd", settings.locale)
            now = Date.now()
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.tick()
    }

    Hotkey {
        keys: root.settings.hotkey
        onActivated: root.togglePopup()
    }

    // ---------------------------------------------------------------- 달력 계산

    property int viewYear: new Date().getFullYear()
    property int viewMonth: new Date().getMonth()   // 0 = 1월

    readonly property var calendarCells: {
        const first = new Date(viewYear, viewMonth, 1)
        const start = new Date(viewYear, viewMonth, 1 - first.getDay())   // 일요일부터 시작
        const today = new Date()
        const cells = []
        for (let i = 0; i < 42; i++) {
            const d = new Date(start.getFullYear(), start.getMonth(), start.getDate() + i)
            cells.push({
                day: d.getDate(),
                weekday: d.getDay(),
                inMonth: d.getMonth() === viewMonth,
                today: d.toDateString() === today.toDateString()
            })
        }
        return cells
    }

    function shiftMonth(delta: int) {
        let m = viewMonth + delta
        let y = viewYear
        while (m < 0) { m += 12; y-- }
        while (m > 11) { m -= 12; y++ }
        viewYear = y
        viewMonth = m
    }

    function resetMonth() {
        const t = new Date()
        viewYear = t.getFullYear()
        viewMonth = t.getMonth()
    }

    // ---------------------------------------------------------------- 도우미

    readonly property var weatherIcons: ({
        sunnyDay: "icons/sunny-day.svg",
        clearNight: "icons/clear-night.svg",
        cloudyDay: "icons/cloudy-day.svg",
        cloudyNight: "icons/cloudy-night.svg",
        foggyDay: "icons/foggy.svg",
        foggyNight: "icons/foggy.svg",
        drizzleDay: "icons/drizzle.svg",
        drizzleNight: "icons/drizzle.svg",
        rainyDay: "icons/rainy-day.svg",
        rainyNight: "icons/rainy-night.svg",
        snowyDay: "icons/snowy.svg",
        snowyNight: "icons/snowy.svg",
        thunderstormDay: "icons/thunderstorm.svg",
        thunderstormNight: "icons/thunderstorm.svg"
    })

    function weatherIcon(condition: string): url {
        return Qt.resolvedUrl(weatherIcons[condition] ?? "icons/sunny-day.svg")
    }

    function age(time: real): string {
        const s = Math.max(0, (now - time) / 1000)
        if (s < 60) return "방금"
        if (s < 3600) return `${Math.floor(s / 60)}분 전`
        if (s < 86400) return `${Math.floor(s / 3600)}시간 전`
        return `${Math.floor(s / 86400)}일 전`
    }

    function placePopup() {
        const start = mapToGlobal(0, 0)
        let px = start.x + (width - popup.width) / 2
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
        resetMonth()
        center.refresh()
        placePopup()
        popup.open()
        tick()
    }

    implicitWidth: barRow.implicitWidth
    implicitHeight: barRow.implicitHeight

    Component.onDestruction: popup.hide()

    // ---------------------------------------------------------------- 바의 시계

    Row {
        id: barRow
        anchors.verticalCenter: parent.verticalCenter
        spacing: Math.round(8 * root.k)

        Label {
            text: root.timeText
            color: popup.visible ? root.settings.accent : root.settings.timeColor
            font.weight: Font.Bold
        }
        Label {
            text: root.dateText
            color: root.settings.dateColor
        }
        // 읽지 않은 알림이 있으면 작은 점
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(6 * root.k)
            height: Math.round(6 * root.k)
            radius: Math.round(3 * root.k)
            visible: center.notifications.length > 0
            color: root.settings.sundayColor
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.togglePopup()
    }

    // ---------------------------------------------------------------- 부품

    component Card: Rectangle {
        radius: Math.round(root.settings.cardRadius * root.k)
        color: root.settings.cardColor
        border.width: 1
        border.color: root.settings.cardBorderColor
    }

    component SmallButton: Item {
        id: sb
        property string glyph
        property bool checked: false
        property string tip
        signal clicked

        implicitWidth: Math.round(30 * root.k)
        implicitHeight: Math.round(30 * root.k)
        ToolTip.visible: sbArea.containsMouse && tip !== ""
        ToolTip.delay: 500
        ToolTip.text: tip

        Rectangle {
            anchors.fill: parent
            radius: Math.round(9 * root.k)
            color: sb.checked ? root.settings.accent
                : sbArea.containsMouse ? Qt.alpha("#cdd6f4", 0.12) : "transparent"
        }
        Text {
            anchors.centerIn: parent
            text: sb.glyph
            color: sb.checked ? root.settings.accentText : root.settings.textColor
            font.family: root.settings.iconFamily
            font.pixelSize: Math.round(13 * root.k)
        }
        MouseArea {
            id: sbArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: sb.clicked()
        }
    }

    // ---------------------------------------------------------------- 패널

    BackdropPopup {
        id: popup
        property real reveal: 0

        title: "Dashboard"
        width: Math.round(root.settings.popupWidth * root.k)
        height: Math.round(root.settings.popupHeight * root.k)
        anchor: root
        theme: root.theme
        font.family: root.settings.textFamily
        font.pixelSize: Math.round(13 * root.k)
        backdropItem: surface
        enter: NumberAnimation { target: popup; property: "reveal"; to: 1; duration: root.settings.openDuration; easing.type: Easing.OutCubic }
        exit: NumberAnimation { target: popup; property: "reveal"; to: 0; duration: root.settings.closeDuration; easing.type: Easing.InCubic }
        onVisibleChanged: { if (!visible) reveal = 0 }

        Rectangle {
            id: surface
            anchors.fill: parent
            radius: root.settings.popupRadius
            color: root.settings.popupColor
            border.width: 1
            border.color: root.settings.popupBorderColor
            opacity: popup.reveal
            scale: 0.94 + popup.reveal * 0.06
            transformOrigin: root.edge === "bottom" ? Item.Bottom : Item.Top

            RowLayout {
                anchors.fill: parent
                anchors.margins: Math.round(12 * root.k)
                spacing: Math.round(12 * root.k)

                // ======================================== 왼쪽: 알림
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: Math.round(380 * root.k)
                    Layout.preferredWidth: Math.round(400 * root.k)
                    Layout.fillHeight: true
                    spacing: Math.round(8 * root.k)

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.leftMargin: Math.round(4 * root.k)
                        spacing: Math.round(4 * root.k)

                        Text {
                            text: "알림"
                            color: root.settings.textColor
                            font.family: root.settings.textFamily
                            font.pixelSize: Math.round(17 * root.k)
                            font.weight: Font.Bold
                        }
                        Text {
                            Layout.leftMargin: Math.round(4 * root.k)
                            visible: center.notifications.length > 0
                            text: center.notifications.length
                            color: root.settings.subTextColor
                            font.family: root.settings.monoFamily
                            font.pixelSize: Math.round(12 * root.k)
                        }
                        Item { Layout.fillWidth: true }
                        SmallButton {
                            visible: center.doNotDisturbAvailable
                            glyph: "\ue708"
                            tip: "방해 금지"
                            checked: center.doNotDisturb
                            onClicked: center.setDoNotDisturb(!center.doNotDisturb)
                        }
                        SmallButton {
                            glyph: "\ue74d"
                            tip: "모두 지우기"
                            enabled: center.notifications.length > 0
                            opacity: enabled ? 1 : 0.35
                            onClicked: center.clearAll()
                        }
                    }

                    // 알림 권한이 꺼져 있을 때
                    Text {
                        Layout.fillWidth: true
                        visible: !center.allowed
                        wrapMode: Text.Wrap
                        text: "Windows 설정 → 개인 정보 및 보안 → 알림에서 앱의 알림 접근을 켜야 목록이 보입니다."
                        color: root.settings.subTextColor
                        font.family: root.settings.textFamily
                        font.pixelSize: Math.round(12 * root.k)
                    }

                    // 알림이 없을 때
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        visible: center.allowed && center.notifications.length === 0

                        Column {
                            anchors.centerIn: parent
                            spacing: Math.round(10 * root.k)
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "\uea8f"
                                color: root.settings.dimTextColor
                                font.family: root.settings.iconFamily
                                font.pixelSize: Math.round(34 * root.k)
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "새 알림이 없어요"
                                color: root.settings.dimTextColor
                                font.family: root.settings.textFamily
                                font.pixelSize: Math.round(13 * root.k)
                            }
                        }
                    }

                    // 알림 목록
                    ListView {
                        id: list
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        visible: center.notifications.length > 0
                        clip: true
                        spacing: Math.round(8 * root.k)
                        boundsBehavior: Flickable.StopAtBounds
                        model: center.notifications
                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                        add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 } }

                        delegate: Rectangle {
                            id: note
                            required property var modelData
                            readonly property string picture: modelData.hero || modelData.image || modelData.logo || modelData.icon

                            width: list.width - Math.round(10 * root.k)
                            implicitHeight: Math.max(Math.round(72 * root.k), noteText.implicitHeight + Math.round(20 * root.k))
                            radius: Math.round(root.settings.cardRadius * root.k)
                            color: noteArea.containsMouse ? Qt.alpha("#585b70", 0.35) : root.settings.cardColor
                            border.width: 1
                            border.color: root.settings.cardBorderColor

                            MouseArea {
                                id: noteArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: { center.activate(note.modelData.id); popup.close() }
                            }

                            // 왼쪽 그림
                            Item {
                                id: pic
                                x: Math.round(10 * root.k)
                                y: Math.round(10 * root.k)
                                width: Math.round(52 * root.k)
                                height: Math.round(52 * root.k)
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
                                    anchors.margins: note.modelData.hero || note.modelData.image ? 0 : 10
                                    source: note.picture
                                    sourceSize: Qt.size(160, 160)
                                    fillMode: note.modelData.hero || note.modelData.image ? Image.PreserveAspectCrop : Image.PreserveAspectFit
                                    asynchronous: true
                                }
                            }
                            Rectangle {
                                id: picMask
                                x: pic.x
                                y: pic.y
                                width: pic.width
                                height: pic.height
                                radius: note.modelData.logoCircle ? width / 2 : 10
                                visible: false
                                layer.enabled: true
                            }

                            ColumnLayout {
                                id: noteText
                                x: pic.x + pic.width + Math.round(10 * root.k)
                                y: Math.round(10 * root.k)
                                width: note.width - x - Math.round(36 * root.k)
                                spacing: Math.round(2 * root.k)

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        Layout.fillWidth: true
                                        text: note.modelData.appName || "알림"
                                        elide: Text.ElideRight
                                        color: root.settings.subTextColor
                                        font.family: root.settings.textFamily
                                        font.pixelSize: Math.round(11 * root.k)
                                        font.weight: Font.DemiBold
                                    }
                                    Text {
                                        text: root.age(note.modelData.time)
                                        color: root.settings.dimTextColor
                                        font.family: root.settings.textFamily
                                        font.pixelSize: Math.round(11 * root.k)
                                    }
                                }
                                Text {
                                    Layout.fillWidth: true
                                    visible: text !== ""
                                    text: note.modelData.title
                                    elide: Text.ElideRight
                                    color: root.settings.textColor
                                    font.family: root.settings.textFamily
                                    font.pixelSize: Math.round(13 * root.k)
                                    font.weight: Font.Bold
                                }
                                Text {
                                    Layout.fillWidth: true
                                    visible: text !== ""
                                    text: note.modelData.body
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 3
                                    elide: Text.ElideRight
                                    color: root.settings.subTextColor
                                    font.family: root.settings.textFamily
                                    font.pixelSize: Math.round(12 * root.k)
                                }
                            }

                            SmallButton {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: Math.round(6 * root.k)
                                glyph: "\ue711"
                                tip: "지우기"
                                onClicked: center.dismiss(note.modelData.id)
                            }
                        }
                    }
                }

                // 가운데 구분선
                Rectangle {
                    Layout.fillHeight: true
                    Layout.topMargin: Math.round(6 * root.k)
                    Layout.bottomMargin: Math.round(6 * root.k)
                    implicitWidth: Math.round(1 * root.k)
                    color: Qt.alpha("#cdd6f4", 0.08)
                }

                // ======================================== 오른쪽: 시계, 달력, 날씨
                ColumnLayout {
                    Layout.fillWidth: false
                    Layout.preferredWidth: Math.round(340 * root.k)
                    Layout.maximumWidth: Math.round(340 * root.k)
                    Layout.fillHeight: true
                    spacing: Math.round(8 * root.k)

                    // ---------- 큰 시계
                    Column {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 0
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.bigTime
                            color: root.settings.textColor
                            font.family: root.settings.monoFamily
                            font.pixelSize: Math.round(42 * root.k)
                            font.weight: Font.ExtraBold
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.bigDate
                            color: root.settings.subTextColor
                            font.family: root.settings.textFamily
                            font.pixelSize: Math.round(13 * root.k)
                        }
                    }

                    // ---------- 달력
                    Card {
                        Layout.fillWidth: true
                        implicitHeight: calCol.implicitHeight + Math.round(20 * root.k)

                        ColumnLayout {
                            id: calCol
                            x: Math.round(12 * root.k)
                            y: Math.round(10 * root.k)
                            width: parent.width - Math.round(24 * root.k)
                            spacing: Math.round(6 * root.k)

                            RowLayout {
                                Layout.fillWidth: true
                                SmallButton {
                                    glyph: "\ue76b"
                                    onClicked: root.shiftMonth(-1)
                                }
                                Text {
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    text: `${root.viewYear}년 ${root.viewMonth + 1}월`
                                    color: root.settings.textColor
                                    font.family: root.settings.textFamily
                                    font.pixelSize: Math.round(14 * root.k)
                                    font.weight: Font.Bold
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.resetMonth()
                                    }
                                }
                                SmallButton {
                                    glyph: "\ue76c"
                                    onClicked: root.shiftMonth(1)
                                }
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 7
                                rowSpacing: Math.round(2 * root.k)
                                columnSpacing: 0

                                Repeater {
                                    model: ["일", "월", "화", "수", "목", "금", "토"]
                                    delegate: Text {
                                        required property string modelData
                                        required property int index
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: Math.round(1 * root.k)
                                        horizontalAlignment: Text.AlignHCenter
                                        text: modelData
                                        color: index === 0 ? root.settings.sundayColor
                                            : index === 6 ? root.settings.saturdayColor : root.settings.subTextColor
                                        font.family: root.settings.textFamily
                                        font.pixelSize: Math.round(12 * root.k)
                                        font.weight: Font.DemiBold
                                    }
                                }

                                Repeater {
                                    model: root.calendarCells
                                    delegate: Item {
                                        id: cell
                                        required property var modelData
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: Math.round(1 * root.k)
                                        implicitHeight: Math.round(27 * root.k)

                                        Rectangle {
                                            anchors.centerIn: parent
                                            width: Math.round(26 * root.k)
                                            height: Math.round(26 * root.k)
                                            radius: Math.round(13 * root.k)
                                            color: cell.modelData.today ? root.settings.accent
                                                : cellArea.containsMouse ? Qt.alpha("#cdd6f4", 0.10) : "transparent"
                                        }
                                        Text {
                                            anchors.centerIn: parent
                                            text: cell.modelData.day
                                            color: cell.modelData.today ? root.settings.accentText
                                                : !cell.modelData.inMonth ? root.settings.dimTextColor
                                                : cell.modelData.weekday === 0 ? root.settings.sundayColor
                                                : cell.modelData.weekday === 6 ? root.settings.saturdayColor
                                                : root.settings.textColor
                                            opacity: cell.modelData.inMonth || cell.modelData.today ? 1 : 0.6
                                            font.family: root.settings.monoFamily
                                            font.pixelSize: Math.round(12 * root.k)
                                            font.weight: cell.modelData.today ? Font.ExtraBold : Font.Normal
                                        }
                                        MouseArea {
                                            id: cellArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ---------- 날씨
                    Card {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        // 도시가 아직 없을 때: 검색
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: Math.round(12 * root.k)
                            visible: !forecast.hasLocation
                            spacing: Math.round(6 * root.k)

                            Text {
                                text: "날씨를 볼 도시를 검색하세요"
                                color: root.settings.subTextColor
                                font.family: root.settings.textFamily
                                font.pixelSize: Math.round(12 * root.k)
                            }
                            TextField {
                                id: search
                                Layout.fillWidth: true
                                placeholderText: "예: Seoul, Wonju"
                                onTextChanged: forecast.search(text)
                            }
                            ListView {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true
                                model: forecast.searchResults
                                delegate: Rectangle {
                                    id: place
                                    required property var modelData
                                    width: ListView.view.width
                                    height: Math.round(28 * root.k)
                                    radius: Math.round(8 * root.k)
                                    color: placeArea.containsMouse ? Qt.alpha("#cdd6f4", 0.10) : "transparent"
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        x: Math.round(8 * root.k)
                                        width: parent.width - 16
                                        elide: Text.ElideRight
                                        text: `${place.modelData.name} · ${place.modelData.region}`
                                        color: root.settings.textColor
                                        font.family: root.settings.textFamily
                                        font.pixelSize: Math.round(12 * root.k)
                                    }
                                    MouseArea {
                                        id: placeArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: { forecast.setLocation(place.modelData); search.text = "" }
                                    }
                                }
                            }
                        }

                        // 도시가 있을 때: 현재 날씨 + 앞으로 7시간
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: Math.round(12 * root.k)
                            visible: forecast.hasLocation
                            spacing: Math.round(8 * root.k)

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Math.round(10 * root.k)

                                Image {
                                    Layout.preferredWidth: Math.round(46 * root.k)
                                    Layout.preferredHeight: Math.round(46 * root.k)
                                    source: root.weatherIcon(forecast.condition)
                                    sourceSize: Qt.size(92, 92)
                                    fillMode: Image.PreserveAspectFit
                                }
                                Text {
                                    text: forecast.current.temperature !== undefined && forecast.current.temperature !== null
                                        ? `${Math.round(forecast.current.temperature)}°` : "--"
                                    color: root.settings.textColor
                                    font.family: root.settings.monoFamily
                                    font.pixelSize: Math.round(34 * root.k)
                                    font.weight: Font.Bold
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Math.round(1 * root.k)
                                    Text {
                                        Layout.fillWidth: true
                                        text: `${forecast.values.location} · ${forecast.values.condition_text}`
                                        elide: Text.ElideRight
                                        color: root.settings.textColor
                                        font.family: root.settings.textFamily
                                        font.pixelSize: Math.round(13 * root.k)
                                        font.weight: Font.DemiBold
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: `체감 ${forecast.values.feelslike} · 습도 ${forecast.values.humidity}`
                                        elide: Text.ElideRight
                                        color: root.settings.subTextColor
                                        font.family: root.settings.textFamily
                                        font.pixelSize: Math.round(11 * root.k)
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        text: `최저 ${forecast.values.min_temp} · 최고 ${forecast.values.max_temp}`
                                        elide: Text.ElideRight
                                        color: root.settings.subTextColor
                                        font.family: root.settings.textFamily
                                        font.pixelSize: Math.round(11 * root.k)
                                    }
                                }
                                SmallButton {
                                    Layout.alignment: Qt.AlignTop
                                    glyph: "\ue721"
                                    tip: "도시 바꾸기"
                                    onClicked: forecast.clearLocation()
                                }
                            }

                            // 앞으로 7시간: 칸 7개를 같은 폭으로
                            Row {
                                id: hoursRow
                                Layout.fillWidth: true
                                Layout.topMargin: Math.round(2 * root.k)
                                height: Math.round(64 * root.k)

                                Repeater {
                                    model: forecast.upcoming.slice(0, 7)
                                    delegate: Column {
                                        id: hour
                                        required property var modelData
                                        required property int index
                                        width: hoursRow.width / 7
                                        spacing: Math.round(3 * root.k)

                                        Text {
                                            width: parent.width
                                            horizontalAlignment: Text.AlignHCenter
                                            text: hour.index === 0 ? "지금" : `${String(hour.modelData.timeText).slice(0, 2)}시`
                                            color: hour.index === 0 ? root.settings.accent : root.settings.subTextColor
                                            font.family: root.settings.textFamily
                                            font.pixelSize: Math.round(11 * root.k)
                                        }
                                        Image {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            width: Math.round(26 * root.k)
                                            height: Math.round(26 * root.k)
                                            source: root.weatherIcon(hour.modelData.condition)
                                            sourceSize: Qt.size(52, 52)
                                            fillMode: Image.PreserveAspectFit
                                        }
                                        Text {
                                            width: parent.width
                                            horizontalAlignment: Text.AlignHCenter
                                            text: Number.isFinite(hour.modelData.temperature) ? `${Math.round(hour.modelData.temperature)}°` : "--"
                                            color: root.settings.tempColor
                                            font.family: root.settings.monoFamily
                                            font.pixelSize: Math.round(12 * root.k)
                                            font.weight: Font.Bold
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }
                        }
                    }
                }
            }
        }
    }
}

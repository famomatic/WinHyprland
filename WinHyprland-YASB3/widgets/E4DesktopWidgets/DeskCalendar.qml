// end4-pC 배경 달력: 1x1 (오늘 날짜), 1x2 (이번 주), 2x2 (달), 2x3 (왼쪽 큰 날짜 + 오른쪽 달). GPL-3.0
import QtQuick
import "../../end4"

Card {
    id: root
    property string sizeMode: "2x3"
    readonly property var rc: { const m = String(sizeMode).match(/^(\d+)x(\d+)$/); return m ? [+m[1], +m[2]] : [2, 3] }
    implicitWidth: rc[1] * 132 + (rc[1] - 1) * 12
    implicitHeight: rc[0] * 120 + (rc[0] - 1) * 12
    readonly property string mode: rc[0] === 1 && rc[1] === 1 ? "1x1" : rc[0] === 1 ? "1x2" : rc[1] <= 2 ? "2x2" : "2x3"

    property date today: new Date()
    Timer { interval: 60000; running: true; repeat: true; onTriggered: root.today = new Date() }
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()
    readonly property var loc: Qt.locale("ko_KR")
    readonly property color onC: Appearance.colors.colOnPrimaryContainer

    // 월요일 시작 달 칸 (6주)
    function monthCells(y, m) {
        const first = new Date(y, m, 1)
        const off = (first.getDay() + 6) % 7
        const out = []
        for (let i = 0; i < 42; i++) {
            const d = new Date(y, m, 1 - off + i)
            out.push({ d: d.getDate(), inMonth: d.getMonth() === m,
                       today: d.toDateString() === root.today.toDateString() })
        }
        return out
    }
    readonly property var heads: ["월", "화", "수", "목", "금", "토", "일"]

    // ---- 1x1
    Item {
        visible: root.mode === "1x1"
        anchors.fill: parent
        Rectangle {
            width: parent.width; height: parent.height * 0.35
            radius: root.radius
            color: Appearance.colors.colPrimary
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: parent.radius; color: parent.color }
            StyledText { anchors.centerIn: parent; text: (root.today.getMonth() + 1) + "월 " + root.loc.dayName(root.today.getDay(), Locale.ShortFormat)
                font.weight: Font.DemiBold; color: Appearance.colors.colOnPrimary }
        }
        StyledText { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height * 0.35 + (parent.height * 0.65 - height) / 2
            text: root.today.getDate(); font.pixelSize: 60; font.weight: Font.Bold; color: root.onC }
    }

    // ---- 1x2: 이번 주
    Column {
        visible: root.mode === "1x2"
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8
        Rectangle {
            width: monthPill.implicitWidth + 20; height: 26; radius: 13
            color: Appearance.colors.colPrimary
            StyledText { id: monthPill; anchors.centerIn: parent; text: Qt.formatDate(root.today, "yyyy년 M월")
                font.pixelSize: Appearance.font.pixelSize.smaller; font.weight: Font.DemiBold; color: Appearance.colors.colOnPrimary }
        }
        Row {
            width: parent.width
            Repeater {
                model: 7
                delegate: Column {
                    required property int index
                    readonly property date d: { const t = root.today; const off = (t.getDay() + 6) % 7; return new Date(t.getFullYear(), t.getMonth(), t.getDate() - off + index) }
                    readonly property bool isToday: d.toDateString() === root.today.toDateString()
                    width: parent.width / 7
                    spacing: 2
                    StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: root.heads[index]; opacity: 0.55
                        font.pixelSize: Appearance.font.pixelSize.smallest + 1; color: root.onC }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 28; height: 28; radius: 14
                        color: parent.isToday ? Appearance.colors.colPrimary : "transparent"
                        StyledText { anchors.centerIn: parent; text: parent.parent.d.getDate(); font.weight: Font.DemiBold
                            color: parent.parent.isToday ? Appearance.colors.colOnPrimary : root.onC }
                    }
                }
            }
        }
    }

    // ---- 달 칸 (2x2 와 2x3 오른쪽)
    Component {
        id: monthGrid
        Rectangle {
            radius: Appearance.rounding.large
            color: ColorUtils.transparentize(Appearance.colors.colLayer0, 0.8)
            Column {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 0
                Row {
                    width: parent.width
                    Repeater {
                        model: root.heads
                        delegate: StyledText { required property string modelData; width: parent.width / 7; horizontalAlignment: Text.AlignHCenter
                            text: modelData; opacity: 0.55; font.pixelSize: Appearance.font.pixelSize.smallest + 1; color: root.onC }
                    }
                }
                Grid {
                    width: parent.width
                    columns: 7
                    readonly property real ch: (parent.height - 16) / 6
                    Repeater {
                        model: root.monthCells(root.viewYear, root.viewMonth)
                        delegate: Item {
                            required property var modelData
                            width: parent.width / 7; height: parent.ch
                            Rectangle { anchors.centerIn: parent; visible: modelData.today; width: Math.min(parent.width, parent.height) - 1; height: width; radius: width / 2
                                color: Appearance.colors.colPrimary }
                            StyledText { anchors.centerIn: parent; text: modelData.d; opacity: modelData.inMonth ? 1 : 0.3
                                font.pixelSize: Appearance.font.pixelSize.smaller; font.weight: modelData.today ? Font.Bold : Font.Normal
                                color: modelData.today ? Appearance.colors.colOnPrimary : root.onC }
                        }
                    }
                }
            }
        }
    }

    // ---- 2x2: 머리 + 달
    Item {
        visible: root.mode === "2x2"
        anchors.fill: parent
        anchors.margins: 12
        Row {
            id: head2
            width: parent.width; height: 28
            StyledText { width: parent.width - 60; anchors.verticalCenter: parent.verticalCenter
                text: root.viewYear + "년 " + (root.viewMonth + 1) + "월"; font.weight: Font.DemiBold; color: root.onC }
            Repeater {
                model: ["chevron_left", "chevron_right"]
                delegate: RippleButton {
                    required property string modelData
                    required property int index
                    implicitWidth: 28; implicitHeight: 28; buttonRadius: 14
                    onClicked: { let m = root.viewMonth + (index === 0 ? -1 : 1), y = root.viewYear; if (m < 0) { m = 11; y-- } if (m > 11) { m = 0; y++ } root.viewMonth = m; root.viewYear = y }
                    MaterialSymbol { anchors.centerIn: parent; text: modelData; iconSize: 20; color: root.onC }
                }
            }
        }
        Loader { y: head2.height + 6; width: parent.width; height: parent.height - y; sourceComponent: monthGrid }
    }

    // ---- 2x3: 왼쪽 큰 날짜, 오른쪽 달
    Item {
        visible: root.mode === "2x3"
        anchors.fill: parent
        anchors.margins: 12
        Column {
            id: left3
            width: 120
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            MaterialSymbol { text: "calendar_month"; fill: 1; iconSize: 26; color: Appearance.colors.colPrimary }
            StyledText { text: (root.today.getMonth() + 1) + "월"; font.weight: Font.Bold; font.pixelSize: Appearance.font.pixelSize.larger; color: root.onC }
            StyledText { text: root.loc.dayName(root.today.getDay(), Locale.LongFormat); opacity: 0.75; color: root.onC }
            StyledText { text: root.today.getDate(); font.pixelSize: 66; font.weight: Font.Bold; color: Appearance.colors.colPrimary }
        }
        Loader { x: left3.width + 6; width: parent.width - x; height: parent.height
            sourceComponent: monthGrid
            onLoaded: { root.viewYear = root.today.getFullYear(); root.viewMonth = root.today.getMonth() } }
    }
}

// end4 CalendarWidget: 월 이동, 요일 줄, 오늘은 primary 원. 일요일 빨강, 토요일 파랑. GPL-3.0
import QtQuick

Item {
    id: root
    property int monthShift: 0
    property date today: new Date()
    readonly property date shown: new Date(today.getFullYear(), today.getMonth() + monthShift, 1)
    readonly property var cells: {
        const first = new Date(shown.getFullYear(), shown.getMonth(), 1)
        const start = new Date(first); start.setDate(1 - first.getDay())
        const out = []
        for (let i = 0; i < 42; i++) {
            const d = new Date(start); d.setDate(start.getDate() + i)
            out.push({ day: d.getDate(), inMonth: d.getMonth() === shown.getMonth(), dow: d.getDay(),
                       isToday: d.toDateString() === today.toDateString() })
        }
        return out
    }
    Timer { interval: 60000; running: true; repeat: true; onTriggered: root.today = new Date() }

    implicitHeight: header.height + 6 + weekRow.height + grid.height
    readonly property real cell: Math.floor(width / 7)

    Item {
        id: header
        width: parent.width
        height: 34
        RippleButton {
            id: titleBtn
            anchors.left: parent.left
            anchors.leftMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            implicitHeight: 30
            implicitWidth: titleText.implicitWidth + 20
            buttonRadius: 15
            colBackgroundHover: Appearance.colors.colLayer2Hover
            onClicked: root.monthShift = 0
            tooltip: root.monthShift !== 0 ? "오늘로" : ""
            StyledText {
                id: titleText
                anchors.centerIn: parent
                text: root.shown.getFullYear() + "년 " + (root.shown.getMonth() + 1) + "월"
                font.pixelSize: Appearance.font.pixelSize.large
                font.weight: Font.DemiBold
                color: Appearance.colors.colOnLayer1
            }
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Repeater {
                model: [{ i: "chevron_left", d: -1 }, { i: "chevron_right", d: 1 }]
                delegate: RippleButton {
                    id: navBtn
                    required property var modelData
                    implicitWidth: 30; implicitHeight: 30; buttonRadius: 15
                    colBackgroundHover: Appearance.colors.colLayer2Hover
                    onClicked: root.monthShift += modelData.d
                    MaterialSymbol { anchors.centerIn: parent; text: navBtn.modelData.i; iconSize: 22; color: Appearance.colors.colOnLayer1 }
                }
            }
        }
    }
    Row {
        id: weekRow
        y: header.height + 6
        height: 26
        Repeater {
            model: ["일", "월", "화", "수", "목", "금", "토"]
            delegate: StyledText {
                required property string modelData
                required property int index
                width: root.cell; height: 26
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                font.pixelSize: Appearance.font.pixelSize.smaller
                font.weight: Font.DemiBold
                color: index === 0 ? Appearance.colors.colError : index === 6 ? Appearance.colors.colTertiary : Appearance.colors.colSubtext
            }
        }
    }
    Grid {
        id: grid
        y: weekRow.y + weekRow.height
        columns: 7
        height: root.cell * 0.82 * 6
        Repeater {
            model: root.cells
            delegate: Item {
                required property var modelData
                width: root.cell
                height: root.cell * 0.82
                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, parent.height) - 4
                    height: width
                    radius: width / 2
                    color: parent.modelData.isToday ? Appearance.colors.colPrimary : "transparent"
                }
                StyledText {
                    anchors.centerIn: parent
                    text: parent.modelData.day
                    font.pixelSize: Appearance.font.pixelSize.small
                    font.weight: parent.modelData.isToday ? Font.Bold : Font.Normal
                    color: parent.modelData.isToday ? Appearance.colors.colOnPrimary
                         : !parent.modelData.inMonth ? Appearance.colors.colOutlineVariant
                         : parent.modelData.dow === 0 ? Appearance.colors.colError
                         : parent.modelData.dow === 6 ? Appearance.colors.colTertiary
                         : Appearance.colors.colOnLayer1
                }
            }
        }
    }
    WheelHandler { onWheel: (e) => root.monthShift += e.angleDelta.y > 0 ? -1 : 1 }
}

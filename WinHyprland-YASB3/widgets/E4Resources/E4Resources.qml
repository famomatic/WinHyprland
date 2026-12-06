// end4 Resources: 원형 게이지 안 아이콘 + 퍼센트. 80% 넘으면 error 색. 누르면 작업 관리자. GPL-3.0
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property int updateInterval: 2000
        property int warnAt: 80
        property bool showGpu: true
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    CpuMonitor { id: cpu; updateInterval: root.settings.updateInterval }
    MemoryMonitor { id: mem; updateInterval: root.settings.updateInterval }
    GpuMonitor { id: gpu; updateInterval: Math.max(2000, root.settings.updateInterval) }
    Process { id: runner; shell: true; command: "taskmgr" }

    readonly property var items: {
        const list = [
            { icon: "memory", value: (mem.data && mem.data.virtual) ? mem.data.virtual.percent : 0, tip: "메모리" },
            { icon: "planner_review", value: (cpu.data && cpu.data.percent) ? cpu.data.percent.total : 0, tip: "CPU" }
        ]
        if (settings.showGpu && gpu.available)
            list.push({ icon: "developer_board", value: gpu.data ? (gpu.data.utilization || 0) : 0, tip: "GPU" })
        return list
    }

    implicitWidth: group.implicitWidth
    implicitHeight: group.implicitHeight

    TextMetrics { id: numW; font.family: Appearance.font.family.numbers; font.pixelSize: Appearance.font.pixelSize.small; text: "100" }

    BarGroup {
        id: group
        spacing: 8
        padding: 8
        Repeater {
            // 값이 든 배열을 모델로 쓰면 숫자가 바뀔 때마다 게이지가 전부 다시 만들어져 깜빡인다. 개수만 모델로 한다
            model: root.items.length
            delegate: Row {
                id: cell
                required property int index
                readonly property var modelData: root.items[index]
                readonly property bool warn: modelData.value >= root.settings.warnAt
                spacing: 3
                anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                CircularProgress {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitSize: 22
                    lineWidth: Appearance.rounding.unsharpen
                    filled: Config.store.resourcesStyle === "filled"
                    value: cell.modelData.value / 100
                    colPrimary: cell.warn ? Appearance.colors.colError : Appearance.colors.colOnSecondaryContainer
                    colSecondary: Appearance.colors.colSecondaryContainer
                    MaterialSymbol {
                        anchors.centerIn: parent
                        text: cell.modelData.icon
                        iconSize: Appearance.font.pixelSize.normal - 2
                        fill: 1
                        font.weight: Font.DemiBold
                        color: Appearance.colors.colOnSecondaryContainer
                    }
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: numW.advanceWidth + 2
                    horizontalAlignment: Text.AlignRight
                    font.features: { "tnum": 1 }
                    text: Math.round(cell.modelData.value)
                    color: cell.warn ? Appearance.colors.colError : Appearance.colors.colOnLayer1
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "%"
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                }
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: runner.run()
    }

    // end4 ResourcesPopup: 자세한 사용량
    function gb(b) { return (b / 1073741824).toFixed(1) }
    HoverHandler { id: hover }
    HoverPopup {
        bar: root.bar
        anchorItem: root
        hovered: hover.hovered
        Column {
            spacing: 10
            width: 280
            Repeater {
                model: {
                    const m = mem.data || {}, v = m.virtual || {}, sw = m.swap || {}, c = cpu.data || {}, g = gpu.data || {}
                    const l = [
                        { i: "planner_review", t: "CPU", v: (c.percent || {}).total || 0,
                          d: ((c.freq || {}).current ? ((c.freq.current / 1000).toFixed(2) + " GHz \u2022 ") : "") + ((c.cores || {}).physical || 1) + "코어 " + ((c.cores || {}).total || 1) + "스레드" },
                        { i: "memory", t: "메모리", v: v.percent || 0, d: root.gb(v.used || 0) + " / " + root.gb(v.total || 0) + " GB" },
                        { i: "swap_vert", t: "스왑", v: sw.percent || 0, d: root.gb(sw.used || 0) + " / " + root.gb(sw.total || 0) + " GB" }
                    ]
                    if (gpu.available) l.push({ i: "developer_board", t: "GPU", v: g.utilization || 0,
                        d: (g.temp ? g.temp + "\u00b0C \u2022 " : "") + "VRAM " + root.gb(g.mem_used || 0) + " / " + root.gb(g.mem_total || 0) + " GB" })
                    return l
                }
                delegate: Column {
                    id: rrow
                    required property var modelData
                    width: 280
                    spacing: 4
                    Item {
                        width: parent.width; height: 20
                        Row {
                            spacing: 6
                            MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: rrow.modelData.i; iconSize: 18; fill: 1; color: Appearance.colors.colOnLayer0 }
                            StyledText { anchors.verticalCenter: parent.verticalCenter; text: rrow.modelData.t; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
                        }
                        StyledText { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: Math.round(rrow.modelData.v) + "%"
                            font.features: { "tnum": 1 }; color: rrow.modelData.v >= root.settings.warnAt ? Appearance.colors.colError : Appearance.colors.colOnLayer0 }
                    }
                    Rectangle {
                        width: parent.width; height: 6; radius: 3
                        color: Appearance.colors.colSecondaryContainer
                        Rectangle { width: parent.width * Math.min(1, rrow.modelData.v / 100); height: 6; radius: 3
                            color: rrow.modelData.v >= root.settings.warnAt ? Appearance.colors.colError : Appearance.colors.colPrimary
                            Behavior on width { NumberAnimation { duration: 300 } } }
                    }
                    StyledText { text: rrow.modelData.d; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
                }
            }
        }
    }
}

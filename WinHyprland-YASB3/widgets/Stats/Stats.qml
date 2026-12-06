// %USERPROFILE%\.config\yasb\widgets\Stats\Stats.qml
// WinHyprland - 시스템 사용량을 한 위젯에 (YASB 3 위젯)
//
//   [  12 Kbps ↓][   0 bps ↑]  [ 8% GPU][ 9% CPU][24% RAM]
//
// 칸마다 폭이 고정되어 있고 숫자는 오른쪽 정렬, 아이콘은 숫자 오른쪽에 있다.
// 숫자가 바뀌어도 아무것도 움직이지 않는다.
// 누르면 작업 관리자가 열린다.

import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar
import Yasb.Themes

Item {
    id: root

    component Settings: QtObject {
        required property Theme theme

        // 보일 칸과 순서: down, up, gpu, cpu, ram
        property var items: ["down", "up", "gpu", "cpu", "ram"]
        property int updateInterval: 2000
        // 칸 사이 간격, 숫자와 아이콘 사이 간격
        property int spacing: 12
        property int iconGap: 5
        property int iconSize: theme.bar.iconFont.pixelSize

        property color downColor: "#94e2d5"
        property color upColor: "#f5c2e7"
        property color gpuColor: "#a6e3a1"
        property color cpuColor: "#89b4fa"
        property color ramColor: "#f9e2af"
        // 80% 이상이면 이 색
        property color warnColor: theme.colors.critical
        property real warnAt: 80

        // 아이콘 (Segoe Fluent Icons)
        property string downIcon: "\ue896"
        property string upIcon: "\ue898"
        property string gpuIcon: "\uf211"
        property string cpuIcon: "\ueea1"
        property string ramIcon: "\ueea0"
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }

    CpuMonitor { id: cpu; updateInterval: root.settings.updateInterval }
    MemoryMonitor { id: memory; updateInterval: Math.max(1000, root.settings.updateInterval) }
    GpuMonitor { id: gpu; updateInterval: Math.max(2000, root.settings.updateInterval) }
    NetworkTrafficMonitor { id: net; updateInterval: 1000 }
    Process { id: taskManager; command: ["taskmgr.exe"] }

    // 초당 바이트 -> "12 Kbps", "1.5 Mbps"
    function speed(bytesPerSecond: real): string {
        let v = Math.max(0, bytesPerSecond * 8)
        const units = ["bps", "Kbps", "Mbps", "Gbps"]
        let i = 0
        while (v >= 1000 && i < units.length - 1) {
            v /= 1000
            i++
        }
        const n = i > 0 && v < 10 ? v.toFixed(1) : String(Math.round(v))
        return `${n} ${units[i]}`
    }

    function percent(value: real): string {
        return `${Math.round(Math.max(0, Math.min(100, value || 0)))}%`
    }

    readonly property real vram: gpu.data.mem_total > 0 ? gpu.data.mem_used / gpu.data.mem_total * 100 : 0

    // 칸 정의
    readonly property var cells: ({
        down: { text: speed(net.data.downloadRate), icon: settings.downIcon, color: settings.downColor,
            sample: "999 Kbps", tip: "다운로드", warn: false },
        up: { text: speed(net.data.uploadRate), icon: settings.upIcon, color: settings.upColor,
            sample: "999 Kbps", tip: "업로드", warn: false },
        gpu: { text: percent(gpu.data.utilization), icon: settings.gpuIcon, color: settings.gpuColor,
            sample: "100%", tip: `GPU ${percent(gpu.data.utilization)} · VRAM ${percent(vram)} · ${gpu.data.temp}°C`,
            warn: gpu.data.utilization >= settings.warnAt },
        cpu: { text: percent(cpu.data.percent.total), icon: settings.cpuIcon, color: settings.cpuColor,
            sample: "100%", tip: `CPU ${percent(cpu.data.percent.total)}`, warn: cpu.data.percent.total >= settings.warnAt },
        ram: { text: percent(memory.data.virtual.percent), icon: settings.ramIcon, color: settings.ramColor,
            sample: "100%", tip: `RAM ${percent(memory.data.virtual.percent)}`, warn: memory.data.virtual.percent >= settings.warnAt }
    })

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        height: root.height
        spacing: root.settings.spacing

        Repeater {
            model: root.settings.items

            delegate: Item {
                id: cell
                required property string modelData
                readonly property var info: root.cells[modelData] ?? { text: "", icon: "", color: "white", sample: "", tip: "", warn: false }

                width: valueText.width + root.settings.iconGap + iconText.width
                height: row.height

                TextMetrics {
                    id: sample
                    font: root.theme.bar.font
                    text: cell.info.sample
                }

                // 숫자: 고정 폭 안에서 오른쪽 정렬
                Label {
                    id: valueText
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.ceil(sample.advanceWidth) + 2
                    horizontalAlignment: Text.AlignRight
                    text: cell.info.text
                    color: cell.info.warn ? root.settings.warnColor : cell.info.color
                }

                // 아이콘: 숫자 오른쪽
                Text {
                    id: iconText
                    anchors.verticalCenter: parent.verticalCenter
                    x: valueText.width + root.settings.iconGap
                    text: cell.info.icon
                    color: cell.info.warn ? root.settings.warnColor : cell.info.color
                    font.family: root.theme.bar.iconFont.family
                    font.pixelSize: root.settings.iconSize
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: taskManager.start()
                    ToolTip.visible: containsMouse
                    ToolTip.delay: 400
                    ToolTip.text: cell.info.tip
                }
            }
        }
    }
}

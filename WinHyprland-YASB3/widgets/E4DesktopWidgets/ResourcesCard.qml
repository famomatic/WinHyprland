// end4-pC 배경 사용량: CPU / 메모리 / 배터리(없으면 디스크) 카드 세 장. 가로 420x120, 세로 132x384. GPL-3.0
import QtQuick
import Yasb
import "../../end4"

Item {
    id: root
    readonly property bool vertical: Config.store.desktopResourcesVertical
    implicitWidth: vertical ? 132 : 420
    implicitHeight: vertical ? 384 : 120

    CpuMonitor { id: cpu; updateInterval: 2000 }
    MemoryMonitor { id: mem; updateInterval: 3000 }
    BatteryMonitor { id: bat; updateInterval: 30000 }
    // 디스크 (C:) 사용률: 1분마다
    property real diskPct: 0
    Process {
        id: diskProc
        shell: false
        command: ["powershell.exe", "-NoProfile", "-WindowStyle", "Hidden", "-Command",
                  "$d=Get-PSDrive C; [math]::Round($d.Used*100/($d.Used+$d.Free))"]
        onFinished: { const v = parseFloat(String(diskProc.output).trim()); if (!isNaN(v)) root.diskPct = v }
    }
    Timer { interval: 60000; running: !bat.available; repeat: true; triggeredOnStart: true; onTriggered: diskProc.run() }

    readonly property var items: [
        { t: "CPU", i: "memory", v: (cpu.data && cpu.data.percent) ? cpu.data.percent.total : 0,
          tone: Appearance.colors.colPrimaryContainer, sc: Appearance.colors.colPrimary, shape: "Gem" },
        { t: "메모리", i: "memory_alt", v: (mem.data && mem.data.virtual) ? mem.data.virtual.percent : 0,
          tone: Appearance.colors.colSecondaryContainer, sc: Appearance.colors.colSecondary, shape: "Cookie4Sided" },
        bat.available
            ? { t: "배터리", i: "battery_full", v: bat.data ? (bat.data.percent || 0) : 0,
                tone: Appearance.colors.colTertiaryContainer, sc: Appearance.colors.colTertiary, shape: "Cookie12Sided" }
            : { t: "디스크", i: "hard_drive", v: root.diskPct,
                tone: Appearance.colors.colTertiaryContainer, sc: Appearance.colors.colTertiary, shape: "Cookie12Sided" }
    ]

    Grid {
        columns: root.vertical ? 1 : 3
        spacing: 12
        Repeater {
            // 모델을 값이 든 배열로 두면 숫자가 바뀔 때마다 카드가 전부 부서졌다 다시 만들어져 깜빡인다. 칸 수(3)만 모델로 하고 값은 따로 읽는다
            model: 3
            delegate: Card {
                id: c
                required property int index
                readonly property var modelData: root.items[index]
                width: 132; height: 120
                tone: modelData.tone
                ShapeIcon { anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 12; size: 38
                    shape: c.modelData.shape; color: c.modelData.sc; icon: c.modelData.i; iconColor: Appearance.colors.colOnPrimary }
                Column {
                    anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 14
                    StyledText { text: Math.round(c.modelData.v) + "%"; font.pixelSize: 30; font.weight: Font.Bold; font.features: { "tnum": 1 }
                        color: Appearance.colors.colOnPrimaryContainer }
                    StyledText { text: c.modelData.t; opacity: 0.6; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colOnPrimaryContainer }
                }
            }
        }
    }
}

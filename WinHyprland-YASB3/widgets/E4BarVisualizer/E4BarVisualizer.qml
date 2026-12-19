// end4 바 스펙트럼 (프리셋의 middleLayout "visualizer"): 워크스페이스 양옆의 가는 막대. 소리가 없으면 점으로 가라앉는다. GPL-3.0
// 원본처럼 두 개를 쓴다: 왼쪽은 이 위젯(저음이 왼쪽), 오른쪽은 E4BarVisualizerR (뒤집어서 저음이 오른쪽). 워크스페이스 기준 좌우 대칭.
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        // 값은 설정 앱 > 바 에서 바꾼다 (Config.store.barViz...)
        property int bands: Config.store.barVizBands
        property real tickWidth: Config.store.barVizWidth
        property real tickGap: Math.max(1, Config.store.barVizWidth)
        property real maxHeight: Config.store.barVizHeight
        property real minHeight: Math.max(2, Config.store.barVizWidth)
        property int sensitivity: Config.store.barVizSensitivity
    }
    required property BarBase bar
    // 원본의 mirrored: 두 번째 스펙트럼은 좌우를 뒤집는다
    property bool mirrored: false
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    visible: Config.store.barVisualizer
    implicitWidth: visible ? group.implicitWidth : 0
    implicitHeight: group.implicitHeight

    // 분석기는 맨 위 10% 칸이 늘 비므로 그만큼 더 분석하고, 비는 칸은 버린다. 소리 크기는 dB 눈금으로 편다
    readonly property int total: Math.ceil(root.settings.bands / 0.9)
    readonly property int skip: root.mirrored ? root.total - root.settings.bands : 0
    function level(i) {
        const L = lv.levels
        const k = i + root.skip
        if (!lv.playing || !L || L.length <= k) return 0
        const db = 20 * Math.log(Math.max(L[k], 1e-4)) / Math.LN10
        return Math.max(0, Math.min(1, (db + 60) / 54))
    }

    AudioLevels {
        id: lv
        source: Config.store.audioSource !== "" ? Config.store.audioSource : "auto"
        bands: root.total
        reverse: root.mirrored     // 뒤집으면 고음이 왼쪽, 저음이 오른쪽
        sensitivity: root.settings.sensitivity
        smoothness: 50
        // 기본값(50~12000Hz, 자동 이득)은 오른쪽이 비고 작은 소리도 피크를 찍는다. 가청 전체를 쓰고 자동 이득은 끈다
        freqMin: 20
        freqMax: 20000
        autoGain: false
        framerate: Math.max(10, Math.min(60, Config.store.barVizFps))
        // 소리가 날 때만 분석한다 (playing 은 분석을 꺼도 계속 갱신된다)
        running: root.visible && lv.playing
    }

    BarGroup {
        id: group
        padding: 10
        spacing: root.settings.tickGap
        Repeater {
            // 개수만 모델로 한다 (값이 든 배열을 모델로 쓰면 매 프레임 다시 만들어진다)
            model: root.settings.bands
            delegate: Rectangle {
                required property int index
                readonly property real v: root.level(index)
                anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                width: root.settings.tickWidth
                radius: width / 2
                height: root.settings.minHeight + v * (root.settings.maxHeight - root.settings.minHeight)
                color: Appearance.colors.colOnSecondaryContainer
                opacity: 0.45 + 0.55 * v
                Behavior on height { NumberAnimation { duration: 70 } }
            }
        }
    }
}

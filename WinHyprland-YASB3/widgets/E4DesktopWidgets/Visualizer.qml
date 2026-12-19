// end4-pC 배경 소리 시각화. bars(기본, 화면 너비 바닥, 240 높이) / mirror / dots / aurora (화면 너비, 높이 설정) / ring (고리, 가운데 앨범 그림).
// 원본의 셰이더 스타일(aurora, dots, mirror, ring)은 같은 색 조합으로 비슷하게 그린다. 소리가 1초쯤 없으면 사라진다. GPL-3.0
import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import Yasb
import "../../end4"

Item {
    id: root
    property string style: Config.store.desktopVisualizerStyle
    NowPlaying { id: np; positionInterval: 5000 }
    property var player: np
    readonly property bool ring: style === "ring"
    readonly property real fullW: root.Screen.width / Math.max(0.1, GlobalStates.deskScale)
    readonly property int ringSize: Config.store.desktopVisualizerRing
    readonly property int areaH: Config.store.desktopVisualizerHeight
    implicitWidth: ring ? ringSize : Math.max(360, fullW)
    implicitHeight: ring ? ringSize : areaH

    // 그릴 막대 수와 소리 분석 칸 수는 따로 (분석 칸은 64개로 묶어 둔다)
    readonly property int bands: ring ? 72 : style === "bars" ? Math.min(160, Math.floor(implicitWidth / 12)) : style === "dots" ? Math.min(96, Math.floor(implicitWidth / 24)) : 64
    readonly property int levelBands: Math.max(16, Math.min(128, bands))
    AudioLevels {
        id: lv
        source: Config.store.audioSource !== "" ? Config.store.audioSource : "auto"
        bands: root.levelBands
        framerate: Math.max(10, Math.min(60, Config.store.desktopVisualizerFps))
        running: root.visible && !root.kick
        // 기본값(50~12000Hz, 자동 이득)은 오른쪽이 비고 작은 소리도 피크를 찍는다. 가청 전체를 쓰고 자동 이득은 끈다
        freqMin: 20
        freqMax: 20000
        autoGain: false
        // 설정 앱 값(0.5~3)을 서비스 값(0~100, 50 이 보통)으로 바꾼다
        sensitivity: Math.max(0, Math.min(100, Math.round(Config.store.desktopVisualizerSensitivity * 40)))
        smoothness: 35
    }
    // 막대 수·민감도·갱신 속도가 실행 중에 바뀌면(프리셋 전환) 소리 입력이 멈춘 채 남는 일이 있어, 잠깐 껐다 켠다.
    // 또 음악이 재생 중인데 값이 한참 0 이면 같은 방식으로 다시 시작한다
    property bool kick: false
    Timer { id: kickOff; interval: 250; onTriggered: root.kick = false }
    function restartInput() { if (!root.visible) return; root.kick = true; kickOff.restart() }
    Timer { id: kickDebounce; interval: 400; onTriggered: root.restartInput() }
    Connections { target: lv
        function onBandsChanged() { kickDebounce.restart() }
        function onSensitivityChanged() { kickDebounce.restart() }
        function onFramerateChanged() { kickDebounce.restart() } }
    // 진단용 (원인 찾으면 지운다): 단계마다 시각을 남긴다
    function dbg(m) { console.warn("VIZDBG " + new Date().toISOString().substr(11, 12) + " " + m + " vis=" + root.visible + " run=" + lv.running + " play=" + lv.playing + " bands=" + lv.bands + " np=" + np.playing) }
    Connections { target: lv
        function onRunningChanged() { root.dbg("running") }
        function onPlayingChanged() { root.dbg("playing") } }
    onVisibleChanged: dbg("visible")
    Component.onCompleted: dbg("created")
    Component.onDestruction: dbg("destroyed")
    onKickChanged: dbg("kick " + kick)
    property int idleTicks: 0
    Timer {
        interval: 1000; repeat: true; running: root.visible && np.playing && !lv.playing
        onTriggered: { root.idleTicks++; if (root.idleTicks >= 5) { root.idleTicks = 0; root.restartInput() } }
        onRunningChanged: if (!running) root.idleTicks = 0
    }
    // 분석 칸 사이를 선형으로 이어서 계단 없이 부드럽게
    // 주파수 영역 보정: 위쪽 분석 칸 일부(freqSpan 밖)는 소리가 거의 없어 버리고 나머지를 화면 전체에 편다.
    // 분석 값은 선형이라 작은 소리가 0 에 붙으므로 dB 눈금(dbFloor~dbCeil)으로 바꿔 그린다.
    // 위쪽으로 갈수록 dB 를 더해(highTilt) 고음이 묻히지 않게 한다
    readonly property real freqSpan: 0.9
    readonly property real highTilt: 0
    readonly property real dbFloor: -60
    readonly property real dbCeil: -6
    function lvl(i) {
        const L = lv.levels
        if (!L || L.length === 0) return 0
        const n = Math.max(1, root.bands - 1)
        const t = Math.max(0, Math.min(1, i / n))
        const pos = t * (L.length - 1) * root.freqSpan
        const lo = Math.floor(pos), hi = Math.min(L.length - 1, lo + 1), f = pos - lo
        const g = (k) => Math.max(0, Math.min(1, L[k]))
        const raw = g(lo) * (1 - f) + g(hi) * f
        const db = 20 * Math.log(Math.max(raw, 1e-4)) / Math.LN10 + root.highTilt * t
        return Math.max(0, Math.min(1, (db - root.dbFloor) / (root.dbCeil - root.dbFloor)))
    }
    readonly property var tones: style === "aurora" ? [Appearance.colors.colPrimary, Appearance.colors.colTertiary, Appearance.colors.colSecondary]
        : style === "dots" ? [Appearance.colors.colOnSurface, Appearance.colors.colPrimary, Appearance.colors.colError]
        : style === "ring" ? [Appearance.colors.colPrimary, Appearance.colors.colTertiary, Appearance.colors.colPrimaryContainer]
        : [Appearance.colors.colPrimary, Appearance.colors.colPrimaryContainer, Appearance.colors.colTertiary]
    // 소리가 없으면 천천히 사라진다
    opacity: lv.playing ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 700 } }

    // ---- bars: 4px 막대, 8px 사이, 최대 220
    Row {
        visible: root.style === "bars"
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8
        Repeater {
            model: root.style === "bars" ? root.bands : 0
            delegate: Rectangle {
                required property int index
                readonly property real v: root.lvl(index)
                anchors.bottom: parent.bottom
                width: 4
                height: 4 + v * (root.height - 8)
                radius: 2
                antialiasing: true
                color: Qt.tint(Appearance.colors.colPrimaryContainer, Qt.alpha(Appearance.colors.colPrimary, Math.min(1, 0.3 + v)))
            }
        }
    }

    // ---- mirror: 가운데 선에서 위아래로
    Row {
        visible: root.style === "mirror"
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        readonly property real bw: (root.width - (root.bands - 1) * 6) / root.bands
        spacing: 6
        Repeater {
            model: root.style === "mirror" ? root.bands : 0
            delegate: Rectangle {
                required property int index
                readonly property real v: root.lvl(index)
                anchors.verticalCenter: parent.verticalCenter
                width: parent.bw
                height: 4 + v * (root.height - 8)
                radius: width / 2
                antialiasing: true
                gradient: Gradient {
                    GradientStop { position: 0; color: root.tones[2] }
                    GradientStop { position: 0.5; color: root.tones[0] }
                    GradientStop { position: 1; color: root.tones[2] }
                }
                opacity: 0.6 + 0.4 * v
            }
        }
    }

    // ---- dots: 점 기둥 (아래 글자색, 가운데 주색, 위 빨강)
    Row {
        visible: root.style === "dots"
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: (root.implicitWidth - root.bands * 10) / Math.max(1, root.bands - 1)
        readonly property int rows: Math.max(4, Math.floor(root.height / 16))
        Repeater {
            model: root.style === "dots" ? root.bands : 0
            delegate: Column {
                id: dcol
                required property int index
                readonly property int n: Math.round(root.lvl(index) * parent.rows)
                anchors.bottom: parent.bottom
                spacing: 6
                Repeater {
                    model: dcol.n
                    delegate: Rectangle {
                        required property int index
                        readonly property real pos: 1 - index / Math.max(1, dcol.n)          // 위쪽일수록 0
                        readonly property real h: (dcol.n - index) / parent.parent.rows        // 바닥에서 높이 비율
                        width: 10; height: 10; radius: 5
                        antialiasing: true
                        color: h > 0.8 ? root.tones[2] : h > 0.45 ? root.tones[1] : root.tones[0]
                    }
                }
            }
        }
    }

    // ---- aurora: 세 색 빛 물결을 흐리게 겹친다
    Item {
        visible: root.style === "aurora"
        anchors.fill: parent
        Repeater {
            model: root.style === "aurora" ? 3 : 0
            delegate: Item {
                id: band
                required property int index
                anchors.fill: parent
                Shape {
                    id: wave
                    anchors.fill: parent
                    visible: false
                    layer.enabled: true; layer.smooth: true
                    layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
                    ShapePath {
                        strokeWidth: 0
                        strokeColor: "transparent"
                        fillGradient: LinearGradient {
                            x1: 0; y1: 0; x2: 0; y2: root.height
                            GradientStop { position: 0; color: Qt.alpha(root.tones[band.index], 0.0) }
                            GradientStop { position: 0.5; color: Qt.alpha(root.tones[band.index], 0.7) }
                            GradientStop { position: 1; color: Qt.alpha(root.tones[band.index], 0.9) }
                        }
                        PathPolyline {
                            path: {
                                const pts = [Qt.point(0, root.height)]
                                const n = root.bands, off = band.index * 7
                                for (let i = 0; i < n; i++) {
                                    const v = root.lvl((i + off) % n)
                                    pts.push(Qt.point(i / (n - 1) * root.width, root.height - 10 - v * (root.height - 20) * (1 - band.index * 0.2)))
                                }
                                pts.push(Qt.point(root.width, root.height))
                                return pts
                            }
                        }
                    }
                }
                MultiEffect { anchors.fill: parent; source: wave; blurEnabled: true; blur: 1; blurMax: 48; opacity: 0.75 }
            }
        }
    }

    // ---- ring: 고리 둘레 막대 + 가운데 앨범 그림
    Item {
        visible: root.ring
        anchors.fill: parent
        readonly property real r: root.ringSize * 0.32
        ShapedImage {
            anchors.centerIn: parent
            width: parent.r * 1.7; height: width
            shape: "Circle"
            source: root.player && root.player.available ? String(root.player.thumbnail || "") : ""
            fallback: root.tones[2]
        }
        Repeater {
            model: root.ring ? root.bands : 0
            delegate: Item {
                required property int index
                x: root.width / 2; y: root.height / 2
                rotation: index / root.bands * 360
                Rectangle {
                    x: -width / 2
                    y: -parent.parent.r - height
                    width: Math.max(3, root.ringSize * Math.PI / root.bands * 0.3)
                    radius: width / 2
                    height: 4 + root.lvl(index) * root.ringSize * 0.16
                    antialiasing: true
                    color: Qt.tint(root.tones[0], Qt.alpha(root.tones[1], index / root.bands))
                }
            }
        }
    }
}

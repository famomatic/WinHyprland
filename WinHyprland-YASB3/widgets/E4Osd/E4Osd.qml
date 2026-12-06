// end4 OnScreenDisplay 의 YASB 이식본: 볼륨 / 마이크 / 밝기가 바뀌면 화면 위 가운데에 잠깐 알약을 띄운다. GPL-3.0
// config.yaml 바의 hidden 자리에 넣는다. 소리·마이크는 주 모니터에만, 밝기는 바뀐 모니터에 뜬다.
// 포커스를 가져가지 않고, 바가 숨어 있을 때(전체 화면 게임)는 띄우지 않는다.
// (마우스 통과 기능은 화면 모서리에서 YASB 를 꺼지게 한 의심이 있어 쓰지 않는다. 1초만 떠 있다)
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property bool showVolume: true
        property bool showMic: true
        property bool showBrightness: true
        // 바 아래로 띄우는 간격
        property int gap: 8
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0
    readonly property bool barShown: root.Window.window ? root.Window.window.visible : false

    AudioOutput { id: speaker }
    AudioInput { id: mic }
    DisplayBrightness { id: bright; window: root.Window.window }

    // 시작 직후 처음 읽히는 값으로는 띄우지 않는다
    property bool primed: false
    Timer {
        interval: 2500; running: true
        onTriggered: {
            root.lastVolume = speaker.volume + "/" + speaker.muted
            root.lastMic = mic.volume + "/" + mic.muted
            root.lastBright = String(bright.brightness)
            root.primed = true
        }
    }

    property string kind: "volume"   // volume | mic | brightness
    readonly property real value: kind === "volume" ? speaker.volume / 100 : kind === "mic" ? mic.volume / 100 : bright.brightness / 100
    readonly property bool muted: kind === "volume" ? speaker.muted : kind === "mic" ? mic.muted : false
    readonly property string icon: {
        if (kind === "brightness") return "brightness_medium"
        if (kind === "mic") return mic.muted ? "mic_off" : "mic"
        if (speaker.muted || speaker.volume === 0) return "volume_off"
        return speaker.volume < 34 ? "volume_mute" : speaker.volume < 67 ? "volume_down" : "volume_up"
    }

    function trigger(k, needPrimary) {
        if (!primed || !barShown) return
        if (needPrimary && !primary) return
        kind = k
        place()
        closeTimer.stop()
        osdWin.visible = true
        osdWin.shown = true
        hideTimer.restart()
    }
    function place() {
        const s = root.Screen
        osdWin.x = Math.round(s.virtualX + (s.width - osdWin.width) / 2)
        osdWin.y = Math.round(root.bar.mapToGlobal(0, root.bar.height).y + settings.gap)
    }

    // 값이 실제로 바뀐 경우에만 띄운다 (장치 전환·주기적 갱신으로 같은 값이 다시 와도 무시)
    property string lastVolume: ""
    property string lastMic: ""
    property string lastBright: ""
    Connections {
        target: speaker
        function onVolumeChanged() {
            const v = speaker.volume + "/" + speaker.muted
            if (v === root.lastVolume) return
            root.lastVolume = v
            if (root.settings.showVolume) root.trigger("volume", true)
        }
    }
    Connections {
        target: mic
        function onVolumeChanged() {
            const v = mic.volume + "/" + mic.muted
            if (v === root.lastMic) return
            root.lastMic = v
            if (root.settings.showMic) root.trigger("mic", true)
        }
    }
    Connections {
        target: bright
        function onChanged() {
            const v = String(bright.brightness)
            if (v === root.lastBright) return
            root.lastBright = v
            if (root.settings.showBrightness && bright.available) root.trigger("brightness", false)
        }
    }

    Timer {
        id: hideTimer
        interval: Config.store.osdTimeout
        onTriggered: { osdWin.shown = false; closeTimer.restart() }
    }
    // 사라지는 애니메이션이 끝난 뒤 창을 닫는다
    Timer {
        id: closeTimer
        interval: 300
        onTriggered: if (!osdWin.shown) osdWin.visible = false
    }

    Window {
        id: osdWin
        property bool shown: false
        visible: false
        transientParent: null
        title: "end4 OSD"
        width: indicator.implicitWidth
        height: indicator.implicitHeight + 16
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
            | Qt.WindowDoesNotAcceptFocus

        OsdIndicator {
            id: indicator
            width: parent.width
            y: osdWin.shown ? 0 : -16
            opacity: osdWin.shown ? 1 : 0
            value: root.value
            icon: root.icon
            muted: root.muted
            Behavior on y { NumberAnimation { duration: Appearance.animation.elementMoveEnter.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve } }
            Behavior on opacity { NumberAnimation { duration: Appearance.animation.elementMoveFast.duration } }
        }
    }
}

// end4 ScreenCorners 의 YASB 이식본: 화면 네 모서리를 둥글게 보이게 한다. GPL-3.0
// hug 바일 때 위쪽 두 모서리는 바 아래에 바 색으로 붙어 end4 처럼 바가 둥글게 이어져 보인다.
// 전체 화면 게임 중(바가 숨을 때)에는 사라진다. 모든 모니터에 뜬다.
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property bool bottomCorners: true
        property bool topCorners: true
        // 모서리에서 마우스가 아래 창으로 통과하게 한다. 이 기능(WindowTransparentForInput)이 일부 환경에서
        // YASB 를 꺼지게 해서 기본은 끔. 모서리 23px 안의 클릭만 막힌다.
        property bool clickThrough: false
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool barShown: root.Window.window ? root.Window.window.visible : false
    // 바가 다 만들어진 뒤에 모서리 창을 띄운다 (YASB 시작 중에 창을 만들지 않도록)
    property bool ready: false
    Timer { interval: 2000; running: true; onTriggered: root.ready = true }
    readonly property bool on: ready && Config.store.screenCorners && barShown
    readonly property real r: Appearance.rounding.screenRounding
    readonly property bool hug: Config.store.barStyle === "hug" && Config.store.barShowBackground

    // 화면 좌표 (바 창이 놓인 화면)
    readonly property real sx: root.Screen.virtualX
    readonly property real sy: root.Screen.virtualY
    readonly property real sw: root.Screen.width
    readonly property real sh: root.Screen.height
    // hug 바는 화면 맨 위에 여백 없이 붙어 있으므로 바 아래 = 화면 위 + 바 두께
    // (바의 등장 애니메이션 중에는 실제 위치가 흔들리므로 계산값을 쓴다)
    readonly property real barBottom: sy + root.bar.height

    // ---------------------------------------------------------------- 화면 테두리 (end4 ScreenFrame)
    // 바 색의 얇은 띠를 화면 왼쪽·오른쪽·아래(바가 붙어 있지 않으면 위도)에 두른다
    readonly property real ft: Config.store.screenFrame ? Config.store.screenFrameThickness : 0
    Repeater {
        model: 4   // 0 왼쪽, 1 오른쪽, 2 아래, 3 위
        delegate: Item {
            id: strip
            required property int index
            Window {
                visible: root.on && Config.store.screenFrame && (strip.index !== 3 || !root.hug)
                transientParent: null
                title: "end4 Frame"
                color: Appearance.colors.colLayer0
                flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
                    | Qt.WindowDoesNotAcceptFocus | (root.settings.clickThrough ? Qt.WindowTransparentForInput : 0)
                readonly property real topY: root.hug ? root.barBottom : root.sy
                x: strip.index === 1 ? root.sx + root.sw - root.ft : root.sx
                y: strip.index === 2 ? root.sy + root.sh - root.ft : strip.index === 3 ? root.sy : topY
                width: strip.index < 2 ? Math.max(1, root.ft) : root.sw
                height: strip.index < 2 ? Math.max(1, root.sy + root.sh - topY) : Math.max(1, root.ft)
            }
        }
    }

    Repeater {
        model: 4
        delegate: Item {
            id: slot
            required property int index
            readonly property bool isTop: index < 2
            readonly property bool isLeft: index === 0 || index === 2
            Window {
                visible: root.on && (slot.isTop ? root.settings.topCorners : root.settings.bottomCorners)
                transientParent: null
                title: "end4 Corner"
                color: "transparent"
                flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
                    | Qt.WindowDoesNotAcceptFocus | (root.settings.clickThrough ? Qt.WindowTransparentForInput : 0)
                width: root.r
                height: root.r
                // 테두리를 켜면 모서리를 테두리 안쪽으로
                x: slot.isLeft ? root.sx + root.ft : root.sx + root.sw - root.r - root.ft
                y: slot.isTop ? (root.hug ? root.barBottom : root.sy + root.ft) : root.sy + root.sh - root.r - root.ft
                RoundCorner {
                    anchors.fill: parent
                    size: root.r
                    corner: slot.index
                    color: (slot.isTop && root.hug) || Config.store.screenFrame ? Appearance.colors.colLayer0 : "#000000"
                }
            }
        }
    }
}

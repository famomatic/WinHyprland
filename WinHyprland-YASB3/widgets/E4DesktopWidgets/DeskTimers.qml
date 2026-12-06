// end4-pC 배경 타이머: 집중 타이머 / 스톱워치 / 카운트다운 카드 세 장. 가로 420x120, 세로 132x384. GPL-3.0
// 오른쪽 위 모양 단추: 시작·멈춤. 오른쪽 클릭: 처음으로. 카운트다운은 +1분, +5분 단추로 시간을 더한다.
import QtQuick
import Yasb
import "../../end4"

Item {
    id: root
    readonly property bool vertical: Config.store.desktopTimersVertical
    implicitWidth: vertical ? 132 : 420
    implicitHeight: vertical ? 384 : 120

    function mmss(s) { s = Math.max(0, Math.round(s)); const m = Math.floor(s / 60); return (m < 10 ? "0" : "") + m + ":" + ("0" + (s % 60)).slice(-2) }

    // 집중 타이머
    property bool pomoRun: false
    property bool pomoBreak: false
    property int pomoLeft: Config.store.pomodoroFocus * 60
    property int pomoCount: 0
    // 스톱워치
    property bool swRun: false
    property real swBase: 0
    property real swStart: 0
    property real swNow: 0
    readonly property real swSec: swBase + (swRun ? (swNow - swStart) / 1000 : 0)
    // 카운트다운
    property bool cdRun: false
    property int cdLeft: 0

    // 틱 횟수가 아니라 실제 흐른 시간으로 줄인다 (절전이나 지연이 있어도 시간이 밀리지 않게)
    property real lastTick: 0
    readonly property bool ticking: pomoRun || cdRun
    onTickingChanged: if (ticking) lastTick = Date.now()
    Timer {
        interval: 1000; repeat: true; running: root.pomoRun || root.cdRun
        onTriggered: {
            const nowMs = Date.now()
            const dt = Math.max(1, Math.round((nowMs - root.lastTick) / 1000))
            root.lastTick = nowMs
            if (root.pomoRun) {
                root.pomoLeft -= dt
                if (root.pomoLeft <= 0) {
                    // 절전 등으로 한 틱에 여러 단계가 지났으면 넘친 시간을 다음 단계에서 빼며 끝까지 넘긴다 (알림은 마지막 한 번만)
                    for (let i = 0; i < 100 && root.pomoLeft <= 0; i++) {
                        if (!root.pomoBreak) root.pomoCount++
                        root.pomoBreak = !root.pomoBreak
                        root.pomoLeft += Math.max(60, (root.pomoBreak ? Config.store.pomodoroBreak : Config.store.pomodoroFocus) * 60)
                    }
                    Notifier.toast("집중 타이머", root.pomoBreak ? "쉴 시간이에요" : "다시 집중할 시간이에요")
                }
            }
            if (root.cdRun) {
                root.cdLeft -= dt
                if (root.cdLeft <= 0) { root.cdLeft = 0; root.cdRun = false; Notifier.toast("타이머", "카운트다운이 끝났어요") }
            }
        }
    }
    Timer { interval: 200; repeat: true; running: root.swRun; onTriggered: root.swNow = Date.now() }

    readonly property var cards: [
        { k: "pomo", tone: Appearance.colors.colTertiaryContainer, sc: Appearance.colors.colTertiary, shape: "Cookie9Sided" },
        { k: "sw", tone: Appearance.colors.colSecondaryContainer, sc: Appearance.colors.colSecondary, shape: "Cookie6Sided" },
        { k: "cd", tone: Appearance.colors.colPrimaryContainer, sc: Appearance.colors.colPrimary, shape: "Cookie12Sided" }
    ]
    function running(k) { return k === "pomo" ? pomoRun : k === "sw" ? swRun : cdRun }
    function toggle(k) {
        if (k === "pomo") pomoRun = !pomoRun
        else if (k === "sw") { if (swRun) { swBase = swSec; swRun = false } else { swStart = Date.now(); swNow = swStart; swRun = true } }
        else if (cdLeft > 0) cdRun = !cdRun
    }
    function reset(k) {
        if (k === "pomo") { pomoRun = false; pomoBreak = false; pomoLeft = Config.store.pomodoroFocus * 60 }
        else if (k === "sw") { swRun = false; swBase = 0 }
        else { cdRun = false; cdLeft = 0 }
    }

    Grid {
        columns: root.vertical ? 1 : 3
        spacing: 12
        Repeater {
            // cards 는 테마 색을 담고 있어서 모델로 쓰면 테마가 바뀌는 동안 매 프레임 카드가 다시 만들어진다. 개수만 모델로 한다
            model: root.cards.length
            delegate: Card {
                id: c
                required property int index
                readonly property var modelData: root.cards[index]
                width: 132; height: 120
                tone: modelData.tone
                Item {
                    anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 10
                    width: 40; height: 40
                    ShapeIcon { anchors.fill: parent; size: 40; shape: c.modelData.shape; color: c.modelData.sc; iconColor: Appearance.colors.colOnPrimary
                        icon: root.running(c.modelData.k) ? "pause" : (c.modelData.k === "pomo" ? "timer" : c.modelData.k === "sw" ? "play_arrow" : "hourglass_top") }
                    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (e) => e.button === Qt.RightButton ? root.reset(c.modelData.k) : root.toggle(c.modelData.k) }
                }
                Column {
                    anchors.left: parent.left; anchors.leftMargin: 14
                    anchors.bottom: parent.bottom; anchors.bottomMargin: c.modelData.k === "cd" ? 38 : 14
                    StyledText {
                        text: c.modelData.k === "pomo" ? root.mmss(root.pomoLeft) : c.modelData.k === "sw" ? root.mmss(root.swSec) : root.mmss(root.cdLeft)
                        font.pixelSize: 26; font.weight: Font.Bold; font.features: { "tnum": 1 }
                        color: Appearance.colors.colOnPrimaryContainer
                    }
                    StyledText {
                        visible: c.modelData.k !== "cd"
                        text: c.modelData.k === "pomo" ? (root.pomoBreak ? "쉬는 중" : "집중 · " + root.pomoCount + "회") : c.modelData.k === "sw" ? "스톱워치" : "카운트다운"
                        opacity: 0.6; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colOnPrimaryContainer
                    }
                }
                Row {
                    visible: c.modelData.k === "cd"
                    anchors.left: parent.left; anchors.leftMargin: 10
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 10
                    spacing: 6
                    Repeater {
                        model: [1, 5]
                        delegate: RippleButton {
                            id: addBtn
                            required property int modelData
                            implicitWidth: 50; implicitHeight: 24; buttonRadius: 12
                            colBackground: ColorUtils.transparentize(Appearance.colors.colPrimary, 0.75)
                            colBackgroundHover: ColorUtils.transparentize(Appearance.colors.colPrimary, 0.6)
                            onClicked: root.cdLeft += modelData * 60
                            StyledText { anchors.centerIn: parent; text: "+" + addBtn.modelData + "분"; font.pixelSize: Appearance.font.pixelSize.smallest + 1
                                font.weight: Font.DemiBold; color: Appearance.colors.colOnPrimaryContainer }
                        }
                    }
                }
            }
        }
    }
}

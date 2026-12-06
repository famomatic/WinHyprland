// end4 PomodoroWidget + Stopwatch: 집중 타이머(집중/휴식 자동 전환, 끝나면 Windows 알림)와 스톱워치. GPL-3.0
import QtQuick
import Yasb

Item {
    id: root
    property int mode: 0   // 0 집중 타이머, 1 스톱워치

    // 집중 타이머 (집중 25분 -> 휴식 5분 반복)
    property bool focusPhase: true
    property bool pRunning: false
    readonly property int pTotal: (focusPhase ? Config.store.pomodoroFocus : Config.store.pomodoroBreak) * 60
    property int pLeft: Config.store.pomodoroFocus * 60
    property int cycles: 0
    // 틱 횟수가 아니라 실제 흐른 시간으로 줄인다 (절전이나 지연이 있어도 시간이 밀리지 않게)
    property real pLast: 0
    onPRunningChanged: if (pRunning) pLast = Date.now()
    Timer {
        interval: 1000; repeat: true; running: root.pRunning
        onTriggered: {
            const nowMs = Date.now()
            const dt = Math.max(1, Math.round((nowMs - root.pLast) / 1000))
            root.pLast = nowMs
            root.pLeft -= dt
            if (root.pLeft <= 0) {
                // 절전 등으로 한 틱에 여러 단계가 지났으면 넘친 시간을 다음 단계에서 빼며 끝까지 넘긴다 (알림은 마지막 한 번만)
                let ended = root.focusPhase
                for (let i = 0; i < 100 && root.pLeft <= 0; i++) {
                    if (root.focusPhase) root.cycles += 1
                    ended = root.focusPhase
                    root.focusPhase = !root.focusPhase
                    root.pLeft += Math.max(60, root.pTotal)
                }
                Notifier.toast(ended ? "집중 끝" : "휴식 끝", ended ? "잠깐 쉬어요" : "다시 집중할 시간이에요")
                Notifier.playSound()
            }
        }
    }
    function pReset() { pRunning = false; focusPhase = true; pLeft = Config.store.pomodoroFocus * 60 }

    // 스톱워치
    property bool sRunning: false
    property real sStart: 0
    property real sAcc: 0
    property real sNow: 0
    readonly property real sElapsed: sAcc + (sRunning ? sNow - sStart : 0)
    Timer { interval: 50; repeat: true; running: root.sRunning; onTriggered: root.sNow = Date.now() }
    function sToggle() {
        if (sRunning) { sAcc += Date.now() - sStart; sRunning = false }
        else { sStart = Date.now(); sNow = sStart; sRunning = true }
    }
    function sReset() { sRunning = false; sAcc = 0 }

    function mmss(sec) { const m = Math.floor(sec / 60), s = Math.floor(sec % 60); return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s }

    // 모드 칩
    Row {
        id: chips
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6
        Repeater {
            model: [{ t: "집중 타이머", i: "timer" }, { t: "스톱워치", i: "timer_play" }]
            delegate: RippleButton {
                id: chip
                required property var modelData
                required property int index
                toggled: root.mode === index
                implicitHeight: 32
                implicitWidth: chipRow.implicitWidth + 24
                buttonRadius: 16
                colBackground: Appearance.colors.colLayer2
                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                onClicked: root.mode = index
                Row {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: 4
                    MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: chip.modelData.i; iconSize: 18; color: Appearance.colors.colOnSecondaryContainer }
                    StyledText { anchors.verticalCenter: parent.verticalCenter; text: chip.modelData.t; color: Appearance.colors.colOnSecondaryContainer }
                }
            }
        }
    }

    CircularProgress {
        id: ring
        anchors.horizontalCenter: parent.horizontalCenter
        y: chips.height + 12
        implicitSize: Math.min(parent.width, parent.height - chips.height - 70)
        lineWidth: 8
        value: root.mode === 0 ? root.pLeft / Math.max(1, root.pTotal) : (root.sElapsed / 1000 % 60) / 60
        colPrimary: root.mode === 0 && !root.focusPhase ? Appearance.colors.colTertiary : Appearance.colors.colPrimary
        colSecondary: Appearance.colors.colSecondaryContainer
        Column {
            anchors.centerIn: parent
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.mode === 0 ? root.mmss(root.pLeft)
                    : root.mmss(root.sElapsed / 1000) + "." + Math.floor(root.sElapsed / 100 % 10)
                font.pixelSize: Math.round(ring.width * 0.2)
                font.features: { "tnum": 1 }
                color: Appearance.colors.colOnLayer1
            }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.mode === 0
                text: (root.focusPhase ? "집중" : "휴식") + " • " + root.cycles + "회"
                color: Appearance.colors.colSubtext
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        spacing: 10
        RippleButton {
            implicitWidth: 96; implicitHeight: 40; buttonRadius: 20
            colBackground: Appearance.colors.colPrimary
            colBackgroundHover: Appearance.colors.colPrimaryHover
            onClicked: { if (root.mode === 0) root.pRunning = !root.pRunning; else root.sToggle() }
            Row {
                anchors.centerIn: parent; spacing: 4
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; fill: 1; iconSize: 20; color: Appearance.colors.colOnPrimary
                    text: (root.mode === 0 ? root.pRunning : root.sRunning) ? "pause" : "play_arrow" }
                StyledText { anchors.verticalCenter: parent.verticalCenter; color: Appearance.colors.colOnPrimary
                    text: (root.mode === 0 ? root.pRunning : root.sRunning) ? "정지" : "시작" }
            }
        }
        RippleButton {
            implicitWidth: 96; implicitHeight: 40; buttonRadius: 20
            colBackground: Appearance.colors.colLayer2
            colBackgroundHover: Appearance.colors.colLayer2Hover
            onClicked: { if (root.mode === 0) root.pReset(); else root.sReset() }
            Row {
                anchors.centerIn: parent; spacing: 4
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "restart_alt"; iconSize: 20; color: Appearance.colors.colOnLayer2 }
                StyledText { anchors.verticalCenter: parent.verticalCenter; text: "초기화"; color: Appearance.colors.colOnLayer2 }
            }
        }
    }
}

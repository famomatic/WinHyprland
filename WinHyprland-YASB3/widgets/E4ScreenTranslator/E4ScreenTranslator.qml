// end4 ScreenTranslator 의 YASB 이식본: 화면에서 영역을 끌어 고르면 글자를 읽어(Windows OCR) 번역한다. GPL-3.0
// 단축키(기본 Ctrl+Alt+X). 번역 언어는 왼쪽 사이드바 번역 페이지의 "받을 언어"를 따른다.
// 글자 읽기는 helpers\ocr-region.ps1 (Windows 기본 OCR, 설치된 언어로 읽음).
import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property string hotkey: "ctrl+alt+x"
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    implicitWidth: 0
    implicitHeight: 0
    readonly property bool primary: root.Screen.virtualX === 0 && root.Screen.virtualY === 0

    Instantiator {
        model: root.primary && root.settings.hotkey !== "" ? 1 : 0
        delegate: Hotkey { keys: root.settings.hotkey; onActivated: root.start() }
    }

    property string original: ""
    property string translated: ""
    property string status: ""
    property rect sel: Qt.rect(0, 0, 0, 0)

    Process {
        id: ocr
        shell: false
        format: "json"
        timeout: 30000
        onFinished: {
            const d = ocr.data || {}
            if (!d.ok) { root.status = "글자를 못 읽었어요: " + (d.error || ""); return }
            root.original = String(d.text || "").trim()
            if (root.original === "") { root.status = "글자가 없어요"; return }
            root.translate()
        }
        onFailed: (error) => root.status = "글자를 못 읽었어요: " + error
    }
    function translate() {
        status = "번역 중..."
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE) return
            try { const d = JSON.parse(x.responseText); root.translated = (d[0] || []).map(p => p[0] || "").join(""); root.status = "" }
            catch (e) { root.status = "번역하지 못했어요 (" + x.status + ")" }
        }
        x.open("GET", "https://translate.googleapis.com/translate_a/single?client=gtx&dt=t&sl=auto&tl=" + encodeURIComponent(Config.store.translatorTarget)
            + "&q=" + encodeURIComponent(original.replace(/\n/g, " ")))
        x.send()
    }

    // 1) 고르기 화면
    function start() {
        const s = root.Screen
        picker.x = s.virtualX; picker.y = s.virtualY; picker.width = s.width; picker.height = s.height
        sel = Qt.rect(0, 0, 0, 0)
        picker.visible = true
        picker.requestActivate()
    }
    function finish() {
        picker.visible = false
        if (sel.width < 8 || sel.height < 8) return
        const s = root.Screen
        const dpr = s.devicePixelRatio
        original = ""; translated = ""; status = "글자 읽는 중..."
        // 결과 창을 고른 영역 아래(또는 위)에
        result.x = Math.round(Math.min(s.virtualX + sel.x, s.virtualX + s.width - result.width - 8))
        const below = sel.y + sel.height + 10
        result.y = Math.round(s.virtualY + (below + 300 < s.height ? below : Math.max(8, sel.y - result.height - 10)))
        result.visible = true
        // 잠깐 기다려 고르기 화면이 사라진 뒤 찍는다
        shotTimer.restart()
    }
    Timer {
        id: shotTimer
        interval: 150
        onTriggered: {
            const s = root.Screen, dpr = s.devicePixelRatio
            ocr.command = ["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-WindowStyle", "Hidden",
                "-File", FileStore.resolve("helpers\\ocr-region.ps1"),
                String(Math.round(s.virtualX + root.sel.x * dpr)), String(Math.round(s.virtualY + root.sel.y * dpr)),
                String(Math.round(root.sel.width * dpr)), String(Math.round(root.sel.height * dpr))]
            ocr.run()
        }
    }

    Window {
        id: picker
        visible: false
        transientParent: null
        title: "end4 Screen Translator"
        color: "transparent"
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: picker.visible = false
            // 고른 곳만 밝게
            Rectangle { x: 0; y: 0; width: parent.width; height: root.sel.y; color: Appearance.colors.colScrim }
            Rectangle { x: 0; y: root.sel.y + root.sel.height; width: parent.width; height: parent.height - y; color: Appearance.colors.colScrim }
            Rectangle { x: 0; y: root.sel.y; width: root.sel.x; height: root.sel.height; color: Appearance.colors.colScrim }
            Rectangle { x: root.sel.x + root.sel.width; y: root.sel.y; width: parent.width - x; height: root.sel.height; color: Appearance.colors.colScrim }
            Rectangle {
                x: root.sel.x; y: root.sel.y; width: root.sel.width; height: root.sel.height
                color: "transparent"
                border.width: 2; border.color: Appearance.colors.colPrimary
                radius: 4
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 30
                width: tip.implicitWidth + 32; height: 40; radius: 20
                color: Appearance.colors.colLayer0Base
                Row {
                    id: tip
                    anchors.centerIn: parent
                    spacing: 8
                    MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "translate"; iconSize: 20; color: Appearance.colors.colPrimary }
                    StyledText { anchors.verticalCenter: parent.verticalCenter; text: "번역할 곳을 끌어서 고르세요 (Esc 취소)"; color: Appearance.colors.colOnLayer0 }
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.CrossCursor
                property point p0
                onPressed: (e) => { p0 = Qt.point(e.x, e.y); root.sel = Qt.rect(e.x, e.y, 0, 0) }
                onPositionChanged: (e) => { if (pressed) root.sel = Qt.rect(Math.min(p0.x, e.x), Math.min(p0.y, e.y), Math.abs(e.x - p0.x), Math.abs(e.y - p0.y)) }
                onReleased: root.finish()
            }
        }
    }

    // 2) 결과 창
    TextEdit { id: clip; visible: false }
    Window {
        id: result
        visible: false
        transientParent: null
        title: "end4 Translation"
        color: "transparent"
        width: 440
        height: Math.min(420, col.implicitHeight + 28)
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.NoDropShadowWindowHint
        Rectangle {
            anchors.fill: parent
            radius: Appearance.rounding.normal
            color: Appearance.colors.colLayer0Base
            border.width: 1
            border.color: Appearance.colors.colLayer0Border
            focus: true
            Keys.onEscapePressed: result.visible = false
            MouseArea { anchors.fill: parent; onPressed: result.startSystemMove() }
            Flickable {
                x: 14; y: 14
                width: parent.width - 28
                height: parent.height - 28
                clip: true
                contentHeight: col.implicitHeight
                Column {
                    id: col
                    width: parent.width
                    spacing: 8
                    Item {
                        width: parent.width; height: 30
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6
                            MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "translate"; fill: 1; iconSize: 20; color: Appearance.colors.colPrimary }
                            StyledText { anchors.verticalCenter: parent.verticalCenter; text: "화면 번역"; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
                        }
                        Row {
                            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            RippleButton {
                                implicitWidth: 30; implicitHeight: 30; buttonRadius: 15
                                colBackgroundHover: Appearance.colors.colLayer1Hover
                                tooltip: "번역 복사"
                                onClicked: { clip.text = root.translated; clip.selectAll(); clip.copy() }
                                MaterialSymbol { anchors.centerIn: parent; text: "content_copy"; iconSize: 17; color: Appearance.colors.colOnLayer0 }
                            }
                            RippleButton {
                                implicitWidth: 30; implicitHeight: 30; buttonRadius: 15
                                colBackgroundHover: Appearance.colors.colLayer1Hover
                                tooltip: "닫기"
                                onClicked: result.visible = false
                                MaterialSymbol { anchors.centerIn: parent; text: "close"; iconSize: 18; color: Appearance.colors.colOnLayer0 }
                            }
                        }
                    }
                    StyledText { visible: root.status !== ""; text: root.status; color: Appearance.colors.colSubtext }
                    Rectangle {
                        visible: root.translated !== ""
                        width: parent.width
                        height: tr.implicitHeight + 20
                        radius: Appearance.rounding.small
                        color: Appearance.colors.colSecondaryContainer
                        TextEdit {
                            id: tr
                            x: 10; y: 10; width: parent.width - 20
                            readOnly: true; selectByMouse: true; wrapMode: TextEdit.Wrap
                            text: root.translated
                            color: Appearance.colors.colOnSecondaryContainer
                            font.family: Appearance.font.family.main
                            font.pixelSize: Appearance.font.pixelSize.normal
                        }
                    }
                    StyledText { visible: root.original !== ""; text: "원문"; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
                    TextEdit {
                        visible: root.original !== ""
                        width: parent.width
                        readOnly: true; selectByMouse: true; wrapMode: TextEdit.Wrap
                        text: root.original
                        color: Appearance.colors.colOnLayer0
                        font.family: Appearance.font.family.main
                        font.pixelSize: Appearance.font.pixelSize.smaller
                    }
                }
            }
        }
    }
}

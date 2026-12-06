// end4 Translator 의 YASB 이식본: 입력하면 잠시 뒤 자동 번역 (Google 번역). GPL-3.0
import QtQuick
import QtQuick.Controls
import "../../end4"

Item {
    id: root
    readonly property var langs: [
        { c: "auto", n: "자동 감지" }, { c: "ko", n: "한국어" }, { c: "en", n: "영어" }, { c: "ja", n: "일본어" },
        { c: "zh-CN", n: "중국어(간체)" }, { c: "zh-TW", n: "중국어(번체)" }, { c: "es", n: "스페인어" }, { c: "fr", n: "프랑스어" },
        { c: "de", n: "독일어" }, { c: "ru", n: "러시아어" }, { c: "vi", n: "베트남어" }, { c: "th", n: "태국어" }, { c: "id", n: "인도네시아어" }
    ]
    function nameOf(c) { const l = langs.find(x => x.c === c); return l ? l.n : c }
    property string result: ""
    property string detected: ""
    property bool busy: false
    property string picking: ""   // "", "source", "target"
    property int reqId: 0

    function focusInput() { src.forceActiveFocus() }

    function translate() {
        const q = src.text.trim()
        if (q === "") { result = ""; detected = ""; return }
        const id = ++reqId
        busy = true
        const url = "https://translate.googleapis.com/translate_a/single?client=gtx&dt=t&sl=" + encodeURIComponent(Config.store.translatorSource)
            + "&tl=" + encodeURIComponent(Config.store.translatorTarget) + "&q=" + encodeURIComponent(q)
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE || id !== reqId) return
            busy = false
            try {
                const d = JSON.parse(x.responseText)
                result = (d[0] || []).map(p => p[0] || "").join("")
                detected = typeof d[2] === "string" ? d[2] : ""
            } catch (e) { result = x.status === 0 ? "연결하지 못했어요" : "번역하지 못했어요 (" + x.status + ")"; detected = "" }
        }
        x.open("GET", url)
        x.send()
    }
    Timer { id: debounce; interval: 600; onTriggered: root.translate() }
    Connections {
        target: Config.store
        function onTranslatorSourceChanged() { root.translate() }
        function onTranslatorTargetChanged() { root.translate() }
    }
    TextEdit { id: clip; visible: false }

    // 인라인 component 는 바깥 id(root)를 못 보므로 필요한 값은 속성으로 받는다
    component LangChip: RippleButton {
        id: chip
        property string code
        property string label
        property bool open: false
        implicitHeight: 34
        implicitWidth: chipText.implicitWidth + 40
        buttonRadius: 17
        toggled: open
        colBackground: Appearance.colors.colSecondaryContainer
        colBackgroundHover: Appearance.colors.colSecondaryContainerHover
        colBackgroundToggled: Appearance.colors.colPrimary
        colBackgroundToggledHover: Appearance.colors.colPrimaryHover
        Row {
            anchors.centerIn: parent
            spacing: 2
            StyledText { id: chipText; anchors.verticalCenter: parent.verticalCenter; text: chip.label
                color: chip.open ? Appearance.colors.colOnPrimary : Appearance.colors.colOnSecondaryContainer }
            MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "expand_more"; iconSize: 18
                color: chip.open ? Appearance.colors.colOnPrimary : Appearance.colors.colOnSecondaryContainer }
        }
    }

    // ------------------------------------------------ 언어 줄
    Item {
        id: langRow
        width: parent.width
        height: 34
        LangChip {
            id: srcChip
            code: Config.store.translatorSource
            label: code === "auto" && root.detected !== "" ? "자동 (" + root.nameOf(root.detected) + ")" : root.nameOf(code)
            open: root.picking === "source"
            onClicked: root.picking = root.picking === "source" ? "" : "source"
        }
        RippleButton {
            anchors.centerIn: parent
            implicitWidth: 34; implicitHeight: 34; buttonRadius: 17
            colBackgroundHover: Appearance.colors.colLayer1Hover
            enabled_: Config.store.translatorSource !== "auto" || root.detected !== ""
            tooltip: "바꾸기"
            onClicked: {
                const s = Config.store.translatorSource === "auto" ? root.detected : Config.store.translatorSource
                Config.store.translatorSource = Config.store.translatorTarget
                Config.store.translatorTarget = s
                if (root.result !== "") { src.text = root.result }
            }
            MaterialSymbol { anchors.centerIn: parent; text: "swap_horiz"; iconSize: 20; color: Appearance.colors.colOnLayer1 }
        }
        LangChip {
            anchors.right: parent.right
            code: Config.store.translatorTarget
            label: root.nameOf(code)
            open: root.picking === "target"
            onClicked: root.picking = root.picking === "target" ? "" : "target"
        }
    }
    // 언어 고르기
    Flow {
        id: picker
        y: langRow.height + 8
        width: parent.width
        spacing: 6
        visible: root.picking !== ""
        height: visible ? implicitHeight : 0
        Repeater {
            model: root.langs.filter(l => root.picking === "source" || l.c !== "auto")
            delegate: RippleButton {
                id: lb
                required property var modelData
                readonly property bool cur: (root.picking === "source" ? Config.store.translatorSource : Config.store.translatorTarget) === modelData.c
                implicitHeight: 30
                implicitWidth: lbText.implicitWidth + 22
                buttonRadius: 15
                toggled: cur
                colBackground: Appearance.colors.colLayer2
                colBackgroundHover: Appearance.colors.colLayer2Hover
                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                onClicked: {
                    if (root.picking === "source") Config.store.translatorSource = modelData.c
                    else Config.store.translatorTarget = modelData.c
                    root.picking = ""
                }
                StyledText { id: lbText; anchors.centerIn: parent; text: lb.modelData.n; font.pixelSize: Appearance.font.pixelSize.smaller
                    color: lb.cur ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer2 }
            }
        }
    }

    // ------------------------------------------------ 입력
    Rectangle {
        id: srcBox
        y: picker.y + picker.height + 8
        width: parent.width
        height: (parent.height - y - 8) / 2
        radius: Appearance.rounding.normal
        color: Appearance.colors.colLayer2
        border.width: src.activeFocus ? 2 : 0
        border.color: Appearance.colors.colPrimary
        ScrollView {
            x: 8; y: 8
            width: parent.width - 16
            height: parent.height - 44
            TextArea {
                id: src
                placeholderText: "번역할 글"
                placeholderTextColor: Appearance.colors.colSubtext
                color: Appearance.colors.colOnLayer2
                wrapMode: TextEdit.Wrap
                font.family: Appearance.font.family.main
                font.pixelSize: Appearance.font.pixelSize.normal
                background: null
                onTextChanged: debounce.restart()
            }
        }
        StyledText {
            x: 14
            anchors.bottom: parent.bottom; anchors.bottomMargin: 10
            text: src.text.length + "자"
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
        }
        RippleButton {
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.bottom: parent.bottom; anchors.bottomMargin: 4
            implicitWidth: 30; implicitHeight: 30; buttonRadius: 15
            colBackgroundHover: Appearance.colors.colLayer3Hover
            tooltip: "지우기"
            onClicked: { src.text = ""; src.forceActiveFocus() }
            MaterialSymbol { anchors.centerIn: parent; text: "close"; iconSize: 18; color: Appearance.colors.colOnLayer2 }
        }
    }

    // ------------------------------------------------ 결과
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: srcBox.height
        radius: Appearance.rounding.normal
        color: Appearance.colors.colSecondaryContainer
        Flickable {
            x: 14; y: 12
            width: parent.width - 28
            height: parent.height - 48
            clip: true
            contentHeight: out.implicitHeight
            TextEdit {
                id: out
                width: parent.width
                readOnly: true
                selectByMouse: true
                wrapMode: TextEdit.Wrap
                text: root.result
                color: Appearance.colors.colOnSecondaryContainer
                font.family: Appearance.font.family.main
                font.pixelSize: Appearance.font.pixelSize.normal
            }
        }
        StyledText {
            x: 14
            anchors.bottom: parent.bottom; anchors.bottomMargin: 10
            text: root.busy ? "번역 중..." : (root.detected !== "" && Config.store.translatorSource === "auto" ? "감지: " + root.nameOf(root.detected) : "")
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colOnSecondaryContainer
            opacity: 0.7
        }
        RippleButton {
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.bottom: parent.bottom; anchors.bottomMargin: 4
            implicitWidth: 30; implicitHeight: 30; buttonRadius: 15
            colBackgroundHover: Appearance.colors.colSecondaryContainerHover
            tooltip: "복사"
            onClicked: { clip.text = root.result; clip.selectAll(); clip.copy() }
            MaterialSymbol { anchors.centerIn: parent; text: "content_copy"; iconSize: 17; color: Appearance.colors.colOnSecondaryContainer }
        }
    }
}

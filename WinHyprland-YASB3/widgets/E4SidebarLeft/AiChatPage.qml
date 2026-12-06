// end4 AiChat 의 YASB 이식본: Gemini 또는 OpenAI 호환 API 와 대화. GPL-3.0
// 위 톱니바퀴에서 종류 / 주소(로컬 AI 포함) / 키 / 모델을 고른다. end4\settings.ini 에 저장된다.
import QtQuick
import QtQuick.Controls
import "../../end4"

Item {
    id: root
    property bool busy: false
    property string note: ""
    property bool showSettings: false
    property var modelList: []
    property bool listing: false
    ListModel { id: chat }   // role: user | model, text, error

    readonly property string provider: Config.store.aiProvider === "openai" ? "openai" : "gemini"
    readonly property bool needsKey: Config.store.aiApiKey === "" && (provider === "gemini" || Config.store.aiEndpoint.indexOf("api.openai.com") >= 0)
    readonly property bool isLocal: /^https?:\/\/(localhost|127\.|\[?::1|192\.168\.|10\.)/.test(Config.store.aiEndpoint)
    readonly property string modelLabel: (provider === "gemini" ? "Gemini" : (isLocal ? "로컬" : "OpenAI 호환")) + " • " + (Config.store.aiModel || "자동")
    readonly property string base: Config.store.aiEndpoint.replace(/\/+$/, "")

    // 모델 목록 불러오기 (gemini: models.list, OpenAI 호환: GET {주소}/models. Ollama, LM Studio 모두 지원)
    function loadModels() {
        listing = true; modelList = []
        if (provider === "gemini") {
            request("GET", "https://generativelanguage.googleapis.com/v1beta/models?pageSize=200", { "x-goog-api-key": Config.store.aiApiKey }, null, (status, data) => {
                listing = false
                if (status !== 200 || !data || !data.models) { note = "모델 목록을 못 받았어요 (" + status + ")"; return }
                modelList = data.models.filter(m => (m.supportedGenerationMethods || []).indexOf("generateContent") >= 0).map(m => String(m.name).replace(/^models\//, ""))
            })
        } else {
            const h = {}
            if (Config.store.aiApiKey !== "") h["Authorization"] = "Bearer " + Config.store.aiApiKey
            request("GET", base + "/models", h, null, (status, data) => {
                listing = false
                if (status !== 200 || !data) { note = status === 0 ? "서버에 연결하지 못했어요. 로컬 AI 가 켜져 있는지, 주소가 맞는지 확인하세요" : "모델 목록을 못 받았어요 (" + status + ")"; return }
                const arr = data.data || data.models || []
                modelList = arr.map(m => m.id || m.name || m.model).filter(x => !!x)
                if (modelList.length === 0) note = "서버에 모델이 없어요"
            })
        }
    }

    function focusInput() { input.forceActiveFocus() }
    function clearChat() { chat.clear(); note = "" }

    function history() {
        const out = []
        for (let i = 0; i < chat.count; i++) {
            const m = chat.get(i)
            if (!m.error) out.push({ role: m.role, text: m.text })
        }
        return out
    }

    function request(method, url, headers, body, done) {
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE) return
            let data = null
            try { data = JSON.parse(x.responseText) } catch (e) { data = null }
            done(x.status, data, x.responseText)
        }
        x.open(method, url)
        for (const k in headers) x.setRequestHeader(k, headers[k])
        x.send(body ? JSON.stringify(body) : null)
    }

    // gemini: 모델이 비어 있으면 목록에서 가장 새 flash 모델을 고른다
    function pickGeminiModel(then) {
        if (Config.store.aiModel !== "") { then(Config.store.aiModel); return }
        note = "모델 고르는 중..."
        request("GET", "https://generativelanguage.googleapis.com/v1beta/models?pageSize=200",
                { "x-goog-api-key": Config.store.aiApiKey }, null, (status, data) => {
            if (status !== 200 || !data || !data.models) { fail(status, data); return }
            const usable = data.models.filter(m => (m.supportedGenerationMethods || []).indexOf("generateContent") >= 0)
                .map(m => String(m.name).replace(/^models\//, ""))
            let best = "", bestVer = -1
            for (const n of usable) {
                const mm = n.match(/^gemini-(\d+(?:\.\d+)?)-flash$/)
                if (mm && parseFloat(mm[1]) > bestVer) { bestVer = parseFloat(mm[1]); best = n }
            }
            if (best === "") best = usable.find(n => n.indexOf("flash") >= 0) || usable[0] || ""
            if (best === "") { fail(0, null, "쓸 수 있는 모델이 없어요"); return }
            Config.store.aiModel = best
            note = ""
            then(best)
        })
    }

    function fail(status, data, text) {
        busy = false
        note = ""
        let msg = text || ""
        if (data && data.error) msg = data.error.message || JSON.stringify(data.error)
        if (msg === "") msg = status === 0 ? "연결하지 못했어요 (인터넷 또는 주소 확인)" : "오류 " + status
        chat.append({ role: "model", text: msg, error: true })
        list.positionViewAtEnd()
    }

    function send(text) {
        text = text.trim()
        if (text === "" || busy) return
        if (text === "/clear") { clearChat(); return }
        if (needsKey) { note = "먼저 API 키를 넣어 주세요"; return }
        chat.append({ role: "user", text: text, error: false })
        list.positionViewAtEnd()
        busy = true
        const hist = history()
        if (provider === "gemini") {
            pickGeminiModel((model) => {
                const body = {
                    systemInstruction: { parts: [{ text: Config.store.aiSystemPrompt }] },
                    contents: hist.map(m => ({ role: m.role === "user" ? "user" : "model", parts: [{ text: m.text }] }))
                }
                request("POST", "https://generativelanguage.googleapis.com/v1beta/models/" + model + ":generateContent",
                        { "Content-Type": "application/json", "x-goog-api-key": Config.store.aiApiKey }, body, (status, data) => {
                    if (status !== 200 || !data) { fail(status, data); return }
                    const c = (data.candidates || [])[0]
                    const t = c && c.content && c.content.parts ? c.content.parts.map(p => p.text || "").join("") : ""
                    busy = false
                    chat.append({ role: "model", text: t !== "" ? t : "(빈 응답)", error: t === "" })
                    list.positionViewAtEnd()
                })
            })
        } else {
            if (Config.store.aiModel === "") { { showSettings = true; fail(0, null, "톱니바퀴 설정에서 모델을 골라 주세요 (목록 불러오기)") }; return }
            const headers = { "Content-Type": "application/json" }
            if (Config.store.aiApiKey !== "") headers["Authorization"] = "Bearer " + Config.store.aiApiKey
            const msgs = [{ role: "system", content: Config.store.aiSystemPrompt }]
                .concat(hist.map(m => ({ role: m.role === "user" ? "user" : "assistant", content: m.text })))
            request("POST", base + "/chat/completions", headers,
                    { model: Config.store.aiModel, messages: msgs }, (status, data) => {
                if (status !== 200 || !data) { fail(status, data); return }
                const t = data.choices && data.choices[0] && data.choices[0].message ? (data.choices[0].message.content || "") : ""
                busy = false
                chat.append({ role: "model", text: t !== "" ? t : "(빈 응답)", error: t === "" })
                list.positionViewAtEnd()
            })
        }
    }

    TextEdit { id: clip; visible: false }
    function copy(t) { clip.text = t; clip.selectAll(); clip.copy() }

    // ------------------------------------------------ 위: 모델 / 지우기
    Item {
        id: top
        width: parent.width
        height: 34
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: modelText.implicitWidth + 24
            height: 28; radius: 14
            color: Appearance.colors.colSecondaryContainer
            StyledText { id: modelText; anchors.centerIn: parent; text: root.modelLabel; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colOnSecondaryContainer }
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            RippleButton {
                implicitWidth: 32; implicitHeight: 32; buttonRadius: 16
                toggled: root.showSettings
                colBackgroundHover: Appearance.colors.colLayer1Hover
                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                tooltip: "AI 연결 설정 (주소, 모델, 키)"
                onClicked: root.showSettings = !root.showSettings
                MaterialSymbol { anchors.centerIn: parent; text: "settings"; iconSize: 20
                    color: root.showSettings ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer1 }
            }
            RippleButton {
                implicitWidth: 32; implicitHeight: 32; buttonRadius: 16
                colBackgroundHover: Appearance.colors.colLayer1Hover
                tooltip: "대화 지우기 (/clear)"
                onClicked: root.clearChat()
                MaterialSymbol { anchors.centerIn: parent; text: "delete_sweep"; iconSize: 20; color: Appearance.colors.colOnLayer1 }
            }
        }
    }

    // ------------------------------------------------ 키 넣기
    Rectangle {
        id: keyCard
        visible: root.needsKey && !root.showSettings
        y: top.height + 8
        width: parent.width
        height: visible ? keyCol.implicitHeight + 24 : 0
        radius: Appearance.rounding.normal
        color: Appearance.colors.colLayer2
        Column {
            id: keyCol
            x: 12; y: 12
            width: parent.width - 24
            spacing: 8
            Row {
                spacing: 6
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "key"; iconSize: 20; color: Appearance.colors.colPrimary }
                StyledText { anchors.verticalCenter: parent.verticalCenter; text: "API 키가 필요해요"; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer2 }
            }
            StyledText {
                width: parent.width
                wrapMode: Text.Wrap
                textFormat: Text.StyledText
                text: root.provider === "gemini"
                    ? "Google AI Studio 에서 무료 키를 만들 수 있어요. <a href=\"https://aistudio.google.com/apikey\">키 만들기</a>"
                    : "OpenAI 키를 넣어 주세요. 로컬 AI 는 위 톱니바퀴에서 주소를 바꾸면 키가 필요 없어요"
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: Appearance.colors.colSubtext
                onLinkActivated: (l) => Qt.openUrlExternally(l)
            }
            Rectangle {
                width: parent.width; height: 40; radius: 20
                color: Appearance.colors.colLayer3
                TextField {
                    id: keyField
                    x: 14; width: parent.width - 70
                    anchors.verticalCenter: parent.verticalCenter
                    echoMode: TextInput.Password
                    placeholderText: "키 붙여넣기"
                    placeholderTextColor: Appearance.colors.colSubtext
                    color: Appearance.colors.colOnLayer2
                    background: null
                    onAccepted: { Config.store.aiApiKey = text.trim(); text = ""; root.note = "" }
                }
                RippleButton {
                    anchors.right: parent.right; anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: 56; implicitHeight: 32; buttonRadius: 16
                    colBackground: Appearance.colors.colPrimary
                    colBackgroundHover: Appearance.colors.colPrimaryHover
                    onClicked: { Config.store.aiApiKey = keyField.text.trim(); keyField.text = ""; root.note = "" }
                    StyledText { anchors.centerIn: parent; text: "저장"; color: Appearance.colors.colOnPrimary }
                }
            }
        }
    }

    // ------------------------------------------------ 연결 설정
    Rectangle {
        id: settingsCard
        visible: root.showSettings
        z: 5
        y: top.height + 8
        width: parent.width
        height: visible ? Math.min(parent.height - y, setCol.implicitHeight + 24) : 0
        radius: Appearance.rounding.normal
        color: Appearance.colors.colLayer2
        clip: true
        Flickable {
            anchors.fill: parent
            anchors.margins: 12
            contentHeight: setCol.implicitHeight
            clip: true
            Column {
                id: setCol
                width: parent.width
                spacing: 10

                StyledText { text: "AI 종류"; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer2 }
                Row {
                    spacing: 6
                    Repeater {
                        model: [{ k: "gemini", t: "Gemini" }, { k: "openai", t: "OpenAI 호환 / 로컬" }]
                        delegate: RippleButton {
                            id: provBtn
                            required property var modelData
                            implicitHeight: 34; implicitWidth: provText.implicitWidth + 28; buttonRadius: 17
                            toggled: root.provider === modelData.k
                            colBackground: Appearance.colors.colLayer3
                            colBackgroundHover: Appearance.colors.colLayer3Hover
                            colBackgroundToggled: Appearance.colors.colPrimary
                            colBackgroundToggledHover: Appearance.colors.colPrimaryHover
                            onClicked: { Config.store.aiProvider = modelData.k; Config.store.aiModel = ""; root.modelList = [] }
                            StyledText { id: provText; anchors.centerIn: parent; text: provBtn.modelData.t
                                color: provBtn.toggled ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer3 }
                        }
                    }
                }

                // 주소 (OpenAI 호환일 때)
                Column {
                    visible: root.provider === "openai"
                    width: parent.width
                    spacing: 6
                    StyledText { text: "서버 주소"; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer2 }
                    Flow {
                        width: parent.width
                        spacing: 6
                        Repeater {
                            model: [
                                { t: "Ollama", u: "http://localhost:11434/v1" },
                                { t: "LM Studio", u: "http://localhost:1234/v1" },
                                { t: "llama.cpp", u: "http://localhost:8080/v1" },
                                { t: "OpenRouter", u: "https://openrouter.ai/api/v1" },
                                { t: "OpenAI", u: "https://api.openai.com/v1" }
                            ]
                            delegate: RippleButton {
                                id: preBtn
                                required property var modelData
                                implicitHeight: 28; implicitWidth: preText.implicitWidth + 22; buttonRadius: 14
                                toggled: root.base === modelData.u
                                colBackground: Appearance.colors.colLayer3
                                colBackgroundHover: Appearance.colors.colLayer3Hover
                                colBackgroundToggled: Appearance.colors.colSecondaryContainer
                                colBackgroundToggledHover: Appearance.colors.colSecondaryContainerHover
                                onClicked: { Config.store.aiEndpoint = modelData.u; urlField.text = modelData.u; Config.store.aiModel = ""; root.modelList = [] }
                                StyledText { id: preText; anchors.centerIn: parent; text: preBtn.modelData.t; font.pixelSize: Appearance.font.pixelSize.smaller
                                    color: preBtn.toggled ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnLayer3 }
                            }
                        }
                    }
                    Rectangle {
                        width: parent.width; height: 38; radius: 19
                        color: Appearance.colors.colLayer3
                        border.width: urlField.activeFocus ? 2 : 0
                        border.color: Appearance.colors.colPrimary
                        TextField {
                            id: urlField
                            x: 14; width: parent.width - 28
                            anchors.verticalCenter: parent.verticalCenter
                            text: Config.store.aiEndpoint
                            placeholderText: "http://주소:포트/v1"
                            placeholderTextColor: Appearance.colors.colSubtext
                            color: Appearance.colors.colOnLayer2
                            background: null
                            onEditingFinished: if (text.trim() !== "" && text.trim() !== Config.store.aiEndpoint) { Config.store.aiEndpoint = text.trim(); root.modelList = [] }
                        }
                    }
                    StyledText {
                        width: parent.width; wrapMode: Text.Wrap
                        text: "OpenAI 형식(/v1/chat/completions)을 받는 서버면 무엇이든 된다. 주소 끝은 보통 /v1"
                        font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext
                    }
                }

                // 키
                StyledText { text: "API 키"; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer2 }
                Rectangle {
                    width: parent.width; height: 38; radius: 19
                    color: Appearance.colors.colLayer3
                    border.width: keyField2.activeFocus ? 2 : 0
                    border.color: Appearance.colors.colPrimary
                    TextField {
                        id: keyField2
                        x: 14; width: parent.width - 28
                        anchors.verticalCenter: parent.verticalCenter
                        echoMode: TextInput.Password
                        text: Config.store.aiApiKey
                        placeholderText: root.provider === "openai" && root.isLocal ? "로컬이면 비워 둔다" : "키 붙여넣기"
                        placeholderTextColor: Appearance.colors.colSubtext
                        color: Appearance.colors.colOnLayer2
                        background: null
                        onEditingFinished: Config.store.aiApiKey = text.trim()
                    }
                }

                // 모델
                Item {
                    width: parent.width; height: 28
                    StyledText { anchors.verticalCenter: parent.verticalCenter; text: "모델"; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer2 }
                    RippleButton {
                        anchors.right: parent.right
                        implicitHeight: 28; implicitWidth: listText.implicitWidth + 40; buttonRadius: 14
                        colBackground: Appearance.colors.colSecondaryContainer
                        colBackgroundHover: Appearance.colors.colSecondaryContainerHover
                        onClicked: root.loadModels()
                        Row {
                            anchors.centerIn: parent; spacing: 4
                            MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "sync"; iconSize: 16; color: Appearance.colors.colOnSecondaryContainer }
                            StyledText { id: listText; anchors.verticalCenter: parent.verticalCenter; text: root.listing ? "불러오는 중" : "목록 불러오기"
                                font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colOnSecondaryContainer }
                        }
                    }
                }
                Rectangle {
                    width: parent.width; height: 38; radius: 19
                    color: Appearance.colors.colLayer3
                    border.width: modelField.activeFocus ? 2 : 0
                    border.color: Appearance.colors.colPrimary
                    TextField {
                        id: modelField
                        x: 14; width: parent.width - 28
                        anchors.verticalCenter: parent.verticalCenter
                        text: Config.store.aiModel
                        placeholderText: root.provider === "gemini" ? "비우면 자동 선택" : "예: llama3.2, qwen2.5:7b"
                        placeholderTextColor: Appearance.colors.colSubtext
                        color: Appearance.colors.colOnLayer2
                        background: null
                        onEditingFinished: Config.store.aiModel = text.trim()
                    }
                }
                Flow {
                    width: parent.width
                    spacing: 6
                    visible: root.modelList.length > 0
                    Repeater {
                        model: root.modelList
                        delegate: RippleButton {
                            id: mBtn
                            required property string modelData
                            implicitHeight: 28; implicitWidth: Math.min(setCol.width, mText.implicitWidth + 22); buttonRadius: 14
                            toggled: Config.store.aiModel === modelData
                            colBackground: Appearance.colors.colLayer3
                            colBackgroundHover: Appearance.colors.colLayer3Hover
                            colBackgroundToggled: Appearance.colors.colPrimary
                            colBackgroundToggledHover: Appearance.colors.colPrimaryHover
                            onClicked: { Config.store.aiModel = modelData; modelField.text = modelData }
                            StyledText { id: mText; anchors.centerIn: parent; width: Math.min(implicitWidth, setCol.width - 22); elide: Text.ElideRight
                                text: mBtn.modelData; font.pixelSize: Appearance.font.pixelSize.smaller
                                color: mBtn.toggled ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer3 }
                        }
                    }
                }
                RippleButton {
                    anchors.right: parent.right
                    implicitHeight: 34; implicitWidth: doneT.implicitWidth + 32; buttonRadius: 17
                    colBackground: Appearance.colors.colPrimary
                    colBackgroundHover: Appearance.colors.colPrimaryHover
                    onClicked: {
                        Config.store.aiApiKey = keyField2.text.trim()
                        Config.store.aiModel = modelField.text.trim()
                        if (root.provider === "openai" && urlField.text.trim() !== "") Config.store.aiEndpoint = urlField.text.trim()
                        root.showSettings = false
                        root.note = ""
                    }
                    StyledText { id: doneT; anchors.centerIn: parent; text: "완료"; color: Appearance.colors.colOnPrimary }
                }
            }
        }
    }

    // ------------------------------------------------ 대화
    ListView {
        id: list
        y: keyCard.y + keyCard.height + 8
        width: parent.width
        height: parent.height - y - inputBox.height - statusText.height - 12
        clip: true
        spacing: 10
        model: chat
        delegate: Item {
            id: msg
            required property string role
            required property string text
            required property bool error
            readonly property bool mine: role === "user"
            width: list.width
            height: bubble.height
            Rectangle {
                id: bubble
                x: msg.mine ? parent.width - width : 0
                width: Math.min(parent.width * (msg.mine ? 0.85 : 1), body.implicitWidth + 28)
                height: body.implicitHeight + 24 + (msg.mine ? 0 : 22)
                radius: Appearance.rounding.normal
                color: msg.error ? Appearance.colors.colErrorContainer : msg.mine ? Appearance.colors.colPrimaryContainer : Appearance.colors.colLayer2
                TextEdit {
                    id: body
                    x: 14; y: 12
                    width: Math.min(implicitWidth, (msg.mine ? list.width * 0.85 : list.width) - 28)
                    readOnly: true
                    selectByMouse: true
                    wrapMode: TextEdit.Wrap
                    textFormat: msg.mine || msg.error ? TextEdit.PlainText : TextEdit.MarkdownText
                    text: msg.text
                    color: msg.error ? Appearance.colors.colOnErrorContainer : msg.mine ? Appearance.colors.colOnPrimaryContainer : Appearance.colors.colOnLayer2
                    selectionColor: Appearance.colors.colPrimary
                    selectedTextColor: Appearance.colors.colOnPrimary
                    font.family: Appearance.font.family.main
                    font.pixelSize: Appearance.font.pixelSize.small
                    onLinkActivated: (l) => Qt.openUrlExternally(l)
                }
                RippleButton {
                    visible: !msg.mine
                    anchors.right: parent.right; anchors.rightMargin: 6
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 4
                    implicitWidth: 26; implicitHeight: 26; buttonRadius: 13
                    colBackgroundHover: Appearance.colors.colLayer3Hover
                    tooltip: "복사"
                    onClicked: root.copy(msg.text)
                    MaterialSymbol { anchors.centerIn: parent; text: "content_copy"; iconSize: 15; color: Appearance.colors.colOnLayer2 }
                }
            }
        }
        footer: Item {
            width: list.width
            height: root.busy ? 40 : 0
            Row {
                visible: root.busy
                anchors.verticalCenter: parent.verticalCenter
                x: 6
                spacing: 6
                Repeater {
                    model: 3
                    delegate: Rectangle {
                        required property int index
                        width: 8; height: 8; radius: 4
                        color: Appearance.colors.colPrimary
                        SequentialAnimation on opacity {
                            running: root.busy
                            loops: Animation.Infinite
                            PauseAnimation { duration: index * 150 }
                            NumberAnimation { from: 0.3; to: 1; duration: 300 }
                            NumberAnimation { from: 1; to: 0.3; duration: 300 }
                            PauseAnimation { duration: (2 - index) * 150 }
                        }
                    }
                }
            }
        }
        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

        Column {
            anchors.centerIn: parent
            visible: chat.count === 0 && !root.busy
            spacing: 8
            MaterialSymbol { anchors.horizontalCenter: parent.horizontalCenter; text: "neurology"; iconSize: 64; color: Appearance.colors.colOutlineVariant }
            StyledText { anchors.horizontalCenter: parent.horizontalCenter; text: "무엇이든 물어보세요"; color: Appearance.colors.colSubtext }
        }
    }

    StyledText {
        id: statusText
        anchors.bottom: inputBox.top
        anchors.bottomMargin: 4
        x: 6
        height: text !== "" ? implicitHeight : 0
        text: root.note
        font.pixelSize: Appearance.font.pixelSize.smaller
        color: Appearance.colors.colSubtext
    }

    // ------------------------------------------------ 입력
    Rectangle {
        id: inputBox
        anchors.bottom: parent.bottom
        width: parent.width
        height: Math.min(160, Math.max(48, input.implicitHeight + 16))
        radius: Appearance.rounding.normal
        color: Appearance.colors.colLayer2
        border.width: input.activeFocus ? 2 : 0
        border.color: Appearance.colors.colPrimary
        ScrollView {
            x: 6; y: 4
            width: parent.width - 56
            height: parent.height - 8
            TextArea {
                id: input
                placeholderText: "메시지 (Enter 보내기, Shift+Enter 줄바꿈)"
                placeholderTextColor: Appearance.colors.colSubtext
                color: Appearance.colors.colOnLayer2
                wrapMode: TextEdit.Wrap
                font.family: Appearance.font.family.main
                font.pixelSize: Appearance.font.pixelSize.small
                background: null
                Keys.onPressed: (e) => {
                    if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && !(e.modifiers & Qt.ShiftModifier)) {
                        root.send(text); text = ""; e.accepted = true
                    }
                }
            }
        }
        RippleButton {
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.bottom: parent.bottom; anchors.bottomMargin: 6
            implicitWidth: 38; implicitHeight: 36; buttonRadius: 18
            colBackground: Appearance.colors.colPrimary
            colBackgroundHover: Appearance.colors.colPrimaryHover
            enabled_: !root.busy
            onClicked: { root.send(input.text); input.text = "" }
            MaterialSymbol { anchors.centerIn: parent; text: "arrow_upward"; iconSize: 20; color: Appearance.colors.colOnPrimary }
        }
    }
}

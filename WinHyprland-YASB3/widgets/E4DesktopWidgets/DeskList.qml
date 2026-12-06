// end4-pC 배경 할 일 / 메모 (276x252). 목록 줄은 세 가지 색을 돌아가며 칠한다.
// + 단추나 줄을 누르면 쓰기 화면으로 넘어간다. 오른쪽 클릭: 지우기. 할 일은 동그라미를 눌러 끝냄 표시. GPL-3.0
// 할 일은 오른쪽 사이드바와 같은 목록(todoJson), 메모는 desktopNotesJson.
import QtQuick
import QtQuick.Controls
import "../../end4"

Card {
    id: root
    property string kind: "todo"
    readonly property bool isTodo: kind === "todo"
    implicitWidth: 276
    implicitHeight: 252

    readonly property var items: {
        try { return JSON.parse(isTodo ? Config.store.todoJson : Config.store.desktopNotesJson) || [] } catch (e) { return [] }
    }
    function save(l) { if (isTodo) Config.store.todoJson = JSON.stringify(l); else Config.store.desktopNotesJson = JSON.stringify(l) }
    function textOf(it) { return isTodo ? (it.content || "") : (it.text || "") }
    // 예전 메모 한 칸(desktopNotesText)을 목록으로 옮긴다
    Component.onCompleted: if (!isTodo && items.length === 0 && Config.store.desktopNotesText !== "") { save([{ text: Config.store.desktopNotesText }]); Config.store.desktopNotesText = "" }

    property int editIndex: -2      // -2 목록, -1 새로 쓰기, 0.. 고치기
    readonly property bool editing: editIndex > -2
    function openEdit(i) { editIndex = i; area.text = i >= 0 ? textOf(items[i]) : ""; area.forceActiveFocus() }
    function commit() {
        const t = area.text.trim()
        const l = items.slice()
        if (t !== "") {
            if (editIndex >= 0) l[editIndex] = isTodo ? { content: t, done: l[editIndex].done === true } : { text: t }
            else l.push(isTodo ? { content: t, done: false } : { text: t })
            save(l)
        }
        editIndex = -2
    }
    function remove(i) { const l = items.slice(); l.splice(i, 1); save(l) }
    function toggleDone(i) { const l = items.slice(); l[i] = { content: l[i].content, done: !l[i].done }; save(l) }
    readonly property var tones: isTodo
        ? [[Appearance.colors.colTertiary, Appearance.colors.colOnTertiary], [Appearance.colors.colSecondary, Appearance.colors.colOnSecondary], [Appearance.colors.colPrimary, Appearance.colors.colOnPrimary]]
        : [[Appearance.colors.colPrimary, Appearance.colors.colOnPrimary], [Appearance.colors.colSecondary, Appearance.colors.colOnSecondary], [Appearance.colors.colTertiary, Appearance.colors.colOnTertiary]]

    // ---- 목록
    Item {
        anchors.fill: parent
        anchors.margins: 12
        visible: !root.editing
        Item {
            id: head
            width: parent.width; height: 38
            StyledText { anchors.verticalCenter: parent.verticalCenter; x: 4; text: root.isTodo ? "할 일" : "메모"
                font.pixelSize: Appearance.font.pixelSize.larger; font.weight: Font.Bold; color: Appearance.colors.colOnPrimaryContainer }
            RippleButton {
                anchors.right: parent.right
                implicitWidth: 38; implicitHeight: 38; buttonRadius: 12
                colBackground: Appearance.colors.colPrimary
                colBackgroundHover: Appearance.colors.colPrimaryHover
                onClicked: root.openEdit(-1)
                MaterialSymbol { anchors.centerIn: parent; text: "add"; iconSize: 22; color: Appearance.colors.colOnPrimary }
            }
        }
        ListView {
            y: head.height + 10
            width: parent.width; height: parent.height - y
            clip: true
            spacing: 6
            model: root.items
            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                width: ListView.view.width; height: 55
                radius: Appearance.rounding.large
                color: root.tones[index % 3][0]
                opacity: root.isTodo && modelData.done ? 0.6 : 1
                readonly property color fg: root.tones[index % 3][1]
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (e) => e.button === Qt.RightButton ? root.remove(row.index) : root.openEdit(row.index)
                }
                Rectangle {
                    id: dot
                    visible: root.isTodo
                    x: 12; anchors.verticalCenter: parent.verticalCenter
                    width: 22; height: 22; radius: 11
                    color: row.modelData.done ? row.fg : "transparent"
                    border.width: 2; border.color: row.fg
                    MaterialSymbol { anchors.centerIn: parent; visible: row.modelData.done === true; text: "check"; iconSize: 16; color: row.color }
                    MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: root.toggleDone(row.index) }
                }
                StyledText {
                    x: root.isTodo ? dot.x + dot.width + 10 : 14
                    width: parent.width - x - 14
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    text: root.textOf(row.modelData).split("\n")[0]
                    font.strikeout: root.isTodo && row.modelData.done === true
                    color: row.fg
                }
            }
            StyledText {
                anchors.centerIn: parent
                visible: root.items.length === 0
                text: root.isTodo ? "할 일이 없어요" : "메모가 없어요"
                opacity: 0.6
                color: Appearance.colors.colOnPrimaryContainer
            }
        }
    }

    // ---- 쓰기
    Item {
        anchors.fill: parent
        anchors.margins: 12
        visible: root.editing
        RippleButton {
            id: back
            implicitWidth: 28; implicitHeight: 28; buttonRadius: 14
            onClicked: root.editIndex = -2
            MaterialSymbol { anchors.centerIn: parent; text: "arrow_back"; iconSize: 20; color: Appearance.colors.colOnPrimaryContainer }
        }
        RippleButton {
            anchors.right: parent.right
            implicitWidth: 38; implicitHeight: 38; buttonRadius: 12
            colBackground: Appearance.colors.colPrimary
            colBackgroundHover: Appearance.colors.colPrimaryHover
            onClicked: root.commit()
            MaterialSymbol { anchors.centerIn: parent; text: "save"; iconSize: 20; color: Appearance.colors.colOnPrimary }
        }
        Rectangle {
            y: 48
            width: parent.width; height: parent.height - y
            radius: Appearance.rounding.large
            color: Appearance.colors.colSurfaceContainerLow
            ScrollView {
                anchors.fill: parent
                anchors.margins: 8
                TextArea {
                    id: area
                    wrapMode: TextEdit.Wrap
                    placeholderText: root.isTodo ? "할 일을 적어 주세요..." : "메모를 적어 주세요..."
                    placeholderTextColor: Appearance.colors.colSubtext
                    color: Appearance.colors.colOnLayer0
                    font.family: Appearance.font.family.main
                    font.pixelSize: Appearance.font.pixelSize.small
                    background: null
                    Keys.onPressed: (e) => { if (root.isTodo && (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && !(e.modifiers & Qt.ShiftModifier)) { root.commit(); e.accepted = true } }
                }
            }
        }
    }
}

// end4 TodoWidget: 할 일 / 완료 탭, 체크·삭제, 아래 입력칸. end4\settings.ini 에 저장. GPL-3.0
import QtQuick
import QtQuick.Controls

Item {
    id: root
    property int tab: 0   // 0 할 일, 1 완료
    property var items: { try { return JSON.parse(Config.store.todoJson) } catch (e) { return [] } }
    function save(list) { Config.store.todoJson = JSON.stringify(list) }
    function add(text) {
        const t = text.trim(); if (t === "") return
        const l = items.slice(); l.push({ content: t, done: false }); save(l)
    }
    function toggle(i) { const l = items.slice(); l[i] = { content: l[i].content, done: !l[i].done }; save(l) }
    function remove(i) { const l = items.slice(); l.splice(i, 1); save(l) }
    readonly property var visibleIdx: {
        const out = []
        for (let i = 0; i < items.length; i++) if (items[i].done === (tab === 1)) out.push(i)
        return out
    }

    // 탭
    Row {
        id: tabs
        width: parent.width
        height: 32
        Repeater {
            model: ["할 일", "완료"]
            delegate: RippleButton {
                id: tabBtn
                required property string modelData
                required property int index
                width: tabs.width / 2
                implicitHeight: 32
                buttonRadius: Appearance.rounding.small
                colBackgroundHover: Appearance.colors.colLayer2Hover
                onClicked: root.tab = index
                StyledText {
                    anchors.centerIn: parent
                    text: tabBtn.modelData + " " + root.items.filter(x => x.done === (tabBtn.index === 1)).length
                    font.weight: root.tab === tabBtn.index ? Font.DemiBold : Font.Normal
                    color: root.tab === tabBtn.index ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
                }
            }
        }
    }
    Rectangle {
        y: tabs.height
        height: 2; radius: 1
        width: tabs.width / 2 - 40
        x: root.tab * tabs.width / 2 + 20
        color: Appearance.colors.colPrimary
        Behavior on x { NumberAnimation { duration: Appearance.animation.elementMove.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMove.bezierCurve } }
    }

    ListView {
        id: list
        y: tabs.height + 8
        width: parent.width
        height: parent.height - y - input.height - 8
        clip: true
        spacing: 4
        model: root.visibleIdx
        delegate: Rectangle {
            id: entry
            required property int modelData
            readonly property var it: root.items[modelData] || ({})
            width: list.width
            height: Math.max(40, txt.implicitHeight + 16)
            radius: Appearance.rounding.small
            color: Appearance.colors.colLayer2
            StyledText {
                id: txt
                x: 12
                width: parent.width - 90
                anchors.verticalCenter: parent.verticalCenter
                text: entry.it.content || ""
                wrapMode: Text.Wrap
                font.strikeout: entry.it.done === true
                color: entry.it.done ? Appearance.colors.colSubtext : Appearance.colors.colOnLayer2
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                RippleButton {
                    implicitWidth: 32; implicitHeight: 32; buttonRadius: 16
                    colBackgroundHover: Appearance.colors.colLayer3Hover
                    tooltip: entry.it.done ? "되돌리기" : "완료"
                    onClicked: root.toggle(entry.modelData)
                    MaterialSymbol { anchors.centerIn: parent; text: entry.it.done ? "remove_done" : "check"; iconSize: 20; color: Appearance.colors.colOnLayer2 }
                }
                RippleButton {
                    implicitWidth: 32; implicitHeight: 32; buttonRadius: 16
                    colBackgroundHover: Appearance.colors.colLayer3Hover
                    tooltip: "삭제"
                    onClicked: root.remove(entry.modelData)
                    MaterialSymbol { anchors.centerIn: parent; text: "delete"; iconSize: 20; color: Appearance.colors.colOnLayer2 }
                }
            }
        }
        StyledText {
            anchors.centerIn: parent
            visible: root.visibleIdx.length === 0
            text: root.tab === 0 ? "할 일이 없어요" : "끝낸 일이 없어요"
            color: Appearance.colors.colSubtext
        }
    }

    Rectangle {
        id: input
        anchors.bottom: parent.bottom
        width: parent.width
        height: 42
        radius: Appearance.rounding.full
        color: Appearance.colors.colLayer2
        border.width: field.activeFocus ? 2 : 0
        border.color: Appearance.colors.colPrimary
        TextField {
            id: field
            x: 14
            width: parent.width - 60
            anchors.verticalCenter: parent.verticalCenter
            placeholderText: "새 할 일"
            placeholderTextColor: Appearance.colors.colSubtext
            color: Appearance.colors.colOnLayer2
            font.family: Appearance.font.family.main
            font.pixelSize: Appearance.font.pixelSize.small
            background: null
            onAccepted: { root.add(text); text = ""; root.tab = 0 }
        }
        RippleButton {
            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 32; implicitHeight: 32; buttonRadius: 16
            colBackground: Appearance.colors.colPrimary
            colBackgroundHover: Appearance.colors.colPrimaryHover
            onClicked: { root.add(field.text); field.text = ""; root.tab = 0 }
            MaterialSymbol { anchors.centerIn: parent; text: "add"; iconSize: 20; color: Appearance.colors.colOnPrimary }
        }
    }
}

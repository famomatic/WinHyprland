// end4 안드로이드식 빠른 설정 버튼. expanded 면 2칸짜리(아이콘 + 이름 + 상태), 아니면 1칸 아이콘. GPL-3.0
// hasMenu 인 2칸 버튼: 아이콘 부분을 누르면 켜기/끄기, 글자 부분을 누르면 상세 창(menuRequested).
import QtQuick

RippleButton {
    id: root
    property string icon: ""
    property string name: ""
    property string status: toggled ? "켜짐" : "꺼짐"
    property bool expanded: false
    property bool hasMenu: false
    property bool available: true
    signal toggleRequested()
    signal menuRequested()

    readonly property bool splitMode: expanded && hasMenu
    readonly property real pad: 6

    enabled_: available
    implicitHeight: 56
    buttonRadius: toggled ? Appearance.rounding.large : height / 2
    buttonRadiusPressed: Appearance.rounding.normal
    colBackground: Appearance.colors.colLayer2
    colBackgroundHover: Appearance.colors.colLayer2Hover
    colRipple: Appearance.colors.colLayer2Active
    colBackgroundToggled: splitMode ? Appearance.colors.colLayer2 : Appearance.colors.colPrimary
    colBackgroundToggledHover: splitMode ? Appearance.colors.colLayer2Hover : Appearance.colors.colPrimaryHover
    colRippleToggled: splitMode ? Appearance.colors.colLayer2Active : Appearance.colors.colPrimaryActive
    altAction: hasMenu ? (() => root.menuRequested()) : null
    tooltip: expanded ? "" : name

    readonly property color colText: (toggled && !splitMode) ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer2
    readonly property color colIcon: splitMode ? (toggled ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer3) : colText

    onClicked: {
        if (splitMode && lastPressX > iconBox.x + iconBox.width + 2) root.menuRequested()
        else root.toggleRequested()
    }

    Rectangle {
        id: iconBox
        x: root.expanded ? root.pad : (root.width - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        height: root.height - root.pad * 2
        width: height
        radius: Math.max(4, (root.toggled ? Appearance.rounding.large : root.height / 2) - root.pad)
        color: root.splitMode ? (root.toggled ? Appearance.colors.colPrimary : Appearance.colors.colLayer3) : "transparent"
        Behavior on radius { NumberAnimation { duration: Appearance.animation.elementMove.duration; easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMove.bezierCurve } }
        Behavior on color { ColorAnimation { duration: Appearance.animation.elementMoveFast.duration } }
        MaterialSymbol {
            anchors.centerIn: parent
            text: root.icon
            fill: root.toggled ? 1 : 0
            iconSize: root.expanded ? 22 : 24
            color: root.colIcon
        }
    }
    Column {
        visible: root.expanded
        anchors.verticalCenter: parent.verticalCenter
        x: iconBox.x + iconBox.width + 8
        width: root.width - x - 10
        spacing: -2
        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: root.name
            font.pixelSize: Appearance.font.pixelSize.small
            font.weight: Font.DemiBold
            color: root.colText
        }
        StyledText {
            width: parent.width
            elide: Text.ElideRight
            text: root.status
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: root.colText
            opacity: 0.8
        }
    }
}

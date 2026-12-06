// end4 SessionActionButton: 큰 둥근 사각 버튼. 고르거나 마우스를 올리면 primary 원으로 바뀐다. GPL-3.0
import QtQuick
import "../../end4"

RippleButton {
    id: button
    property string icon
    property string label
    property bool selected: false
    property real size: 120
    implicitWidth: size
    implicitHeight: size
    buttonRadius: (selected || down) ? size / 2 : Appearance.rounding.verylarge
    buttonRadiusPressed: size / 2
    colBackground: selected ? Appearance.colors.colPrimary : Appearance.colors.colSecondaryContainer
    colBackgroundHover: Appearance.colors.colPrimary
    colRipple: Appearance.colors.colPrimaryActive
    readonly property color colText: (selected || hovered || down) ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer0
    MaterialSymbol {
        anchors.centerIn: parent
        text: button.icon
        iconSize: 45
        color: button.colText
    }
}

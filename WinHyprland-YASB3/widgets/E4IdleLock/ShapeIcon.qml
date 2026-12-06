// Material 모양 위에 아이콘 하나 (end4-pC MaterialShapeWrappedMaterialSymbol). GPL-3.0
import QtQuick
import "../../end4"

Item {
    id: si
    property string shape: "Cookie12Sided"
    property color color: Appearance.colors.colPrimary
    property string icon: ""
    property color iconColor: Appearance.colors.colOnPrimary
    property real size: 40
    implicitWidth: size
    implicitHeight: size
    ShapeItem { anchors.fill: parent; shape: si.shape; color: si.color }
    MaterialSymbol { anchors.centerIn: parent; text: si.icon; fill: 1; iconSize: si.size * 0.52; color: si.iconColor }
}

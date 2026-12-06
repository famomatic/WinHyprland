// end4 StyledToolTip: 바 아래쪽에 뜨는 반전 색 말풍선. 별도 창으로 떠서 바 아래에 보인다. GPL-3.0
import QtQuick
import QtQuick.Controls

ToolTip {
    id: root
    property bool shown: false
    visible: shown
    // 바 창 밖(아래)에 그려야 하므로 별도 창으로 띄운다 (Qt 6.8+)
    popupType: Popup.Window
    x: parent ? (parent.width - implicitWidth) / 2 : 0
    y: parent ? parent.height + 6 : 0
    delay: 500
    padding: 6
    leftPadding: 10; rightPadding: 10
    contentItem: Text {
        text: root.text
        color: Appearance.colors.colOnTooltip
        font.family: Appearance.font.family.main
        font.pixelSize: Appearance.font.pixelSize.smaller
    }
    background: Rectangle { color: Appearance.colors.colTooltip; radius: Appearance.rounding.verysmall }
    enter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 150 } }
    exit: Transition { NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 100 } }
}

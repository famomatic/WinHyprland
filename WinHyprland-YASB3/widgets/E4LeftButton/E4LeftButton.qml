// end4 LeftSidebarButton: 바 맨 왼쪽 둥근 버튼. 왼쪽 클릭 왼쪽 사이드바, 오른쪽 클릭 개요 화면. GPL-3.0
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property string icon: "auto_awesome"
        // false 면 왼쪽 클릭이 clickCommand(Windows 검색)를 실행한다
        property bool opensSidebar: true
        property string clickCommand: 'start "" ms-search:'
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    Process { id: runner; shell: true; command: root.settings.clickCommand }

    implicitWidth: btn.implicitWidth + 4
    implicitHeight: Appearance.sizes.baseBarHeight

    RippleButton {
        id: btn
        anchors.centerIn: parent
        implicitWidth: 32
        implicitHeight: 32
        buttonRadius: Appearance.rounding.full
        colBackgroundHover: Appearance.colors.colLayer1Hover
        tooltip: "왼쪽 사이드바 (오른쪽 클릭: 개요)"
        onClicked: { if (root.settings.opensSidebar) GlobalStates.toggleSidebarLeft(root.bar.screenName); else runner.run() }
        altAction: () => GlobalStates.toggleOverview(root.bar.screenName)
        MaterialSymbol {
            anchors.centerIn: parent
            text: root.settings.icon
            fill: 1
            iconSize: Appearance.font.pixelSize.huge
            color: Appearance.colors.colOnLayer0
        }
    }
}

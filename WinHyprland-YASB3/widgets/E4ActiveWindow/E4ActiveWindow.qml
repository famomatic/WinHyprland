// end4 ActiveWindow: 위 줄은 앱 이름(작게, 흐리게), 아래 줄은 창 제목. 배경 없음. GPL-3.0
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property int maxWidth: 360
        property string noWindowApp: "바탕 화면"
        property string noWindowTitle: "작업 공간"
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    ActiveWindowTracker {
        id: tracker
        screenName: root.bar.screenName
        monitorExclusive: true
        label: "{win[title]}"
        maxLength: 120
    }
    readonly property string appName: {
        if (!tracker.hasWindow) return settings.noWindowApp
        const w = tracker.window
        const a = w.app_name || (w.process ? String(w.process.name).replace(/\.exe$/i, "") : "")
        return a
    }
    readonly property string titleText: tracker.hasWindow ? (tracker.window.title || appName) : settings.noWindowTitle

    implicitHeight: Appearance.sizes.baseBarHeight
    implicitWidth: Math.min(settings.maxWidth, Math.max(appLabel.implicitWidth, titleLabel.implicitWidth)) + 8

    Column {
        anchors.verticalCenter: parent.verticalCenter
        x: 4
        width: root.implicitWidth - 8
        spacing: -3
        StyledText {
            id: appLabel
            width: parent.width
            elide: Text.ElideRight
            text: root.appName
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
        }
        StyledText {
            id: titleLabel
            width: parent.width
            elide: Text.ElideRight
            text: root.titleText
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colOnLayer0
        }
    }
}

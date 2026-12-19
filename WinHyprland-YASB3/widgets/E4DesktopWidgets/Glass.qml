// 카드 뒤 유리 바탕: 카드가 놓인 자리의 배경화면을 흐리게 깔고 카드 모양(둥근 사각형)으로 자른다. GPL-3.0
// 위젯 창이 배율(GlobalStates.deskScale)로 커져 있어도 배경화면 자리가 맞도록 나눠서 계산한다.
import QtQuick
import QtQuick.Effects
import QtCore
import "../../end4"

Item {
    id: g
    property real radius: Appearance.rounding.verylarge
    // 둥근 사각형 대신 Material 모양으로 자를 때 (쿠키 시계 등)
    property string shape: ""
    readonly property int m: 48
    // 흐릴 그림이라 1/4 해상도로 충분하다. 블러 계산량이 1/16 로 줄어 위젯이 움직일 때도 끊기지 않는다
    readonly property real q: 0.25
    readonly property real s: Math.max(0.1, GlobalStates.deskScale)
    readonly property var win: g.Window.window
    // 이 카드의 화면 안 위치 (배율 전 좌표)
    readonly property point sp: { g.win ? g.win.x + g.win.y : 0; g.width; return g.mapToItem(null, 0, 0) }
    readonly property real ox: g.win ? (g.win.x - g.Screen.virtualX + g.sp.x) / g.s : 0
    readonly property real oy: g.win ? (g.win.y - g.Screen.virtualY + g.sp.y) / g.s : 0
    readonly property string wallPath: StandardPaths.writableLocation(StandardPaths.HomeLocation) + "/AppData/Roaming/Microsoft/Windows/Themes/TranscodedWallpaper"

    Item {
        id: src
        x: -g.m; y: -g.m
        width: g.width + g.m * 2; height: g.height + g.m * 2
        visible: false
        layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.max(8, Math.ceil(width * GlobalStates.deskScale * g.q)), Math.max(8, Math.ceil(height * GlobalStates.deskScale * g.q)))
        clip: true
        Image {
            id: wall
            x: -g.ox + g.m; y: -g.oy + g.m
            width: g.Screen.width / g.s; height: g.Screen.height / g.s
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
            sourceSize.width: 640
            // 같은 경로라 Qt 가 옛 그림을 쓰지 않도록 ?번호 를 붙인다. Windows 가 새 그림을 쓰는 데 걸리는 시간이 들쭉날쭉해서 세 번 다시 읽는다
            source: GlobalStates.liveOn ? "" : GlobalStates.wallUrl
        }
        // 동적 배경이 있으면 그 스냅샷을 쓴다 (livebackdrop.exe). 위치와 크기는 정적 그림과 같다
        LiveImage {
            x: wall.x; y: wall.y; width: wall.width; height: wall.height
            visible: GlobalStates.liveOn
            source: GlobalStates.liveOn ? GlobalStates.liveUrl : ""
        }
    }
    Item {
        id: maskBox
        x: -g.m; y: -g.m
        width: src.width; height: src.height
        visible: false
        layer.enabled: true; layer.smooth: true; layer.textureSize: Qt.size(Math.ceil(width * GlobalStates.deskScale), Math.ceil(height * GlobalStates.deskScale))
        Rectangle { x: g.m; y: g.m; width: g.width; height: g.height; radius: g.radius; visible: g.shape === "" }
        ShapeItem { x: g.m; y: g.m; width: g.width; height: g.height; shape: g.shape; ownLayer: false; visible: g.shape !== "" }
    }
    MultiEffect {
        x: -g.m; y: -g.m
        width: src.width; height: src.height
        source: src
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        blurMax: Math.max(4, Config.store.desktopWidgetBlur * g.q)
        maskEnabled: true
        maskSource: maskBox
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
}

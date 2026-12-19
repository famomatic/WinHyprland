// end4-pC (illogical-impulse) Appearance의 YASB 이식본. GPL-3.0
// 색(Material 3 역할), 둥글기, 글꼴, 애니메이션 곡선을 한곳에 모은 공통 디자인 값.
pragma Singleton
import QtQuick

QtObject {
    id: root

    readonly property var opt: Config.store

    // 설치된 글꼴 확인. 없으면 Windows 기본 글꼴로 대신한다
    readonly property var installedFonts: Qt.fontFamilies()
    function hasFont(name) { return installedFonts.indexOf(name) >= 0 }
    function pickFont(name, fallback) { return hasFont(name) ? name : fallback }
    readonly property bool hasIconFont: hasFont(opt.fontIcon)
    Component.onCompleted: {
        schemePrev = targetScheme
        if (!hasIconFont) console.warn("[end4] 아이콘 글꼴이 없습니다: " + opt.fontIcon + " (가이드 5-C 참고)")
        if (!hasFont(opt.fontMain)) console.warn("[end4] 글꼴이 없습니다: " + opt.fontMain + " -> Segoe UI Variable 로 대신함")
    }
    readonly property real backgroundTransparency: opt.backgroundTransparency
    readonly property real contentTransparency: opt.contentTransparency

    // ---------------------------------------------------------------- Material 3 색
    // 테마가 바뀌면 0.9초 동안 예전 색에서 새 색으로 부드럽게 넘어간다
    readonly property var targetScheme: ColorUtils.scheme(opt.seedColor, opt.darkMode, opt.schemeVariant === "auto" ? opt.schemeAutoResolved : opt.schemeVariant)
    property var schemeFrom: null
    property var schemePrev: null      // 바로 전 목표 색
    property real blend: 1
    property NumberAnimation blendAnim: NumberAnimation { target: root; property: "blend"; from: 0; to: 1; duration: GlobalStates.schemeFadeMs; easing.type: Easing.InOutQuad }
    onTargetSchemeChanged: {
        if (!targetScheme) return
        if (schemePrev) {
            // 지금 화면에 보이는 색(넘어가는 중이면 그 중간 색)에서 시작
            schemeFrom = blend < 1 && schemeFrom ? mixScheme(schemeFrom, schemePrev, blend) : schemePrev
            blend = 0
            blendAnim.restart()
        }
        schemePrev = targetScheme
    }
    function mixScheme(a, b, t) {
        const out = {}
        for (const k in b) out[k] = a && a[k] !== undefined ? ColorUtils.mix(b[k], a[k], t) : b[k]
        return out
    }
    readonly property var scheme: blend >= 1 || !schemeFrom ? targetScheme : mixScheme(schemeFrom, targetScheme, blend)

    readonly property QtObject m3colors: QtObject {
        readonly property bool darkmode: root.opt.darkMode
        readonly property color m3background: root.scheme.background
        readonly property color m3onBackground: root.scheme.onBackground
        readonly property color m3surface: root.scheme.surface
        readonly property color m3surfaceContainerLowest: root.scheme.surfaceContainerLowest
        readonly property color m3surfaceContainerLow: root.scheme.surfaceContainerLow
        readonly property color m3surfaceContainer: root.scheme.surfaceContainer
        readonly property color m3surfaceContainerHigh: root.scheme.surfaceContainerHigh
        readonly property color m3surfaceContainerHighest: root.scheme.surfaceContainerHighest
        readonly property color m3onSurface: root.scheme.onSurface
        readonly property color m3surfaceVariant: root.scheme.surfaceVariant
        readonly property color m3onSurfaceVariant: root.scheme.onSurfaceVariant
        readonly property color m3inverseSurface: root.scheme.inverseSurface
        readonly property color m3inverseOnSurface: root.scheme.inverseOnSurface
        readonly property color m3outline: root.scheme.outline
        readonly property color m3outlineVariant: root.scheme.outlineVariant
        readonly property color m3shadow: root.scheme.shadow
        readonly property color m3scrim: root.scheme.scrim
        readonly property color m3primary: root.scheme.primary
        readonly property color m3onPrimary: root.scheme.onPrimary
        readonly property color m3primaryContainer: root.scheme.primaryContainer
        readonly property color m3onPrimaryContainer: root.scheme.onPrimaryContainer
        readonly property color m3secondary: root.scheme.secondary
        readonly property color m3onSecondary: root.scheme.onSecondary
        readonly property color m3secondaryContainer: root.scheme.secondaryContainer
        readonly property color m3onSecondaryContainer: root.scheme.onSecondaryContainer
        readonly property color m3tertiary: root.scheme.tertiary
        readonly property color m3onTertiary: root.scheme.onTertiary
        readonly property color m3tertiaryContainer: root.scheme.tertiaryContainer
        readonly property color m3onTertiaryContainer: root.scheme.onTertiaryContainer
        readonly property color m3error: root.scheme.error
        readonly property color m3onError: root.scheme.onError
        readonly property color m3errorContainer: root.scheme.errorContainer
        readonly property color m3onErrorContainer: root.scheme.onErrorContainer
    }

    readonly property QtObject colors: QtObject {
        readonly property var m: root.m3colors
        readonly property color colSubtext: m.m3outline
        // Layer 0 (바, 패널 바탕)
        readonly property color colLayer0Base: m.m3background
        readonly property color colLayer0: ColorUtils.transparentize(colLayer0Base, root.backgroundTransparency)
        readonly property color colUiBackground: colLayer0
        readonly property color colOnLayer0: m.m3onBackground
        readonly property color colLayer0Hover: ColorUtils.mix(colLayer0, colOnLayer0, 0.9)
        readonly property color colLayer0Active: ColorUtils.mix(colLayer0, colOnLayer0, 0.8)
        readonly property color colLayer0Border: ColorUtils.mix(m.m3outlineVariant, colLayer0Base, 0.4)
        // Layer 1 (묶음, 카드)
        readonly property color colLayer1Base: m.m3surfaceContainerLow
        readonly property color colLayer1: ColorUtils.solveOverlayColor(colLayer0Base, colLayer1Base, 1 - root.contentTransparency)
        readonly property color colOnLayer1: m.m3onSurfaceVariant
        readonly property color colOnLayer1Inactive: ColorUtils.mix(colOnLayer1, colLayer1Base, 0.45)
        readonly property color colLayer1Hover: ColorUtils.mix(colLayer1Base, colOnLayer1, 0.92)
        readonly property color colLayer1Active: ColorUtils.mix(colLayer1Base, colOnLayer1, 0.85)
        // Layer 2
        readonly property color colLayer2Base: m.m3surfaceContainer
        readonly property color colLayer2: ColorUtils.solveOverlayColor(colLayer1Base, colLayer2Base, 1 - root.contentTransparency)
        readonly property color colOnLayer2: m.m3onSurface
        readonly property color colLayer2Hover: ColorUtils.mix(colLayer2Base, colOnLayer2, 0.90)
        readonly property color colLayer2Active: ColorUtils.mix(colLayer2Base, colOnLayer2, 0.80)
        // Layer 3, 4
        readonly property color colLayer3: m.m3surfaceContainerHigh
        readonly property color colOnLayer3: m.m3onSurface
        readonly property color colLayer3Hover: ColorUtils.mix(colLayer3, colOnLayer3, 0.90)
        readonly property color colLayer4: m.m3surfaceContainerHighest
        readonly property color colOnLayer4: m.m3onSurface
        // Primary
        readonly property color colPrimary: m.m3primary
        readonly property color colOnPrimary: m.m3onPrimary
        readonly property color colPrimaryHover: ColorUtils.mix(colPrimary, colLayer1Hover, 0.87)
        readonly property color colPrimaryActive: ColorUtils.mix(colPrimary, colLayer1Active, 0.7)
        readonly property color colPrimaryContainer: m.m3primaryContainer
        readonly property color colPrimaryContainerHover: ColorUtils.mix(colPrimaryContainer, colOnPrimaryContainer, 0.9)
        readonly property color colOnPrimaryContainer: m.m3onPrimaryContainer
        // Secondary
        readonly property color colSecondary: m.m3secondary
        readonly property color colOnSecondary: m.m3onSecondary
        readonly property color colSecondaryContainer: m.m3secondaryContainer
        readonly property color colSecondaryContainerHover: ColorUtils.mix(colSecondaryContainer, colOnSecondaryContainer, 0.90)
        readonly property color colSecondaryContainerActive: ColorUtils.mix(colSecondaryContainer, colOnSecondaryContainer, 0.54)
        readonly property color colOnSecondaryContainer: m.m3onSecondaryContainer
        // Tertiary
        readonly property color colTertiary: m.m3tertiary
        readonly property color colOnTertiary: m.m3onTertiary
        readonly property color colTertiaryContainer: m.m3tertiaryContainer
        readonly property color colOnTertiaryContainer: m.m3onTertiaryContainer
        // Surface
        readonly property color colSurfaceContainerLow: m.m3surfaceContainerLow
        readonly property color colSurfaceContainer: m.m3surfaceContainer
        readonly property color colSurfaceContainerHigh: m.m3surfaceContainerHigh
        readonly property color colSurfaceContainerHighest: m.m3surfaceContainerHighest
        readonly property color colOnSurface: m.m3onSurface
        readonly property color colOnSurfaceVariant: m.m3onSurfaceVariant
        // 기타
        readonly property color colTooltip: m.m3inverseSurface
        readonly property color colOnTooltip: m.m3inverseOnSurface
        readonly property color colScrim: ColorUtils.transparentize(m.m3scrim, 0.5)
        readonly property color colShadow: ColorUtils.transparentize(m.m3shadow, 0.7)
        readonly property color colOutline: m.m3outline
        readonly property color colOutlineVariant: m.m3outlineVariant
        readonly property color colError: m.m3error
        readonly property color colOnError: m.m3onError
        readonly property color colErrorContainer: m.m3errorContainer
        readonly property color colOnErrorContainer: m.m3onErrorContainer
    }

    function getColorFromName(name) {
        switch (name) {
        case "primary": return colors.colPrimary
        case "secondary": return colors.colSecondary
        case "tertiary": return colors.colTertiary
        case "primaryContainer": return colors.colPrimaryContainer
        case "secondaryContainer": return colors.colSecondaryContainer
        case "tertiaryContainer": return colors.colTertiaryContainer
        case "surfaceContainer": return colors.colSurfaceContainer
        case "layer0": return colors.colLayer0
        case "layer1": return colors.colLayer1
        default: return colors.colLayer1
        }
    }
    function getOnColorFromName(name) {
        switch (name) {
        case "primary": return colors.colOnPrimary
        case "secondary": return colors.colOnSecondary
        case "tertiary": return colors.colOnTertiary
        case "primaryContainer": return colors.colOnPrimaryContainer
        case "secondaryContainer": return colors.colOnSecondaryContainer
        case "tertiaryContainer": return colors.colOnTertiaryContainer
        case "surfaceContainer": return colors.colOnSurface
        default: return colors.colOnLayer1
        }
    }

    // ---------------------------------------------------------------- 둥글기
    readonly property QtObject rounding: QtObject {
        readonly property int unsharpen: 2
        readonly property int unsharpenmore: 6
        readonly property int verysmall: 8
        readonly property int small: 12
        readonly property int normal: 17
        readonly property int large: 23
        readonly property int verylarge: 30
        readonly property int full: 9999
        readonly property int screenRounding: large
        readonly property int windowRounding: 18
    }

    // ---------------------------------------------------------------- 글꼴
    readonly property QtObject font: QtObject {
        readonly property QtObject family: QtObject {
            readonly property string main: root.pickFont(root.opt.fontMain, "Segoe UI Variable Text")
            readonly property string numbers: root.pickFont(root.opt.fontNumbers, "Segoe UI Variable Text")
            readonly property string title: root.pickFont(root.opt.fontMain, "Segoe UI Variable Display")
            readonly property string iconMaterial: root.opt.fontIcon
            readonly property string monospace: root.opt.fontMono
        }
        readonly property QtObject pixelSize: QtObject {
            readonly property int smallest: 10
            readonly property int smaller: 12
            readonly property int smallie: 13
            readonly property int small: 15
            readonly property int normal: 16
            readonly property int large: 17
            readonly property int larger: 19
            readonly property int huge: 22
            readonly property int hugeass: 23
            readonly property int title: huge
        }
    }

    // ---------------------------------------------------------------- 애니메이션 곡선 (Material 3 Expressive)
    readonly property QtObject animationCurves: QtObject {
        readonly property list<real> expressiveFastSpatial: [0.42, 1.67, 0.21, 0.90, 1, 1]
        readonly property list<real> expressiveDefaultSpatial: [0.38, 1.21, 0.22, 1.00, 1, 1]
        readonly property list<real> expressiveSlowSpatial: [0.39, 1.29, 0.35, 0.98, 1, 1]
        readonly property list<real> expressiveEffects: [0.34, 0.80, 0.34, 1.00, 1, 1]
        readonly property list<real> emphasized: [0.05, 0, 2 / 15, 0.06, 1 / 6, 0.4, 5 / 24, 0.82, 0.25, 1, 1, 1]
        readonly property list<real> emphasizedAccel: [0.3, 0, 0.8, 0.15, 1, 1]
        readonly property list<real> emphasizedDecel: [0.05, 0.7, 0.1, 1, 1, 1]
        readonly property list<real> standard: [0.2, 0, 0, 1, 1, 1]
        readonly property list<real> standardAccel: [0.3, 0, 1, 1, 1, 1]
        readonly property list<real> standardDecel: [0, 0, 0, 1, 1, 1]
    }

    // 각 동작의 길이(ms)와 곡선. 사용 예:
    //   Behavior on x { NumberAnimation { duration: Appearance.animation.elementMove.duration
    //       easing.type: Easing.BezierSpline; easing.bezierCurve: Appearance.animation.elementMove.bezierCurve } }
    readonly property QtObject animation: QtObject {
        readonly property QtObject elementMove: QtObject {
            readonly property int duration: 500
            readonly property list<real> bezierCurve: root.animationCurves.expressiveDefaultSpatial
        }
        readonly property QtObject elementMoveSmall: QtObject {
            readonly property int duration: 350
            readonly property list<real> bezierCurve: root.animationCurves.expressiveFastSpatial
        }
        readonly property QtObject elementMoveEnter: QtObject {
            readonly property int duration: 400
            readonly property list<real> bezierCurve: root.animationCurves.emphasizedDecel
        }
        readonly property QtObject elementMoveExit: QtObject {
            readonly property int duration: 200
            readonly property list<real> bezierCurve: root.animationCurves.emphasizedAccel
        }
        readonly property QtObject elementMoveFast: QtObject {
            readonly property int duration: 200
            readonly property list<real> bezierCurve: root.animationCurves.expressiveEffects
        }
        readonly property QtObject elementResize: QtObject {
            readonly property int duration: 300
            readonly property list<real> bezierCurve: root.animationCurves.emphasized
        }
        readonly property QtObject clickBounce: QtObject {
            readonly property int duration: 400
            readonly property list<real> bezierCurve: root.animationCurves.expressiveDefaultSpatial
        }
    }

    // ---------------------------------------------------------------- 크기
    readonly property QtObject sizes: QtObject {
        readonly property real baseBarHeight: 40
        readonly property real elevationMargin: 10
        readonly property real gapsOut: 5
        readonly property real mediaControlsWidth: 440
        readonly property real notificationPopupWidth: 410
        readonly property real osdWidth: 180
        readonly property real sidebarWidth: 460
    }
}

// end4-pC 설정의 색 이름("primary", "secondaryContainer" ...)을 지금 테마 색으로 바꾼다. GPL-3.0
import QtQuick
import "../../end4"

QtObject {
    function get(name, fallback) {
        const c = Appearance.colors
        switch (String(name || "")) {
        case "primary": return c.colPrimary
        case "onPrimary": return c.colOnPrimary
        case "primaryContainer": return c.colPrimaryContainer
        case "onPrimaryContainer": return c.colOnPrimaryContainer
        case "secondary": return c.colSecondary
        case "onSecondary": return c.colOnSecondary
        case "secondaryContainer": return c.colSecondaryContainer
        case "onSecondaryContainer": return c.colOnSecondaryContainer
        case "tertiary": return c.colTertiary
        case "onTertiary": return c.colOnTertiary
        case "tertiaryContainer": return c.colTertiaryContainer
        case "onTertiaryContainer": return c.colOnTertiaryContainer
        case "error": return c.colError
        case "errorContainer": return c.colErrorContainer
        case "surface": case "background": case "layer0": return c.colLayer0
        case "surfaceContainer": return c.colSurfaceContainer
        case "surfaceContainerHigh": return c.colSurfaceContainerHigh
        case "surfaceContainerHighest": return c.colSurfaceContainerHighest
        case "onSurface": case "onBackground": return c.colOnSurface
        case "onSurfaceVariant": case "subtext": return c.colOnSurfaceVariant
        case "outline": return c.colOutline
        case "white": return "#ffffff"
        case "black": return "#000000"
        default:
            if (/^#[0-9a-fA-F]{6,8}$/.test(String(name))) return name
            // 원본처럼 "layer0" -> colLayer0 같은 이름도 찾아 본다
            if (name) { const k = "col" + String(name).charAt(0).toUpperCase() + String(name).slice(1); if (c[k] !== undefined) return c[k] }
            return fallback !== undefined ? fallback : c.colPrimary
        }
    }
}

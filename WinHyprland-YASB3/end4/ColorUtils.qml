// end4-pC (illogical-impulse) ColorUtils의 YASB 이식본. GPL-3.0
pragma Singleton
import QtQuick

QtObject {
    function clamp01(x) { return Math.max(0, Math.min(1, x)) }

    // percentage = 1 이면 color1, 0 이면 color2
    function mix(color1, color2, percentage = 0.5) {
        const c1 = Qt.color(color1)
        const c2 = Qt.color(color2)
        return Qt.rgba(percentage * c1.r + (1 - percentage) * c2.r,
                       percentage * c1.g + (1 - percentage) * c2.g,
                       percentage * c1.b + (1 - percentage) * c2.b,
                       percentage * c1.a + (1 - percentage) * c2.a)
    }

    function transparentize(color, percentage = 1) {
        const c = Qt.color(color)
        return Qt.rgba(c.r, c.g, c.b, c.a * (1 - percentage))
    }

    function applyAlpha(color, alpha) {
        const c = Qt.color(color)
        return Qt.rgba(c.r, c.g, c.b, clamp01(alpha))
    }

    function isDark(color) {
        return Qt.color(color).hslLightness < 0.5
    }

    function solveOverlayColor(baseColor, targetColor, overlayOpacity) {
        if (overlayOpacity >= 1) return Qt.color(targetColor)
        const bc = Qt.color(baseColor)
        const tc = Qt.color(targetColor)
        const invA = 1.0 - overlayOpacity
        return Qt.rgba(clamp01((tc.r - bc.r * invA) / overlayOpacity),
                       clamp01((tc.g - bc.g * invA) / overlayOpacity),
                       clamp01((tc.b - bc.b * invA) / overlayOpacity),
                       overlayOpacity)
    }

    // ---------------------------------------------------------------- Material 3 색 (matugen 근사)
    // HCT 대신 CIE LCh 를 쓴다. 톤(T)은 HCT 와 같은 L* 이라 밝기 단계는 원본과 같고, 색상·채도만 약간 다르다.
    function srgbToLinear(c) { return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4) }
    function linearToSrgb(c) { return c <= 0.0031308 ? c * 12.92 : 1.055 * Math.pow(c, 1 / 2.4) - 0.055 }
    function labF(t) { return t > 216 / 24389 ? Math.cbrt(t) : (24389 / 27 * t + 16) / 116 }
    function labFInv(f) { const f3 = f * f * f; return f3 > 216 / 24389 ? f3 : (116 * f - 16) / (24389 / 27) }
    // r, g, b (0..1) -> [L, C, h(도)]
    function rgbToLch(r, g, b) {
        const R = srgbToLinear(r), G = srgbToLinear(g), B = srgbToLinear(b)
        const X = (0.4124 * R + 0.3576 * G + 0.1805 * B) / 0.95047
        const Y = 0.2126 * R + 0.7152 * G + 0.0722 * B
        const Z = (0.0193 * R + 0.1192 * G + 0.9505 * B) / 1.08883
        const fx = labF(X), fy = labF(Y), fz = labF(Z)
        const L = 116 * fy - 16, a = 500 * (fx - fy), bb = 200 * (fy - fz)
        let h = Math.atan2(bb, a) * 180 / Math.PI
        if (h < 0) h += 360
        return [L, Math.sqrt(a * a + bb * bb), h]
    }
    function lchToRgbRaw(L, C, h) {
        const a = C * Math.cos(h * Math.PI / 180), b = C * Math.sin(h * Math.PI / 180)
        const fy = (L + 16) / 116, fx = fy + a / 500, fz = fy - b / 200
        const X = labFInv(fx) * 0.95047, Y = labFInv(fy), Z = labFInv(fz) * 1.08883
        const R = 3.2406 * X - 1.5372 * Y - 0.4986 * Z
        const G = -0.9689 * X + 1.8758 * Y + 0.0415 * Z
        const B = 0.0557 * X - 0.2040 * Y + 1.0570 * Z
        return [linearToSrgb(R), linearToSrgb(G), linearToSrgb(B)]
    }
    function inGamut(c) { return c[0] >= -0.0005 && c[0] <= 1.0005 && c[1] >= -0.0005 && c[1] <= 1.0005 && c[2] >= -0.0005 && c[2] <= 1.0005 }
    // 색상 h, 채도 C, 톤 T 의 색. 화면에 못 내는 채도면 낼 수 있는 만큼 줄인다
    function hct(h, C, T) {
        if (T <= 0) return Qt.rgba(0, 0, 0, 1)
        if (T >= 100) return Qt.rgba(1, 1, 1, 1)
        let c = lchToRgbRaw(T, C, h)
        if (!inGamut(c)) {
            let lo = 0, hi = C
            for (let i = 0; i < 18; i++) { const mid = (lo + hi) / 2; if (inGamut(lchToRgbRaw(T, mid, h))) lo = mid; else hi = mid }
            c = lchToRgbRaw(T, lo, h)
        }
        return Qt.rgba(clamp01(c[0]), clamp01(c[1]), clamp01(c[2]), 1)
    }
    function rotate(h, hues, rots) {
        for (let i = 0; i < hues.length - 1; i++) if (h >= hues[i] && h < hues[i + 1]) return (h + rots[i] + 360) % 360
        return h
    }

    // 씨앗 색 하나로 Material 3 색 역할을 만든다 (DynamicScheme 의 tonalspot / neutral / vibrant / expressive / monochrome / content)
    function scheme(seed, dark, variant) {
        const sc = Qt.color(seed)
        const lch = rgbToLch(sc.r, sc.g, sc.b)
        const h = lch[2], sChroma = lch[1]
        const k = 1.12      // CAM16 채도 -> LCh 채도 대략
        let p = [h, 36], s = [h, 16], t = [(h + 60) % 360, 24], n = [h, 6], nv = [h, 8]
        if (variant === "neutral") { p = [h, 12]; s = [h, 8]; t = [h, 16]; n = [h, 2]; nv = [h, 2] }
        else if (variant === "vibrant") {
            const hs = [0, 41, 61, 101, 131, 181, 251, 301, 360]
            p = [h, 200]; s = [rotate(h, hs, [18, 15, 10, 12, 15, 18, 15, 12]), 24]; t = [rotate(h, hs, [35, 30, 20, 25, 30, 35, 30, 25]), 32]
            n = [h, 10]; nv = [h, 12]
        } else if (variant === "expressive") {
            const hs = [0, 21, 51, 121, 151, 191, 271, 321, 360]
            p = [(h + 240) % 360, 40]; s = [rotate(h, hs, [45, 95, 45, 20, 45, 90, 45, 45]), 24]; t = [rotate(h, hs, [120, 120, 20, 45, 20, 15, 20, 120]), 32]
            n = [(h + 15) % 360, 8]; nv = [(h + 15) % 360, 12]
        } else if (variant === "monochrome") { p = [h, 0]; s = [h, 0]; t = [h, 0]; n = [h, 0]; nv = [h, 0] }
        else if (variant === "content" || variant === "fidelity") {
            p = [h, sChroma / k]; s = [h, Math.max(sChroma / k - 32, sChroma / k * 0.5)]; t = [(h + 60) % 360, sChroma / k * 0.6]
            n = [h, sChroma / k / 8]; nv = [h, sChroma / k / 8 + 4]
        }
        const P = T => hct(p[0], p[1] * k, T), S = T => hct(s[0], s[1] * k, T), Tt = T => hct(t[0], t[1] * k, T)
        const N = T => hct(n[0], n[1] * k, T), NV = T => hct(nv[0], nv[1] * k, T)
        if (dark) return {
            primary: P(80), onPrimary: P(20), primaryContainer: P(30), onPrimaryContainer: P(90),
            secondary: S(80), onSecondary: S(20), secondaryContainer: S(30), onSecondaryContainer: S(90),
            tertiary: Tt(80), onTertiary: Tt(20), tertiaryContainer: Tt(30), onTertiaryContainer: Tt(90),
            background: N(6), onBackground: N(90), surface: N(6),
            surfaceContainerLowest: N(4), surfaceContainerLow: N(10), surfaceContainer: N(12),
            surfaceContainerHigh: N(17), surfaceContainerHighest: N(22),
            onSurface: N(90), surfaceVariant: NV(30), onSurfaceVariant: NV(80),
            outline: NV(60), outlineVariant: NV(30), inverseSurface: N(90), inverseOnSurface: N(20),
            error: "#ffb4ab", onError: "#690005", errorContainer: "#93000a", onErrorContainer: "#ffdad6",
            scrim: "#000000", shadow: "#000000"
        }
        return {
            primary: P(40), onPrimary: P(100), primaryContainer: P(90), onPrimaryContainer: P(10),
            secondary: S(40), onSecondary: S(100), secondaryContainer: S(90), onSecondaryContainer: S(10),
            tertiary: Tt(40), onTertiary: Tt(100), tertiaryContainer: Tt(90), onTertiaryContainer: Tt(10),
            background: N(98), onBackground: N(10), surface: N(98),
            surfaceContainerLowest: N(100), surfaceContainerLow: N(96), surfaceContainer: N(94),
            surfaceContainerHigh: N(92), surfaceContainerHighest: N(90),
            onSurface: N(10), surfaceVariant: NV(90), onSurfaceVariant: NV(30),
            outline: NV(50), outlineVariant: NV(80), inverseSurface: N(20), inverseOnSurface: N(95),
            error: "#ba1a1a", onError: "#ffffff", errorContainer: "#ffdad6", onErrorContainer: "#410002",
            scrim: "#000000", shadow: "#000000"
        }
    }

    // 그림의 색 풍부함 (Hasler-Süsstrunk, 원본 scheme_for_image.py 와 같은 식). 0..255 RGB 기준
    function colorfulness(px) {
        let n = 0, srg = 0, syb = 0, srg2 = 0, syb2 = 0
        for (let i = 0; i < px.length; i += 4) {
            const R = px[i], G = px[i + 1], B = px[i + 2]
            const rg = Math.abs(R - G), yb = Math.abs(0.5 * (R + G) - B)
            srg += rg; syb += yb; srg2 += rg * rg; syb2 += yb * yb; n++
        }
        if (n === 0) return 0
        const mrg = srg / n, myb = syb / n
        const sdrg = Math.sqrt(Math.max(0, srg2 / n - mrg * mrg)), sdyb = Math.sqrt(Math.max(0, syb2 / n - myb * myb))
        return Math.sqrt(sdrg * sdrg + sdyb * sdyb) + 0.3 * Math.sqrt(mrg * mrg + myb * myb)
    }

    // 그림 픽셀(RGBA 배열)에서 씨앗 색을 고른다 (material-color-utilities Score 근사):
    // 색상별 비율을 모아 이웃 ±15도를 더한 "들뜬 비율" 과 채도로 점수를 매기고, 가장 높은 색을 고른다
    function seedFromPixels(px) {
        const bins = []
        for (let i = 0; i < 360; i++) bins.push({ n: 0, L: 0, C: 0 })
        let total = 0
        for (let i = 0; i < px.length; i += 4) {
            if (px[i + 3] < 128) continue
            const lch = rgbToLch(px[i] / 255, px[i + 1] / 255, px[i + 2] / 255)
            total++
            if (lch[1] < 5) continue
            const b = bins[Math.floor(lch[2]) % 360]
            b.n++; b.L += lch[0]; b.C += lch[1]
        }
        if (total === 0) return "#4285f4"
        const excited = []
        for (let h = 0; h < 360; h++) {
            let e = 0
            for (let d = -14; d <= 15; d++) e += bins[(h + d + 360) % 360].n
            excited.push(e / total)
        }
        let best = -1, bestScore = -1e9
        for (let h = 0; h < 360; h++) {
            const b = bins[h]
            if (b.n === 0) continue
            const chroma = b.C / b.n
            if (chroma < 15 || excited[h] < 0.01) continue
            const score = excited[h] * 100 * 0.7 + (chroma - 48) * (chroma < 48 ? 0.1 : 0.3)
            if (score > bestScore) { bestScore = score; best = h }
        }
        if (best < 0) return "#4285f4"
        // 고른 색상 둘레 ±15도 픽셀들의 평균 밝기·채도
        let n = 0, L = 0, C = 0
        for (let d = -15; d <= 15; d++) { const b = bins[(best + d + 360) % 360]; n += b.n; L += b.L; C += b.C }
        const c = hct(best + 0.5, C / n, Math.max(30, Math.min(70, L / n)))
        return "#" + [c.r, c.g, c.b].map(v => ("0" + Math.round(v * 255).toString(16)).slice(-2)).join("")
    }
}

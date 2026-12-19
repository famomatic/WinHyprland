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


    // ---------------------------------------------------------------- 색 공간 (sRGB, CIE Lab, OKLab)
    function srgbToLinear(c) { return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4) }
    function linearToSrgb(c) { return c <= 0.0031308 ? c * 12.92 : 1.055 * Math.pow(c, 1 / 2.4) - 0.055 }
    function labF(t) { return t > 216 / 24389 ? Math.cbrt(t) : (24389 / 27 * t + 16) / 116 }
    function labFInv(f) { const f3 = f * f * f; return f3 > 216 / 24389 ? f3 : (116 * f - 16) / (24389 / 27) }
    function hex2(c) { return ("0" + Math.round(clamp01(c) * 255).toString(16)).slice(-2) }
    function toHex(c) { return "#" + hex2(c.r) + hex2(c.g) + hex2(c.b) }

    // r, g, b (0..1) -> [L, a, b] (CIE Lab, D65). 색 차이(ΔE) 계산용
    function rgbToLab(r, g, b) {
        const R = srgbToLinear(r), G = srgbToLinear(g), B = srgbToLinear(b)
        const fx = labF((0.4124 * R + 0.3576 * G + 0.1805 * B) / 0.95047)
        const fy = labF(0.2126 * R + 0.7152 * G + 0.0722 * B)
        const fz = labF((0.0193 * R + 0.1192 * G + 0.9505 * B) / 1.08883)
        return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)]
    }
    // 두 색(#rrggbb 등)의 차이 (CIE76 ΔE). 1 이면 거의 안 보이고, 5 안팎이면 나란히 놓았을 때 보이는 정도
    function deltaE(c1, c2) {
        const a = Qt.color(c1), b = Qt.color(c2)
        const la = rgbToLab(a.r, a.g, a.b), lb = rgbToLab(b.r, b.g, b.b)
        return Math.sqrt((la[0] - lb[0]) * (la[0] - lb[0]) + (la[1] - lb[1]) * (la[1] - lb[1]) + (la[2] - lb[2]) * (la[2] - lb[2]))
    }
    // OKLab 채도 (밝기와 거의 무관하게 "색이 얼마나 있나"를 잰다). 입력은 선형 RGB 0..1
    function oklabChroma(R, G, B) {
        const l = Math.cbrt(0.4122214708 * R + 0.5363325363 * G + 0.0514459929 * B)
        const m = Math.cbrt(0.2119034982 * R + 0.6806995451 * G + 0.1073969566 * B)
        const s = Math.cbrt(0.0883024619 * R + 0.2817188376 * G + 0.6299787005 * B)
        const a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
        const b = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
        return Math.sqrt(a * a + b * b)
    }

    // ---------------------------------------------------------------- HCT (CAM16 색상·채도 + L* 톤). material-color-utilities 이식
    // 시야 조건은 라이브러리 기본값과 같다 (D65 흰색, 적응 휘도 ≈ 11.7, 배경 L*50, 주변 평균)
    readonly property var cam: {
        const Y50 = 100 * labFInv((50 + 16) / 116)                        // L*50 의 Y (0..100)
        const La = 200 / Math.PI * Y50 / 100
        const w = [95.047, 100.0, 108.883]
        const rW = 0.401288 * w[0] + 0.650173 * w[1] - 0.051461 * w[2]
        const gW = -0.250268 * w[0] + 1.204414 * w[1] + 0.045854 * w[2]
        const bW = -0.002079 * w[0] + 0.048952 * w[1] + 0.953127 * w[2]
        const f = 1.0, c = 0.69, nc = 1.0
        const d = Math.max(0, Math.min(1, f * (1 - (1 / 3.6) * Math.exp((-La - 42) / 92))))
        const D = [d * (100 / rW) + 1 - d, d * (100 / gW) + 1 - d, d * (100 / bW) + 1 - d]
        const k = 1 / (5 * La + 1), k4 = k * k * k * k, k4F = 1 - k4
        const fl = k4 * La + 0.1 * k4F * k4F * Math.cbrt(5 * La)
        const n = Y50 / w[1]
        const z = 1.48 + Math.sqrt(n)
        const nbb = 0.725 / Math.pow(n, 0.2)
        const adapt = (v, i) => { const t = Math.pow(fl * D[i] * v / 100, 0.42); return 400 * t / (t + 27.13) }
        const aw = (40 * adapt(rW, 0) + 20 * adapt(gW, 1) + adapt(bW, 2)) / 20 * nbb
        return { fl: fl, D: D, n: n, z: z, nbb: nbb, aw: aw, c: c, nc: nc }
    }
    function yFromLstar(L) { return 100 * labFInv((L + 16) / 116) }
    function lstarFromY(Y) { return 116 * labF(Y / 100) - 16 }

    // r, g, b (0..1) -> [색상(도, CAM16), 채도(CAM16), 톤(L*)]
    function rgbToHct(r, g, b) {
        const v = cam
        const R = srgbToLinear(r) * 100, G = srgbToLinear(g) * 100, B = srgbToLinear(b) * 100
        const X = 0.41233895 * R + 0.35762064 * G + 0.18051042 * B
        const Y = 0.2126 * R + 0.7152 * G + 0.0722 * B
        const Z = 0.01932141 * R + 0.11916382 * G + 0.95034478 * B
        const rC = 0.401288 * X + 0.650173 * Y - 0.051461 * Z
        const gC = -0.250268 * X + 1.204414 * Y + 0.045854 * Z
        const bC = -0.002079 * X + 0.048952 * Y + 0.953127 * Z
        const ad = (cc, i) => { const x = v.D[i] * cc; const t = Math.pow(v.fl * Math.abs(x) / 100, 0.42); return (x < 0 ? -1 : 1) * 400 * t / (t + 27.13) }
        const rA = ad(rC, 0), gA = ad(gC, 1), bA = ad(bC, 2)
        const a = (11 * rA - 12 * gA + bA) / 11
        const bb = (rA + gA - 2 * bA) / 9
        const u = (20 * rA + 20 * gA + 21 * bA) / 20
        const p2 = (40 * rA + 20 * gA + bA) / 20
        let h = Math.atan2(bb, a) * 180 / Math.PI
        if (h < 0) h += 360
        const hr = h * Math.PI / 180
        const J = 100 * Math.pow(p2 * v.nbb / v.aw, v.c * v.z)
        const ecc = 0.25 * (Math.cos(hr + 2) + 3.8)
        const t = 50000 / 13 * ecc * v.nc * v.nbb * Math.sqrt(a * a + bb * bb) / (u + 0.305)
        const alpha = Math.pow(t, 0.9) * Math.pow(1.64 - Math.pow(0.29, v.n), 0.73)
        return [h, alpha * Math.sqrt(J / 100), lstarFromY(Y)]
    }
    // (J, 채도, 색상) -> 선형 RGB 0..100 (범위 밖일 수도 있다)
    function camToLinrgb(J, C, h) {
        const v = cam
        const alpha = (C === 0 || J === 0) ? 0 : C / Math.sqrt(J / 100)
        const t = Math.pow(alpha / Math.pow(1.64 - Math.pow(0.29, v.n), 0.73), 1 / 0.9)
        const hr = h * Math.PI / 180
        const ecc = 0.25 * (Math.cos(hr + 2) + 3.8)
        const ac = v.aw * Math.pow(J / 100, 1 / v.c / v.z)
        const p1 = ecc * (50000 / 13) * v.nc * v.nbb
        const p2 = ac / v.nbb
        const hS = Math.sin(hr), hC = Math.cos(hr)
        const gamma = 23 * (p2 + 0.305) * t / (23 * p1 + 11 * t * hC + 108 * t * hS)
        const a = gamma * hC, b = gamma * hS
        const rA = (460 * p2 + 451 * a + 288 * b) / 1403
        const gA = (460 * p2 - 891 * a - 261 * b) / 1403
        const bA = (460 * p2 - 220 * a - 6300 * b) / 1403
        const un = (x, i) => { const ax = Math.abs(x); const base = Math.max(0, 27.13 * ax / (400 - ax)); return (x < 0 ? -1 : 1) * (100 / v.fl) * Math.pow(base, 1 / 0.42) / v.D[i] }
        const rF = un(rA, 0), gF = un(gA, 1), bF = un(bA, 2)
        const X = 1.86206786 * rF - 1.01125463 * gF + 0.14918677 * bF
        const Y = 0.38752654 * rF + 0.62144744 * gF - 0.00897398 * bF
        const Z = -0.01584150 * rF - 0.03412294 * gF + 1.04996444 * bF
        const lin = [3.2413774792 * X - 1.5376652403 * Y - 0.4988536685 * Z,
                     -0.9691452513 * X + 1.8758853451 * Y + 0.0415658562 * Z,
                     0.0556209369 * X - 0.2039552456 * Y + 1.0571799111 * Z]
        return lin
    }
    function inGamut(lin) { return lin[0] >= -0.05 && lin[0] <= 100.05 && lin[1] >= -0.05 && lin[1] <= 100.05 && lin[2] >= -0.05 && lin[2] <= 100.05 }
    // 목표 Y(0..100)가 되는 J 를 뉴턴법으로 찾는다. 중간에 범위 밖이어도 계속 풀고, 끝에서 화면에 낼 수 있는 색이 아니면 null
    function solveJ(h, C, y) {
        let j = Math.sqrt(y) * 11
        let lin = null
        for (let i = 0; i < 10; i++) {
            lin = camToLinrgb(j, C, h)
            const fn = 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]
            if (Math.abs(fn - y) < 0.002) return inGamut(lin) ? lin : null
            if (!(fn > 0)) return null
            j = j - (fn - y) * j / (2 * fn)
        }
        return null
    }
    // 색상 h, 채도 C, 톤 T 의 색. 화면에 못 내는 채도면 톤은 그대로 두고 낼 수 있는 만큼 채도를 줄인다
    function hct(h, C, T) {
        if (T <= 0) return Qt.rgba(0, 0, 0, 1)
        if (T >= 100) return Qt.rgba(1, 1, 1, 1)
        const y = yFromLstar(T)
        const g = clamp01(linearToSrgb(y / 100))
        let best = [y, y, y]
        if (C >= 0.5) {
            const hh = ((h % 360) + 360) % 360
            let r = solveJ(hh, C, y)
            if (r !== null) best = r
            else {
                let lo = 0, hi = C
                for (let i = 0; i < 13; i++) {
                    const mid = (lo + hi) / 2
                    r = solveJ(hh, mid, y)
                    if (r !== null) { best = r; lo = mid } else hi = mid
                }
            }
        }
        return Qt.rgba(clamp01(linearToSrgb(Math.max(0, best[0]) / 100)), clamp01(linearToSrgb(Math.max(0, best[1]) / 100)),
                       clamp01(linearToSrgb(Math.max(0, best[2]) / 100)), 1)
    }
    function rotate(h, hues, rots) {
        for (let i = 0; i < hues.length - 1; i++) if (h >= hues[i] && h < hues[i + 1]) return (h + rots[i] + 360) % 360
        return h
    }

    // ---------------------------------------------------------------- 글자 대비 (WCAG)
    function luminance(color) {
        const c = Qt.color(color)
        return 0.2126 * srgbToLinear(c.r) + 0.7152 * srgbToLinear(c.g) + 0.0722 * srgbToLinear(c.b)
    }
    function contrast(c1, c2) {
        const a = luminance(c1), b = luminance(c2)
        return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05)
    }
    // fg 가 bg 위에서 minRatio 대비가 안 되면, 배경이 어두우면 흰색 쪽으로·밝으면 검정 쪽으로 가장 조금만 밀어 맞춘다
    function ensureContrast(fg, bg, minRatio = 4.5) {
        const f = Qt.color(fg)
        if (contrast(f, bg) >= minRatio) return f
        const target = luminance(bg) < 0.18 ? Qt.rgba(1, 1, 1, 1) : Qt.rgba(0, 0, 0, 1)
        let lo = 0, hi = 1
        for (let i = 0; i < 12; i++) { const mid = (lo + hi) / 2; if (contrast(mix(target, f, mid), bg) >= minRatio) hi = mid; else lo = mid }
        return mix(target, f, hi)
    }
    // 글자색 ← 바탕색 짝: 4.5:1 미만이면 글자색의 톤을 밀어 올린다/내린다 (톤 규칙대로면 이미 넘지만, 색 범위 때문에 어긋나는 경우를 막는다)
    readonly property var contrastPairs: [
        ["onPrimary", "primary"], ["onPrimaryContainer", "primaryContainer"],
        ["onSecondary", "secondary"], ["onSecondaryContainer", "secondaryContainer"],
        ["onTertiary", "tertiary"], ["onTertiaryContainer", "tertiaryContainer"],
        ["onBackground", "background"], ["onSurface", "surface"], ["onSurface", "surfaceContainerHighest"],
        ["onSurfaceVariant", "surfaceContainerHighest"], ["inverseOnSurface", "inverseSurface"],
        ["onError", "error"], ["onErrorContainer", "errorContainer"]
    ]
    function guardContrast(s) {
        for (let i = 0; i < contrastPairs.length; i++) {
            const fg = contrastPairs[i][0], bg = contrastPairs[i][1]
            s[fg] = ensureContrast(s[fg], s[bg], 4.5)
        }
        return s
    }

    // ---------------------------------------------------------------- Material 3 색 (matugen 과 같은 HCT 기준)
    // 씨앗 색 하나로 Material 3 색 역할을 만든다 (DynamicScheme 의 tonalspot / neutral / vibrant / expressive / monochrome / content)
    function scheme(seed, dark, variant) {
        const sc = Qt.color(seed)
        const hct0 = rgbToHct(sc.r, sc.g, sc.b)
        const h = hct0[0], sChroma = hct0[1]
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
            p = [h, sChroma]; s = [h, Math.max(sChroma - 32, sChroma * 0.5)]; t = [(h + 60) % 360, sChroma * 0.6]
            n = [h, sChroma / 8]; nv = [h, sChroma / 8 + 4]
        }
        const P = T => hct(p[0], p[1], T), S = T => hct(s[0], s[1], T), Tt = T => hct(t[0], t[1], T)
        const N = T => hct(n[0], n[1], T), NV = T => hct(nv[0], nv[1], T)
        if (dark) return guardContrast({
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
        })
        return guardContrast({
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
        })
    }

    // ---------------------------------------------------------------- 그림에서 색 읽기
    // 그림의 색 풍부함: 픽셀마다 OKLab 채도를 재서 평균 (x100). 밝기와 거의 무관해서 어두운 밤 그림도 색이 있으면 값이 나온다
    // 대략: 회색조 < 1, 어두운 남색 밤하늘 3~6, 알록달록한 사진 8 이상. 기준은 neutralBelow
    readonly property real neutralBelow: 2.5
    function colorfulness(px) {
        let n = 0, sum = 0
        for (let i = 0; i < px.length; i += 4) {
            if (px[i + 3] < 128) continue
            sum += oklabChroma(srgbToLinear(px[i] / 255), srgbToLinear(px[i + 1] / 255), srgbToLinear(px[i + 2] / 255)); n++
        }
        return n === 0 ? 0 : 100 * sum / n
    }

    // 그림 픽셀(RGBA 배열)에서 씨앗 색을 고른다 (material-color-utilities Score 근사, HCT 기준):
    // 색상별 비율을 모아 이웃 ±15도를 더한 "들뜬 비율" 과 채도로 점수를 매기고, 가장 높은 색을 고른다.
    // - 그림이 어두울수록 채도 기준(컷오프·기준 채도)을 같이 낮춘다 (어두운 색은 채도가 구조적으로 작게 나온다)
    // - 작은 영역(창문 불빛 등)은 채도 점수를 비율만큼만 인정하고, 비율이 2% 미만이면 후보에서 뺀다
    function seedFromPixels(px) {
        const cnt = px.length / 4
        const hs = new Float32Array(cnt), cs = new Float32Array(cnt), ts = new Float32Array(cnt)
        let total = 0, toneSum = 0
        for (let i = 0; i < px.length; i += 4) {
            if (px[i + 3] < 128) continue
            const v = rgbToHct(px[i] / 255, px[i + 1] / 255, px[i + 2] / 255)
            hs[total] = v[0]; cs[total] = v[1]; ts[total] = v[2]; toneSum += v[2]; total++
        }
        if (total === 0) return "#4285f4"
        const dim = Math.max(0.4, Math.min(1, toneSum / total / 50))     // 평균 톤 50 이상이면 1, 어두우면 최대 0.4 까지
        const bins = []
        for (let i = 0; i < 360; i++) bins.push({ n: 0, T: 0, C: 0 })
        for (let i = 0; i < total; i++) {
            if (cs[i] < 5 * dim) continue
            const b = bins[Math.floor(hs[i]) % 360]
            b.n++; b.T += ts[i]; b.C += cs[i]
        }
        const excited = []
        for (let h = 0; h < 360; h++) {
            let e = 0
            for (let d = -14; d <= 15; d++) e += bins[(h + d + 360) % 360].n
            excited.push(e / total)
        }
        const cut = 15 * dim, ref = 48 * dim
        let best = -1, bestScore = -1e9
        for (let h = 0; h < 360; h++) {
            const b = bins[h]
            if (b.n === 0) continue
            const chroma = b.C / b.n
            if (chroma < cut || excited[h] < 0.02) continue
            const share = Math.min(1, excited[h] / 0.05)
            const score = excited[h] * 100 * 0.7 + (chroma - ref) * (chroma < ref ? 0.1 : 0.3) * share
            if (score > bestScore) { bestScore = score; best = h }
        }
        if (best < 0) return "#4285f4"
        // 고른 색상 둘레 ±15도 픽셀들의 평균 톤·채도
        let n = 0, T = 0, C = 0
        for (let d = -15; d <= 15; d++) { const b = bins[(best + d + 360) % 360]; n += b.n; T += b.T; C += b.C }
        return toHex(hct(best + 0.5, C / n, Math.max(30, Math.min(70, T / n))))
    }
}

// end4-pC 의 Material 모양(material-shapes.js)을 흉내 낸 간단한 모양 모음. GPL-3.0
// points(이름, 너비, 높이) 는 그 모양의 테두리 점 목록을 준다 (ShapePath 의 PathPolyline 에 그대로 넣는다).
// 원본처럼 정확한 곡선은 아니고, 극좌표 함수나 꼭짓점을 둥글린 다각형으로 비슷하게 그린다.
.pragma library

const STEPS = 200

function polar(f) {
    const p = []
    for (let i = 0; i < STEPS; i++) {
        const t = i / STEPS * Math.PI * 2 - Math.PI / 2
        const r = f(t)
        p.push([r * Math.cos(t), r * Math.sin(t)])
    }
    return p
}

// 꼭짓점을 깎아 둥글린다 (Chaikin)
function chaikin(v, iters) {
    let p = v
    for (let k = 0; k < iters; k++) {
        const q = []
        for (let i = 0; i < p.length; i++) {
            const a = p[i], b = p[(i + 1) % p.length]
            q.push([a[0] * 0.75 + b[0] * 0.25, a[1] * 0.75 + b[1] * 0.25])
            q.push([a[0] * 0.25 + b[0] * 0.75, a[1] * 0.25 + b[1] * 0.75])
        }
        p = q
    }
    return p
}

// 꼭짓점마다 일정한 크기로 둥글린다 (r: 꼭짓점에서 깎는 길이, 변 길이의 비율 상한 0.45)
function roundPoly(v, r) {
    const p = []
    const n = v.length
    for (let i = 0; i < n; i++) {
        const a = v[(i + n - 1) % n], b = v[i], c = v[(i + 1) % n]
        const lab = Math.hypot(a[0] - b[0], a[1] - b[1]), lbc = Math.hypot(c[0] - b[0], c[1] - b[1])
        const d1 = Math.min(r, lab * 0.45), d2 = Math.min(r, lbc * 0.45)
        const p1 = [b[0] + (a[0] - b[0]) / lab * d1, b[1] + (a[1] - b[1]) / lab * d1]
        const p2 = [b[0] + (c[0] - b[0]) / lbc * d2, b[1] + (c[1] - b[1]) / lbc * d2]
        for (let k = 0; k <= 10; k++) {
            const t = k / 10, u = 1 - t
            p.push([u * u * p1[0] + 2 * u * t * b[0] + t * t * p2[0], u * u * p1[1] + 2 * u * t * b[1] + t * t * p2[1]])
        }
    }
    return p
}

function regular(n, r, rot) {
    const p = []
    for (let i = 0; i < n; i++) {
        const t = rot + i / n * Math.PI * 2
        p.push([r * Math.cos(t), r * Math.sin(t)])
    }
    return p
}

function star(n, inner, rot) {
    const p = []
    for (let i = 0; i < n * 2; i++) {
        const t = rot + i / (n * 2) * Math.PI * 2
        const r = i % 2 === 0 ? 1 : inner
        p.push([r * Math.cos(t), r * Math.sin(t)])
    }
    return p
}

// 둥근 사각형 (w, h 는 -1..1 안의 반너비/반높이, r 은 모서리 반지름)
function rrect(hw, hh, r) {
    r = Math.min(r, hw, hh)
    const p = []
    const corners = [[hw - r, -hh + r, -Math.PI / 2], [hw - r, hh - r, 0], [-hw + r, hh - r, Math.PI / 2], [-hw + r, -hh + r, Math.PI]]
    for (const c of corners) {
        for (let i = 0; i <= 12; i++) {
            const t = c[2] + i / 12 * Math.PI / 2
            p.push([c[0] + r * Math.cos(t), c[1] + r * Math.sin(t)])
        }
    }
    return p
}

function rotate(p, deg) {
    const a = deg * Math.PI / 180, c = Math.cos(a), s = Math.sin(a)
    return p.map(q => [q[0] * c - q[1] * s, q[0] * s + q[1] * c])
}

// -1..1 상자에 꽉 차게
function fit(p) {
    let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9
    for (const q of p) { x0 = Math.min(x0, q[0]); y0 = Math.min(y0, q[1]); x1 = Math.max(x1, q[0]); y1 = Math.max(y1, q[1]) }
    const sx = 2 / Math.max(1e-6, x1 - x0), sy = 2 / Math.max(1e-6, y1 - y0)
    return p.map(q => [(q[0] - x0) * sx - 1, (q[1] - y0) * sy - 1])
}

function cookie(n, a) { return polar(t => 1 - a + a * Math.cos(n * (t + Math.PI / 2))) }

function unit(name) {
    // 쿠키 시계용: "SineCookie:14" (물결), "MaterialCookie:9" (둥근 별)
    const m = String(name).match(/^(SineCookie|MaterialCookie):(\d+)$/)
    if (m) {
        const n = Math.max(3, +m[2])
        if (m[1] === "SineCookie") return cookie(n, Math.max(0.03, 0.5 / n))
        const a = Math.min(0.16, 1.2 / n)
        return polar(t => 1 - a + a * Math.pow(Math.abs(Math.cos(n * (t + Math.PI / 2) / 2)), 0.6))
    }
    switch (String(name)) {
    case "Square": return rrect(1, 1, 0.32)
    case "Slanted": return fit(roundPoly([[-0.7, -1], [1, -1], [0.7, 1], [-1, 1]], 0.35))
    case "Arch": {
        const p = []
        for (let i = 0; i <= 40; i++) { const t = Math.PI + i / 40 * Math.PI; p.push([Math.cos(t), Math.sin(t) * 0.9 - 0.1]) }
        return fit(p.concat(rrect(1, 1, 0.18).filter(q => q[1] > 0.2)))
    }
    case "Fan": return fit(roundPoly([[-1, -1], [0.1, -1], [1, -0.1], [1, 1], [-1, 1]], 0.3))
    case "Arrow": return fit(roundPoly([[0, -1], [1, 1], [0, 0.55], [-1, 1]], 0.28))
    case "SemiCircle": {
        const p = []
        for (let i = 0; i <= 60; i++) { const t = Math.PI + i / 60 * Math.PI; p.push([Math.cos(t), Math.sin(t)]) }
        return fit(chaikin(p.concat([[1, 0.15], [-1, 0.15]]), 2))
    }
    case "Oval": return fit(rotate(polar(t => 1 / Math.sqrt(Math.pow(Math.cos(t), 2) + Math.pow(Math.sin(t) / 0.64, 2))), -45))
    case "Pill": return fit(rotate(rrect(1, 0.56, 0.56), -45))
    case "Triangle": case "PixelTriangle": return fit(roundPoly(regular(3, 1, -Math.PI / 2), 0.4))
    case "Diamond": return fit(roundPoly([[0, -1], [0.85, 0], [0, 1], [-0.85, 0]], 0.35))
    case "ClamShell": return fit(roundPoly(regular(8, 1, Math.PI / 8), 0.25))
    case "Pentagon": return fit(roundPoly(regular(5, 1, -Math.PI / 2), 0.35))
    case "Gem": return fit(roundPoly([[-0.5, -1], [0.5, -1], [1, -0.2], [0, 1], [-1, -0.2]], 0.25))
    case "Sunny": return fit(roundPoly(star(8, 0.86, -Math.PI / 2), 0.12))
    case "VerySunny": return fit(roundPoly(star(8, 0.74, -Math.PI / 2), 0.14))
    case "Cookie4Sided": return cookie(4, 0.11)
    case "Cookie6Sided": return cookie(6, 0.075)
    case "Cookie7Sided": return cookie(7, 0.065)
    case "Cookie9Sided": return cookie(9, 0.055)
    case "Cookie12Sided": return cookie(12, 0.045)
    case "Ghostish": {
        const p = []
        for (let i = 0; i <= 40; i++) { const t = Math.PI + i / 40 * Math.PI; p.push([Math.cos(t), Math.sin(t) * 0.8 - 0.2]) }
        for (let i = 0; i <= 40; i++) { const x = 1 - i / 20; p.push([x, 0.85 + 0.12 * Math.cos(x * Math.PI * 1.5)]) }
        return fit(chaikin(p, 2))
    }
    case "Clover4Leaf": return polar(t => 0.62 + 0.38 * Math.abs(Math.cos(2 * (t + Math.PI / 4))))
    case "Clover8Leaf": return polar(t => 0.76 + 0.24 * Math.abs(Math.cos(4 * t)))
    case "Burst": return fit(roundPoly(star(12, 0.74, -Math.PI / 2), 0.06))
    case "SoftBurst": return fit(roundPoly(star(10, 0.8, -Math.PI / 2), 0.14))
    case "Boom": return fit(roundPoly(star(15, 0.6, -Math.PI / 2), 0.04))
    case "SoftBoom": return fit(roundPoly(star(16, 0.7, -Math.PI / 2), 0.1))
    case "Flower": return polar(t => 0.78 + 0.22 * Math.pow(Math.abs(Math.cos(4 * t)), 0.6))
    case "Puffy": return polar(t => 0.86 + 0.14 * Math.abs(Math.cos(3 * t)))
    case "PuffyDiamond": return fit(rotate(polar(t => 0.66 + 0.34 * Math.abs(Math.cos(2 * t))), 45))
    case "Bun": return fit(roundPoly([[-1, -0.6], [-0.4, -1], [0.4, -1], [1, -0.6], [1, 0.6], [0.4, 1], [-0.4, 1], [-1, 0.6]], 0.5))
    case "Heart": {
        const p = []
        for (let i = 0; i < STEPS; i++) {
            const t = i / STEPS * Math.PI * 2
            p.push([16 * Math.pow(Math.sin(t), 3), -(13 * Math.cos(t) - 5 * Math.cos(2 * t) - 2 * Math.cos(3 * t) - Math.cos(4 * t))])
        }
        return fit(p)
    }
    case "PixelCircle": {
        const p = regular(12, 1, Math.PI / 12)
        return fit(p)
    }
    default: return polar(t => 1)   // Circle
    }
}

// 사용 가능한 이름 (설정 화면 목록용)
const names = ["Circle", "Square", "Pill", "Oval", "Arch", "SemiCircle", "Triangle", "Diamond", "Pentagon", "Gem",
               "Sunny", "VerySunny", "Cookie4Sided", "Cookie6Sided", "Cookie7Sided", "Cookie9Sided", "Cookie12Sided",
               "Clover4Leaf", "Clover8Leaf", "Burst", "SoftBurst", "Boom", "SoftBoom", "Flower", "Puffy", "PuffyDiamond",
               "Bun", "Heart", "Ghostish", "Slanted", "Fan", "Arrow", "ClamShell"]

function points(name, w, h) {
    return unit(name).map(q => Qt.point((q[0] + 1) / 2 * w, (q[1] + 1) / 2 * h))
}

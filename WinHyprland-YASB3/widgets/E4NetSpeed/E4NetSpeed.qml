// end4 NetworkSpeed: 바에 내려받기/올리기 속도. 마우스를 올리면 최근 1분 그래프와 이번 연결에서 주고받은 양. GPL-3.0
import QtQuick
import Yasb
import Yasb.Bar
import Yasb.Themes
import "../../end4"

Item {
    id: root
    component Settings: QtObject {
        required property Theme theme
        property int updateInterval: 1000
        // true 면 비트(Mbps), false 면 바이트(MB/s)
        property bool bits: false
    }
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings { theme: root.theme }

    NetworkTrafficMonitor { id: traffic; updateInterval: root.settings.updateInterval; onDataChanged: root.push() }
    readonly property var d: traffic.data || ({})
    property var downHist: []
    property var upHist: []
    function push() {
        const a = downHist.slice(), b = upHist.slice()
        a.push(d.downloadRate || 0); b.push(d.uploadRate || 0)
        while (a.length > 60) a.shift()
        while (b.length > 60) b.shift()
        downHist = a; upHist = b
        graph.requestPaint()
    }
    function fmt(bps) {
        let v = (bps || 0) * (settings.bits ? 8 : 1)
        const u = settings.bits ? ["b", "Kb", "Mb", "Gb"] : ["B", "KB", "MB", "GB"]
        let i = 0
        while (v >= 1000 && i < 3) { v /= 1024; i++ }
        return (v >= 100 || i === 0 ? v.toFixed(0) : v.toFixed(1)) + " " + u[i] + (settings.bits ? "ps" : "/s")
    }
    function size(b) { b = b || 0; return b >= 1073741824 ? (b / 1073741824).toFixed(2) + " GB" : (b / 1048576).toFixed(1) + " MB" }

    TextMetrics { id: tm; font.family: Appearance.font.family.numbers; font.pixelSize: Appearance.font.pixelSize.smaller; text: "999.9 MB/s" }
    implicitWidth: group.implicitWidth
    implicitHeight: group.implicitHeight

    BarGroup {
        id: group
        padding: 10
        spacing: 2
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: -4
            Row {
                spacing: 4
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "download"; iconSize: 14; color: Appearance.colors.colPrimary }
                StyledText { anchors.verticalCenter: parent.verticalCenter; width: tm.advanceWidth; horizontalAlignment: Text.AlignRight
                    text: root.fmt(root.d.downloadRate); font.pixelSize: Appearance.font.pixelSize.smaller; font.features: { "tnum": 1 }; color: Appearance.colors.colOnLayer1 }
            }
            Row {
                spacing: 4
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: "upload_file"; iconSize: 14; color: Appearance.colors.colTertiary }
                StyledText { anchors.verticalCenter: parent.verticalCenter; width: tm.advanceWidth; horizontalAlignment: Text.AlignRight
                    text: root.fmt(root.d.uploadRate); font.pixelSize: Appearance.font.pixelSize.smaller; font.features: { "tnum": 1 }; color: Appearance.colors.colOnLayer1 }
            }
        }
    }

    HoverHandler { id: hover }
    HoverPopup {
        bar: root.bar
        anchorItem: root
        hovered: hover.hovered
        Column {
            spacing: 8
            width: 300
            Row {
                spacing: 8
                MaterialSymbol { anchors.verticalCenter: parent.verticalCenter; text: root.d.isWifi ? "wifi" : "lan"; iconSize: 22; fill: 1; color: Appearance.colors.colPrimary }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    StyledText { text: root.d.profileName || root.d.adapterName || "연결 안 됨"; font.weight: Font.DemiBold; color: Appearance.colors.colOnLayer0 }
                    StyledText { text: root.d.ipAddress || ""; visible: text !== ""; font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext }
                }
            }
            Canvas {
                id: graph
                width: 300; height: 90
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    const all = root.downHist.concat(root.upHist)
                    const max = Math.max(1024, ...all)
                    const draw = (arr, col) => {
                        if (arr.length < 2) return
                        ctx.beginPath()
                        for (let i = 0; i < arr.length; i++) {
                            const x = width - (arr.length - 1 - i) * (width / 59)
                            const y = height - 2 - (arr[i] / max) * (height - 6)
                            if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y)
                        }
                        ctx.strokeStyle = col; ctx.lineWidth = 2; ctx.stroke()
                        ctx.lineTo(width, height); ctx.lineTo(width - (arr.length - 1) * (width / 59), height); ctx.closePath()
                        ctx.fillStyle = Qt.alpha(col, 0.15); ctx.fill()
                    }
                    draw(root.downHist, Appearance.colors.colPrimary)
                    draw(root.upHist, Appearance.colors.colTertiary)
                }
                Rectangle { anchors.fill: parent; color: "transparent"; radius: Appearance.rounding.small; border.width: 1; border.color: Appearance.colors.colOutlineVariant }
            }
            Row {
                spacing: 16
                StyledText { text: "\u2193 " + root.fmt(root.d.downloadRate); color: Appearance.colors.colPrimary }
                StyledText { text: "\u2191 " + root.fmt(root.d.uploadRate); color: Appearance.colors.colTertiary }
            }
            StyledText {
                text: "이번 연결: 받음 " + root.size(root.d.sessionDownloaded) + " \u2022 보냄 " + root.size(root.d.sessionUploaded)
                font.pixelSize: Appearance.font.pixelSize.smaller; color: Appearance.colors.colSubtext
            }
        }
    }
}

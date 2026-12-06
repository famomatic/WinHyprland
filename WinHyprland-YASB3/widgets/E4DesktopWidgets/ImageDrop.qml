// 그림 파일을 끌어다 놓으면 경로를 알려 준다 (원본 위젯들의 DropArea). GPL-3.0
import QtQuick

DropArea {
    id: drop
    property var exts: ["png", "jpg", "jpeg", "webp", "gif", "bmp", "svg", "avif", "tif", "tiff"]
    property bool hover: false
    signal picked(string path)
    function localPath(u) {
        let s = String(u)
        if (s.indexOf("file:///") === 0) s = s.slice(8)
        else if (s.indexOf("file://") === 0) s = s.slice(7)
        try { s = decodeURIComponent(s) } catch (e) {}
        return s.replace(/\//g, "\\")
    }
    onEntered: (e) => { hover = true; e.accept(Qt.CopyAction) }
    onExited: hover = false
    onDropped: (e) => {
        hover = false
        const urls = e.urls || []
        for (const u of urls) {
            const p = localPath(u)
            const ext = String(p).split(".").pop().toLowerCase()
            if (drop.exts.indexOf(ext) >= 0) { drop.picked(p); e.accept(Qt.CopyAction); return }
        }
    }
}

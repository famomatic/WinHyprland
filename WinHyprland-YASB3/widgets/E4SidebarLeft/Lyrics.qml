// end4 Lyrics (scripts/lyrics/lyrics.py) 의 QML 이식본 (E4MediaPanel 전용, 같은 폴더): LRCLIB 에서 싱크 가사를 받아 지금 줄을 알려 준다. GPL-3.0
// title / artist / duration / position / playing 을 넣으면 lines, current, status 가 채워진다.
import QtQuick
import "../../end4"

Item {
    id: root
    property string title: ""
    property string artist: ""
    property real duration: 0       // 초
    property real position: 0       // 초 (NowPlaying 이 띄엄띄엄 알려 주는 값)
    property bool playing: false
    property bool active: true      // false 면 받지 않는다

    property var lines: []          // [{ t: 초, text: 문자열 }]
    property string plain: ""       // 싱크 없는 가사
    property string status: "idle"  // idle | loading | synced | plain | none
    readonly property bool synced: status === "synced"

    // 위치 보간: NowPlaying 위치가 1초마다 오므로 그 사이를 시계로 채운다
    property real basePos: 0
    property real baseAt: 0
    property real now: 0
    onPositionChanged: { basePos = position; baseAt = Date.now(); now = baseAt }
    Timer { interval: 100; repeat: true; running: root.playing && root.synced && root.visibleUse; onTriggered: root.now = Date.now() }
    property bool visibleUse: true
    readonly property real estimated: basePos + (playing ? Math.max(0, now - baseAt) / 1000 : 0)
    readonly property int current: {
        if (!synced) return -1
        const p = estimated + 0.25
        let lo = 0, hi = lines.length - 1, ans = -1
        while (lo <= hi) { const mid = (lo + hi) >> 1; if (lines[mid].t <= p) { ans = mid; lo = mid + 1 } else hi = mid - 1 }
        return ans
    }

    property int requestId: 0

    function parseLrc(text) {
        const out = []
        for (const raw of String(text).split(/\r?\n/)) {
            const tags = raw.match(/\[(\d+):(\d+(?:\.\d+)?)\]/g)
            if (!tags) continue
            const words = raw.replace(/\[[^\]]*\]/g, "").trim()
            for (const tag of tags) {
                const m = tag.match(/\[(\d+):(\d+(?:\.\d+)?)\]/)
                out.push({ t: parseInt(m[1]) * 60 + parseFloat(m[2]), text: words })
            }
        }
        out.sort((a, b) => a.t - b.t)
        return out
    }
    function accept(data) {
        if (data && data.syncedLyrics) { lines = parseLrc(data.syncedLyrics); plain = ""; status = lines.length ? "synced" : "none"; return true }
        if (data && data.plainLyrics) { lines = []; plain = data.plainLyrics; status = "plain"; return true }
        return false
    }
    // 받아 오기는 end4/LyricsStore 가 한다 (캐시와 요청을 모든 위젯이 나눠 쓴다)
    function fetch() {
        const q = LyricsStore.normalize(title, artist)
        if (!active || q.tt === "") { lines = []; plain = ""; status = "idle"; return }
        const id = ++requestId
        if (LyricsStore.cache[q.key] === undefined) { lines = []; plain = ""; status = "loading" }
        LyricsStore.request(q, duration, (found) => {
            if (id !== requestId) return
            if (found && accept(found)) return
            lines = []; plain = ""; status = "none"
        })
    }
    Timer { id: debounce; interval: 600; onTriggered: root.fetch() }
    onTitleChanged: debounce.restart()
    onArtistChanged: debounce.restart()
    onActiveChanged: if (active) debounce.restart()
}

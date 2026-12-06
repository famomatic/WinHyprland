// end4 가사 저장소 (모든 위젯이 함께 쓴다): LRCLIB 요청과 결과 캐시를 한 곳에 둔다. GPL-3.0
// 상단 바 미디어 패널, 왼쪽 사이드바 미디어 페이지, 바탕화면 미디어 위젯이 각자 따로 받아 오던 것을 하나로 합친다.
// 같은 곡은 어느 곳에서 먼저 받든 나머지는 바로 쓰고, 동시에 요청해도 네트워크 요청은 한 번만 나간다.
pragma Singleton
import QtQuick

QtObject {
    property var cache: ({})      // 키 -> 찾은 가사 객체 또는 null (못 찾음)
    property var waiting: ({})    // 키 -> 결과를 기다리는 함수들

    function cleanTitle(t) {
        return String(t || "")
            .replace(/\s*[\(\[][^\)\]]*(official|lyric|audio|video|mv|m\/v|visualizer|live|ver\.|version|remaster)[^\)\]]*[\)\]]/ig, "")
            .replace(/\s*[\(\[]\s*(feat|ft)\.?[^\)\]]*[\)\]]/ig, "")
            .trim()
    }
    function cleanArtist(a) { return String(a || "").replace(/\s*-\s*Topic$/i, "").trim() }

    // 제목·가수를 찾기 좋게 다듬고 캐시 키를 만든다. tt 가 "" 이면 찾을 수 없다
    function normalize(title, artist) {
        const t = cleanTitle(title)
        let a = cleanArtist(artist)
        let tt = t
        if (a === "" && t.indexOf(" - ") > 0) { a = t.split(" - ")[0].trim(); tt = t.split(" - ").slice(1).join(" - ").trim() }
        return { tt: tt, a: a, key: tt + "\u0001" + a }
    }
    function matches(d, t, a) {
        const n = String(d.trackName || d.name || "").toLowerCase()
        const ar = String(d.artistName || "").toLowerCase()
        return (n !== "" && (n.indexOf(t.toLowerCase()) >= 0 || t.toLowerCase().indexOf(n) >= 0)) || (a !== "" && ar.indexOf(a.toLowerCase()) >= 0)
    }

    // q = normalize() 결과. 끝나면 cb(found 또는 null) 를 부른다 (캐시에 있으면 바로)
    function request(q, duration, cb) {
        if (cache[q.key] !== undefined) { cb(cache[q.key]); return }
        if (waiting[q.key]) { waiting[q.key].push(cb); return }
        waiting[q.key] = [cb]
        const enc = encodeURIComponent
        const urls = []
        if (q.a !== "" && duration > 0) urls.push("https://lrclib.net/api/get?track_name=" + enc(q.tt) + "&artist_name=" + enc(q.a) + "&duration=" + Math.round(duration))
        if (q.a !== "") urls.push("https://lrclib.net/api/search?track_name=" + enc(q.tt) + "&artist_name=" + enc(q.a))
        urls.push("https://lrclib.net/api/search?q=" + enc((q.tt + " " + q.a).trim()))
        let transient = false   // 통신 실패(연결 안 됨, 5xx, 429)가 있었으면 "없음"을 캐시하지 않는다 (다음에 다시 시도)
        const finish = (found) => {
            if (found || !transient) {
                if (Object.keys(cache).length >= 200) cache = ({})   // 가사 전문이 끝없이 쌓이지 않게
                cache[q.key] = found
            }
            const list = waiting[q.key] || []
            delete waiting[q.key]
            for (const f of list) f(found)
        }
        const tryNext = (i) => {
            if (i >= urls.length) { finish(null); return }
            const x = new XMLHttpRequest()
            x.onreadystatechange = () => {
                if (x.readyState !== XMLHttpRequest.DONE) return
                let found = null
                if (x.status === 0 || x.status === 429 || x.status >= 500) transient = true
                if (x.status === 200) {
                    try {
                        const d = JSON.parse(x.responseText)
                        if (Array.isArray(d)) found = d.find(e => e.syncedLyrics && matches(e, q.tt, q.a)) || d.find(e => e.syncedLyrics) || d.find(e => e.plainLyrics) || null
                        else found = d
                    } catch (e) { found = null }
                }
                if (found && (found.syncedLyrics || found.plainLyrics)) finish(found)
                else tryNext(i + 1)
            }
            x.open("GET", urls[i])
            x.send()
        }
        tryNext(0)
    }
}

// 계속 새로 나오는 그림(동적 배경 스냅샷)을 깜빡임 없이 바꿔 보여 준다.
// 새 그림은 뒤쪽 Image 에 먼저 읽고, 다 읽으면 앞뒤를 바꾼다. 같은 주소를 쓰는 카드들은 Qt 그림 캐시를 같이 쓴다
import QtQuick

Item {
    id: li
    property string source: ""
    property int fillMode: Image.PreserveAspectCrop
    property int sourceWidth: 480
    property Item front: a
    property Item pending: null
    onSourceChanged: {
        if (source === "") { a.source = ""; b.source = ""; pending = null; return }
        const back = li.front === a ? b : a
        li.pending = back
        back.source = source
    }
    function swap(img) { if (li.pending === img) { li.front = img; li.pending = null } }
    Image { id: a; anchors.fill: parent; asynchronous: true; cache: true; fillMode: li.fillMode; sourceSize.width: li.sourceWidth; visible: li.front === a
        onStatusChanged: if (status === Image.Ready) li.swap(a) }
    Image { id: b; anchors.fill: parent; asynchronous: true; cache: true; fillMode: li.fillMode; sourceSize.width: li.sourceWidth; visible: li.front === b
        onStatusChanged: if (status === Image.Ready) li.swap(b) }
}

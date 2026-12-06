// YASB 기본 미디어 위젯: 가수 표시 + 진행 바
// (YASB 3의 미디어 위젯은 "제목 - 가수" 순서로만 표시한다)
import QtQuick
import Yasb.Widgets

Media {
    settings {
        showArtist: true
        showProgress: true
        showThumbnail: true
        maxLabelWidth: 460
        // 팝업 1.2배
        popupWidth: 336
        imageSize: 192
        popupFont.pixelSize: 15
    }
}

// YASB 기본 날씨 위젯 (대시보드와 같은 도시를 쓴다)
import QtQuick
import Yasb.Widgets

Weather {
    settings {
        hideDecimal: true
        label: "{temp}"
        alternateLabel: "{location} {min_temp} / {max_temp}"
        noLocationLabel: "도시 설정"
        // 팝업 1.2배
        popupWidth: 509
        hourWidth: 64
        popupFont.pixelSize: 15
    }
}

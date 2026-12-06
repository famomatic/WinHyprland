// %USERPROFILE%\.config\yasb\widgets\GlazewmWorkspaces\GlazewmWorkspaces.qml
// YASB 기본 GlazeWM 워크스페이스 위젯을 Astur용으로 색만 바꾼 것.
// Astur는 GlazeWM과 같은 방식(ws://localhost:6123)으로 워크스페이스를 알려 준다.
// (astur.conf: status_bar = yasb, yasb_enabled = true)

import QtQuick
import Yasb.Widgets

GlazewmWorkspaces {
    settings {
        offlineLabel: "Astur 꺼짐"
        monitorExclusive: true
        enableScrollSwitching: true
        // 지금 워크스페이스 = 진한 보라, 다른 모니터에 떠 있는 것 = 옅은 보라
        focusedColor: Qt.alpha("#cba6f7", 0.85)
        activeColor: Qt.alpha("#cba6f7", 0.30)
        hoveredColor: Qt.alpha("#cdd6f4", 0.10)
        spacing: 4
    }
}

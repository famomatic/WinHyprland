// end4-pC 배경 시계 "cookie": 쿠키 모양 판 + 눈금(점·선·큰 숫자) + 시·분·초침(여러 모양) + 날짜(방울·네모·테두리 글자). GPL-3.0
// 크기 230. 색은 원본 그대로: 판 primaryContainer, 시침 primary, 분침 tertiary, 초침 primary.
import QtQuick
import QtQuick.Effects
import "../../end4"

Item {
    id: root
    property real size: 230
    property int sides: Config.store.desktopClockCookieSides
    property bool showDate: Config.store.desktopClockCookieDate
    readonly property string dial: Config.store.desktopCookieDial
    readonly property string hourStyle: Config.store.desktopCookieHourHand
    readonly property string minuteStyle: Config.store.desktopCookieMinuteHand
    readonly property string secondStyle: Config.store.desktopCookieSecondHand
    readonly property string dateStyle: showDate ? Config.store.desktopCookieDateStyle : "hide"
    readonly property bool hourMarks: Config.store.desktopCookieHourMarks
    readonly property bool timeIndicators: Config.store.desktopCookieTimeIndicators
    readonly property bool glass: Config.store.desktopBlurWidgets || Config.store.desktopGlass
    implicitWidth: size
    implicitHeight: size
    property date now: new Date()
    Timer { interval: 1000; running: root.visible; repeat: true; onTriggered: root.now = new Date() }
    readonly property real k: size / 230      // 원본 크기 기준 배율
    readonly property real cx: size / 2
    readonly property string shapeName: (Config.store.desktopCookieSine ? "SineCookie:" : "MaterialCookie:") + Math.max(3, sides)
    readonly property color colBg: Appearance.colors.colPrimaryContainer
    readonly property color colOnBg: ColorUtils.ensureContrast(ColorUtils.mix(Appearance.colors.colSecondary, Appearance.colors.colPrimaryContainer, 0.15), colBg, 4.5)
    readonly property color colInfo: ColorUtils.mix(Appearance.colors.colPrimary, Appearance.colors.colPrimaryContainer, 0.55)

    // ---- 쿠키 판 (계속 돌기 설정이면 30초에 한 바퀴)
    Item {
        id: plate
        anchors.fill: parent
        RotationAnimation on rotation { running: Config.store.desktopCookieRotate && root.visible; from: 0; to: 360; duration: 30000; loops: Animation.Infinite }
        // 그림자
        Item {
            anchors.fill: parent
            visible: !root.glass && Config.store.desktopWidgetShadow
            ShapeItem { id: shadowShape; anchors.fill: parent; shape: root.shapeName; color: Appearance.colors.colShadow; ownLayer: false; visible: false; layer.enabled: true; layer.smooth: true }
            MultiEffect { anchors.fill: parent; anchors.topMargin: 4; anchors.bottomMargin: -4; source: shadowShape; blurEnabled: true; blur: 1; blurMax: 24; opacity: 0.45 }
        }
        Loader { anchors.fill: parent; active: root.glass; sourceComponent: Glass { shape: root.shapeName } }
        ShapeItem { anchors.fill: parent; shape: root.shapeName; color: root.glass ? ColorUtils.transparentize(Appearance.colors.colLayer1, 0.45) : root.colBg }
    }

    // ---- 눈금
    // 점 12개
    Repeater {
        model: root.dial === "dots" ? 12 : 0
        delegate: Item {
            required property int index
            anchors.fill: parent
            rotation: index * 30
            Rectangle { x: root.cx - width / 2; y: 12 * root.k; width: 12 * root.k; height: width; radius: width / 2; color: root.colOnBg }
        }
    }
    // 선: 시 12개 (18x4), 분 60개 (7x2)
    Repeater {
        model: root.dial === "full" ? 60 : 0
        delegate: Item {
            required property int index
            readonly property bool hourLine: index % 5 === 0
            anchors.fill: parent
            rotation: index * 6
            Rectangle { x: root.cx - width / 2; y: 12 * root.k; width: (hourLine ? 4 : 2) * root.k; height: (hourLine ? 18 : 7) * root.k; radius: width / 2; color: root.colOnBg }
        }
    }
    // 큰 숫자 3 6 9 12
    Repeater {
        model: root.dial === "numbers" ? 4 : 0
        delegate: Item {
            required property int index
            anchors.fill: parent
            rotation: (index + 1) * 90
            Text {
                x: root.cx - width / 2; y: 4 * root.k
                width: 80 * root.k; height: 80 * root.k
                rotation: -(index + 1) * 90
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                text: (index + 1) * 3
                font.family: Appearance.font.family.main
                font.pixelSize: 72 * root.k
                font.weight: Font.Black
                color: root.colOnBg
            }
        }
    }

    // ---- 가운데 시 눈금 판 (135)
    Rectangle {
        visible: root.hourMarks
        anchors.centerIn: parent
        width: 135 * root.k; height: width; radius: width / 2
        color: root.colOnBg
        Repeater {
            model: 12
            delegate: Item {
                required property int index
                anchors.fill: parent
                rotation: index * 30
                Rectangle { x: parent.width / 2 - width / 2; y: 8 * root.k; width: 4 * root.k; height: 12 * root.k; radius: width / 2; color: root.colBg }
            }
        }
    }
    // ---- 가운데 시간 글자
    Column {
        visible: root.timeIndicators
        anchors.centerIn: parent
        spacing: -16 * root.k
        Repeater {
            model: [Qt.formatTime(root.now, Config.store.clock24h ? "HH" : "hh"), Qt.formatTime(root.now, "mm")]
            delegate: Text {
                required property string modelData
                anchors.horizontalCenter: parent.horizontalCenter
                text: modelData
                font.family: Appearance.font.family.main
                font.pixelSize: (root.hourMarks ? 40 : 68) * root.k
                font.weight: Font.Bold
                font.features: { "tnum": 1 }
                color: root.hourMarks ? root.colBg : root.colInfo
            }
        }
    }

    // ---- 날짜
    // 방울: 왼쪽 위 오각형(일), 오른쪽 아래 알약(월)
    Item {
        visible: root.dateStyle === "bubble"
        x: 6 * root.k; y: 6 * root.k
        width: 64 * root.k; height: width
        ShapeItem { anchors.fill: parent; shape: "Pentagon"; color: Appearance.colors.colTertiaryContainer }
        Text { anchors.centerIn: parent; text: root.now.getDate(); font.family: Appearance.font.family.main; font.pixelSize: 30 * root.k; font.weight: Font.Black
            color: Appearance.colors.colOnTertiaryContainer }
    }
    Item {
        visible: root.dateStyle === "bubble"
        x: root.size - width - 6 * root.k; y: root.size - height - 6 * root.k
        width: 64 * root.k; height: width
        ShapeItem { anchors.fill: parent; shape: "Pill"; color: Appearance.colors.colSecondaryContainer }
        Text { anchors.centerIn: parent; text: Qt.formatDate(root.now, "MM"); font.family: Appearance.font.family.main; font.pixelSize: 30 * root.k; font.weight: Font.Black
            color: Appearance.colors.colOnSecondaryContainer }
    }
    // 네모: 오른쪽 가운데 오늘 날짜
    Rectangle {
        visible: root.dateStyle === "rect"
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right; anchors.rightMargin: 10 * root.k
        width: 45 * root.k; height: 30 * root.k
        radius: Appearance.rounding.small
        color: ColorUtils.mix(root.colOnBg, Appearance.colors.colSecondaryContainerHover, 0.5)
        Text { anchors.centerIn: parent; text: root.now.getDate(); font.family: Appearance.font.family.main; font.pixelSize: 18 * root.k; font.weight: Font.Bold
            color: Appearance.colors.colOnSecondaryContainer }
    }
    // 테두리: 원을 따라 "요일 날짜" 글자, 초에 맞춰 돈다
    Item {
        visible: root.dateStyle === "border"
        anchors.fill: parent
        readonly property string txt: root.now.toLocaleDateString(Qt.locale("ko_KR"), "ddd dd")
        rotation: root.now.getSeconds() * 6 - txt.length * 6
        Repeater {
            model: parent.txt.length
            delegate: Text {
                required property int index
                readonly property real a: (index * 12 - 90) * Math.PI / 180
                x: root.cx + 90 * root.k * Math.cos(a) - width / 2
                y: root.cx + 90 * root.k * Math.sin(a) - height / 2
                rotation: index * 12
                text: parent.txt[index]
                font.family: Appearance.font.family.main
                font.pixelSize: 26 * root.k
                font.weight: Font.Bold
                color: root.colOnBg
            }
        }
    }

    // ---- 바늘 (12시 방향으로 그린 뒤 돌린다)
    // 시침: fill 72x20 (테두리 4), hollow 테두리만, classic 72x8 (뒤로 15)
    Item {
        visible: root.hourStyle !== "hide"
        anchors.fill: parent
        z: root.hourStyle === "hollow" ? 0 : 2
        rotation: (root.now.getHours() % 12 + root.now.getMinutes() / 60) * 30
        Behavior on rotation { RotationAnimation { duration: 400; direction: RotationAnimation.Clockwise } }
        readonly property real thick: (root.hourStyle === "classic" ? 8 : 20) * root.k
        Rectangle {
            x: root.cx - width / 2
            y: root.cx - 72 * root.k + width / 2 + (root.hourStyle === "classic" ? 15 * root.k : 0)
            width: parent.thick
            height: 72 * root.k + (root.hourStyle === "classic" ? 15 * root.k : 0)
            radius: root.hourStyle === "classic" ? 2 : width / 2
            color: root.hourStyle === "hollow" ? "transparent" : Appearance.colors.colPrimary
            border.width: root.hourStyle === "classic" ? 0 : 4 * root.k
            border.color: Appearance.colors.colPrimary
        }
    }
    // 분침: bold 20, medium 12, thin/classic 5, 길이 95
    Item {
        visible: root.minuteStyle !== "hide"
        anchors.fill: parent
        z: 2
        rotation: (root.now.getMinutes() + root.now.getSeconds() / 60) * 6
        Behavior on rotation { RotationAnimation { duration: 400; direction: RotationAnimation.Clockwise } }
        readonly property real thick: (root.minuteStyle === "bold" ? 20 : root.minuteStyle === "medium" ? 12 : 5) * root.k
        Rectangle {
            x: root.cx - width / 2
            y: root.cx - 95 * root.k + width / 2
            width: parent.thick
            height: 95 * root.k + (root.minuteStyle === "classic" ? 15 * root.k : 0)
            radius: root.minuteStyle === "classic" ? 2 : width / 2
            color: Appearance.colors.colTertiary
        }
    }
    // 초침: dot 동그라미 / line 가는 선 / classic 선 + 작은 동그라미
    Item {
        visible: root.secondStyle !== "hide"
        anchors.fill: parent
        z: root.secondStyle === "line" ? 2 : 3
        rotation: root.now.getSeconds() * 6
        Behavior on rotation { RotationAnimation { duration: 300; direction: RotationAnimation.Clockwise; easing.type: Easing.OutBack } }
        Rectangle {
            visible: root.secondStyle === "dot"
            x: root.cx - width / 2; y: root.cx - 95 * root.k
            width: 20 * root.k; height: width; radius: width / 2
            color: Appearance.colors.colPrimary
        }
        Rectangle {
            visible: root.secondStyle !== "dot"
            x: root.cx - width / 2; y: root.cx - 95 * root.k
            width: 2 * root.k; height: 95 * root.k - 10 * root.k
            color: Appearance.colors.colPrimary
        }
        Rectangle {
            visible: root.secondStyle === "classic"
            x: root.cx - width / 2; y: root.cx - 40 * root.k - width / 2
            width: 14 * root.k; height: width; radius: Appearance.rounding.small
            color: Appearance.colors.colPrimary
        }
    }
    // 가운데 점 (분침이 굵으면 숨기고, 보통이면 판 색)
    Rectangle {
        visible: root.minuteStyle !== "bold"
        z: 4
        anchors.centerIn: parent
        width: 6 * root.k; height: width; radius: width / 2
        color: root.minuteStyle === "medium" ? root.colBg : Appearance.colors.colPrimary
    }
}

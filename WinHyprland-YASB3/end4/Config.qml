// end4-pC 설정의 YASB 이식본. 값은 %USERPROFILE%\.config\yasb\end4\settings.ini 에 저장된다. GPL-3.0
// 나중에 설정 앱이 이 값을 바꾸고, 모든 위젯이 바로 따라 바뀐다.
pragma Singleton
import QtQuick
import QtCore

QtObject {
    id: root

    readonly property Settings store: Settings {
        location: StandardPaths.writableLocation(StandardPaths.HomeLocation) + "/.config/yasb/end4/settings.ini"
        category: "end4"

        // ---------- 색
        // 테마 씨앗 색. 배경화면을 고르면 그 그림의 대표 색으로 바뀐다 (5단계)
        property string seedColor: "#8b7fa8"
        // tonalspot | neutral | vibrant | expressive | monochrome
        property string schemeVariant: "tonalspot"
        // schemeVariant 가 auto 일 때 배경화면 색 풍부함으로 고른 방식 (원본 scheme_for_image: 40 미만 neutral, 그 밖 tonalspot)
        property string schemeAutoResolved: "tonalspot"
        // 테마 색을 Astur 창 테두리·런처 색으로도 맞춘다 (astur.conf 끝에 묶음을 쓴다)
        property bool asturSync: true
        // Windows 작업 표시줄 숨기기 (hidetaskbar.exe). YASB 가 꺼지면 도우미가 작업 표시줄을 되살리고 끝난다
        property bool hideTaskbar: true
        // Astur 워크스페이스: per_monitor = 모니터마다 따로, shared = 모든 모니터를 묶어서 같이 (astur.conf 의 workspace_mode)
        property string asturWorkspaceMode: "per_monitor"
        property bool darkMode: true
        // 바/패널 배경 투명도 (0 = 불투명, 0.3 정도면 반투명)
        property real backgroundTransparency: 0.12
        property real contentTransparency: 0.9

        // ---------- 글꼴
        property string fontMain: "Google Sans Flex"
        property string fontNumbers: "Google Sans Flex"
        property string fontIcon: "Material Symbols Rounded"
        property string fontMono: "JetBrainsMono Nerd Font"

        // ---------- 바
        // hug (화면에 붙은 바) | float (떠 있는 바) | islands (묶음만) | material (색 묶음)
        property string barStyle: "hug"
        property bool barShowBackground: true
        // 바 가운데 워크스페이스 양옆의 스펙트럼 막대. 어느 프리셋에서나 쓸 수 있고, 프리셋 middleLayout 에 visualizer 가 있으면 켜지기만 한다 (없는 프리셋이 꺼 버리지 않는다)
        property bool barVisualizer: true
        // 바 스펙트럼 모양: 막대 수(한쪽), 최대 높이(px), 막대 두께(px), 민감도(0~100, 50 이 보통)
        property int barVizBands: 20
        property int barVizHeight: 18
        property int barVizWidth: 2
        property int barVizSensitivity: 55
        // 소리 막대 갱신 속도(초당 프레임). 바 소리 막대와 다이내믹 아일랜드는 barVizFps, 바탕화면 소리 막대는 desktopVisualizerFps
        property int barVizFps: 30
        property int desktopVisualizerFps: 30
        // 스펙트럼이 소리를 듣는 출력 장치. "auto" 는 Windows 기본 장치. Voicemeeter 를 쓰면 실제 음악이 나가는 장치 이름을 Windows 소리 설정에 보이는 그대로 적는다
        // 예: Voicemeeter AUX Input(VB-Audio Voicemeeter VAIO)
        property string audioSource: "auto"
        // 바의 묶음 색: layer1 | primaryContainer | secondaryContainer | surfaceContainer
        property string barGroupColor: "layer1"
        // 시스템 사용량 표시: outline (테두리 원) | filled (채운 원)
        property string resourcesStyle: "outline"
        property bool clock24h: true
        property bool showSeconds: false
        property int workspacesShown: 10

        // ---------- 오른쪽 사이드바
        property int sidebarWidth: 460
        property bool sidebarShowBanner: true
        property bool sidebarShowSliders: true
        property bool sidebarShowMicSlider: false
        property bool sidebarShowMedia: true
        property bool sidebarShowBottom: true
        property bool sidebarBottomCollapsed: false
        property int sidebarBottomTab: 0
        // 할 일 목록 (JSON)
        property string todoJson: "[]"
        // 집중 타이머 (분)
        property int pomodoroFocus: 25
        property int pomodoroBreak: 5

        // ---------- 알림 팝업 / OSD / 미디어
        // true 면 end4 알림 팝업을 띄우지 않는다 (알림은 사이드바에 계속 쌓임)
        property bool notificationsSilent: false
        property int notificationTimeout: 7000
        property int osdTimeout: 1000
        property bool mediaLyrics: true

        // ---------- 독 / 화면 모서리
        property bool dockEnable: true
        // true 면 독이 늘 보인다. false 면 화면 맨 아래에 마우스를 대면 올라온다
        property bool dockPinned: false
        property int dockIconSize: 36
        property bool screenCorners: true

        // ---------- 왼쪽 사이드바
        property string sidebarLeftPage: "home"
        // AI: gemini 또는 openai (OpenAI 호환: OpenRouter, Ollama 등. aiEndpoint 로 주소 지정)
        property string aiProvider: "gemini"
        property string aiApiKey: ""
        // 비우면 gemini 는 쓸 수 있는 flash 모델을 자동으로 고른다
        property string aiModel: ""
        property string aiEndpoint: "https://api.openai.com/v1"
        property string aiSystemPrompt: "You are a helpful assistant inside a Windows desktop sidebar. Answer in the user's language, concisely, using Markdown."
        property string translatorSource: "auto"
        property string translatorTarget: "ko"
        property string sportsLeague: "eng.1"
        property string animeProvider: "yandere"
        property string animeTags: ""

        // ---------- 바탕화면 위젯
        property bool desktopWidgets: true
        property bool desktopClock: true
        // cookie (end4 기본, 물결 모양 시계) | digital
        property string desktopClockStyle: "cookie"
        property bool desktopWeather: true
        property bool desktopMedia: true
        property bool desktopResources: false
        property bool desktopWidgetsLocked: false
        property bool desktopCalendar: false
        property bool desktopNotes: false
        property string desktopNotesText: ""
        property bool desktopTodo: false
        property bool desktopTimers: false
        property bool desktopWorldClock: false
        // 쉼표로 구분한 IANA 시간대
        property string desktopWorldZones: "Asia/Seoul,Asia/Tokyo,Europe/London,America/New_York"
        property bool desktopVisualizer: false
        property bool desktopUserCard: false
        property bool desktopImages: false
        property string desktopImagesFolder: ""
        property int desktopImagesMinutes: 5
        property bool desktopCustomText: false
        property string desktopCustomTextValue: "Stay hydrated"
        // 문구: 글꼴("" = 기본), 크기, 정렬(left|center|right), 색 이름("" = primary), 그림자
        property string desktopCustomTextFont: ""
        property int desktopCustomTextSize: 48
        property string desktopCustomTextAlign: "center"
        property string desktopCustomTextColor: ""
        property bool desktopCustomTextShadow: true

        // 시계 세부: 색 이름("" = primary), 날짜 보이기, 숫자 시계 글꼴·크기·굵기·세로, 픽셀 시계 세로, 쿠키 시계 물결 수·날짜, 잠금 화면에서만
        // desktopClockStyle 은 cookie | digital | pixel
        property string desktopClockColor: ""
        property bool desktopClockShowDate: true
        property string desktopClockFont: ""
        property int desktopClockFontSize: 110
        property int desktopClockFontWeight: 700
        // 가변 글꼴 너비(wdth)와 둥글기(ROND, Google Sans Flex)
        property int desktopClockFontWidth: 100
        property int desktopClockFontRound: 0
        property bool desktopClockVertical: false
        property bool desktopClockPixelVertical: false
        // daily 시계 꾸밈: badge | morning | script | bold
        property string desktopClockDailyVariant: "badge"
        property int desktopClockCookieSides: 12
        property bool desktopClockCookieDate: true
        property bool desktopClockOnlyLocked: false

        // 미디어: 크기 칸(행x열), 앨범 그림 모양, 제목·버튼 보이기
        property string desktopMediaSize: "1x3"
        property string desktopMediaShape: "Cookie4Sided"
        property bool desktopMediaControls: true
        property bool desktopMediaTitles: true
        property bool desktopMediaLyrics: false
        // 위젯 배율 (0 = 자동: 온라인 프리셋은 만든 사람 화면에 맞춰, 그 밖은 1)
        property real desktopWidgetScale: 0
        // 메모 목록 (JSON [{ text }])
        property string desktopNotesJson: "[]"
        // 날씨 크기 칸 (1x1 | 1x2 | 1x3 | 2x2 | 2x3)
        property string desktopWeatherSize: "1x3"
        // 사용량 세로로
        property bool desktopResourcesVertical: false
        property bool desktopTimersVertical: false
        // 크기 칸 (행x열) 과 세계 시계 모양
        property string desktopCalendarSize: "2x2"
        property string desktopUserCardSize: "2x2"
        // 사용자 카드 사진·배너 ("" = Windows 계정 사진 / 지금 배경화면)
        property string desktopUserAvatar: ""
        property string desktopUserBanner: ""
        property string desktopWorldClockSize: "2x2"
        property int desktopWorldClockCount: 4
        property bool desktopWorldClockVertical: false

        // 소리 막대: bars | ring | wave, 높이, 고리 지름, 민감도, 색(theme | 그 밖은 primary)
        property string desktopVisualizerStyle: "bars"
        property int desktopVisualizerHeight: 140
        property int desktopVisualizerRing: 360
        property real desktopVisualizerSensitivity: 1.0

        // 스티커: 그림(png) 경로, 크기, 기울기, 테두리 색·두께
        property bool desktopSticker: false
        property string desktopStickerPath: ""
        property int desktopStickerSize: 200
        property real desktopStickerRotation: 0
        property string desktopStickerOutlineColor: "#ffffff"
        property int desktopStickerOutlineWidth: 8
        // 모양 사진: 그림 하나를 Material 모양으로 오려서
        property bool desktopCustomImage: false
        property string desktopCustomImagePath: ""
        property string desktopCustomImageShape: "Cookie4Sided"
        property int desktopCustomImageSize: 200
        // 사진 카드: 그림 하나를 둥근 카드로
        property bool desktopImageCard: false
        property string desktopImageCardPath: ""
        property string desktopImageCardSize: "2x2"

        // 위젯 뒤를 흐린 배경화면으로 (유리 느낌), 위젯 그림자
        property bool desktopBlurWidgets: false
        property int desktopWidgetBlur: 64
        property bool desktopWidgetShadow: true

        // 쿠키 시계 세부 (원본 clock.cookie): 눈금 none|dots|full|numbers, 시침 fill|hollow|classic|hide, 분침 bold|medium|thin|classic|hide,
        // 초침 dot|line|classic|hide, 날짜 bubble|border|rect|hide, 가운데 시 눈금 판, 가운데 시간 글자, 계속 돌기, 물결(sine) 쿠키
        property string desktopCookieDial: "none"
        property string desktopCookieHourHand: "fill"
        property string desktopCookieMinuteHand: "medium"
        property string desktopCookieSecondHand: "dot"
        property string desktopCookieDateStyle: "bubble"
        property bool desktopCookieHourMarks: false
        property bool desktopCookieTimeIndicators: false
        property bool desktopCookieRotate: false
        property bool desktopCookieSine: false
        // 시계 아래 한마디 (quote)
        property bool desktopClockQuote: false
        property string desktopClockQuoteText: ""
        property bool desktopClockQuoteFollow: false
        // 잠금(대기) 화면 시계 모양 ("" = 기본 큰 숫자)
        property string desktopClockStyleLocked: ""
        // 유리 카드 (원본 glass): 흐린 배경 위에 주색 빛을 얹고 가장자리를 밝힌다
        property bool desktopGlass: false
        // 동적 배경(Hillview 등)을 유리 카드 뒤에 실시간으로 비춘다. 창 제목이 맞는 동적 배경이 없으면 저절로 정적 배경으로 돌아간다
        property bool desktopLiveBackdrop: false
        property int desktopLiveFps: 6
        property int desktopLiveApiPort: 47931
        property string desktopLiveTitle: "Hillview"
        // 배경 흐림 범위: 100 | 50 | 25 (화면의 몇 %), 흐리는 쪽 left | right
        property string bgBlurSplit: "100"
        property string bgBlurSide: "left"
        // 콜라주 (여러 그림 나눠 붙이기)
        property bool bgCollage: false
        property string bgCollageTree: ""
        // 잠금(대기) 화면 배경 그림 ("" = 지금 배경화면)
        property string lockWallpaper: ""
        property string bgCollageDir: ""
        property int bgCollageGap: 30
        property int bgCollageMargin: 30
        property int bgCollageRadius: 30
        // ---------- 배경화면 효과
        // 배경화면 흐리게
        property bool bgBlur: false
        property int bgBlurRadius: 32
        // 가운데 모양 배경화면: 단색 바탕 가운데에 배경화면을 모양으로 오려 둔다
        property bool bgCentered: false
        property string bgCenteredShape: "Pill"
        property int bgCenteredSize: 800
        property string bgCenteredColor: "primaryContainer"
        // 켜면 잠금(대기) 화면에서만 보인다
        property bool bgCenteredOnlyLocked: true
        // 모양 안에 넣을 그림 ("" = 지금 배경화면)
        property string bgCenteredImage: ""

        // ---------- 오버레이 (게임 바 같은 것) / 조준점
        property string overlayJson: "{}"
        // 조준점: 안티치트가 있는 게임(발로란트 등)에서는 쓰지 않는다
        property bool crosshair: false
        property string crosshairColor: "#00ff88"
        property int crosshairSize: 10
        property int crosshairGap: 4
        property int crosshairThickness: 2
        property bool crosshairDot: true

        // ---------- 화면 테두리 / 드롭 선반
        property bool screenFrame: false
        property int screenFrameThickness: 4
        property bool dropover: true
        property string dropoverJson: "[]"
        // 위치 저장 (JSON)
        property string desktopWidgetsJson: "{}"
        // 바탕화면 오른쪽 클릭 메뉴. 바탕화면 위에 투명한 판을 깔아 클릭을 받으므로 켜면 바탕화면 아이콘은 누를 수 없다
        property bool desktopMenu: true

        // ---------- 배경화면 / 잠금 화면
        // 비우면 사진(Pictures) 폴더
        property string wallpaperFolder: ""
        // 마지막으로 이 앱이 배경화면으로 건 그림. Windows 의 TranscodedWallpaper 는 늘 새로 써지지 않아 유리·배너가 옛 그림을 비추기 때문에 이 경로를 먼저 쓴다
        property string wallpaperCurrent: ""
        // circle | slide_top | diamond | split | "" (없음)
        property string wallpaperAnimation: "circle"
        // 배경화면을 바꾸면 그 그림의 대표 색으로 테마 색을 바꾼다
        property bool autoColorFromWallpaper: true
        // 배경화면을 바꾸면 Windows 잠금 화면 그림도 같은 그림으로
        property bool lockScreenSync: true
        // 가짜 대기 잠금 화면: 이 시간 동안 입력이 없으면 end4 잠금 화면을 띄우고, 건드리면 진짜 Windows 잠금으로
        property bool idleLock: true
        property int idleLockMinutes: 5
        // 입력이 이만큼(분) 없으면 대기 화면을 어둡게 한다. 마우스를 움직이면 바로 밝아진다
        property int idleDimMinutes: 10
        // 음악·영상이 재생 중이면 띄우지 않는다
        property bool idleLockSkipMedia: true
    }
}

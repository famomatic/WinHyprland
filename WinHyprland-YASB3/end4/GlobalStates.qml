// end4 GlobalStates: 위젯끼리 주고받는 열기/닫기 요청. GPL-3.0
// 예) 시계를 누르면 GlobalStates.toggleSidebarRight(bar.screenName) -> 그 모니터의 오른쪽 사이드바가 열리고 닫힌다.
pragma Singleton
import QtQuick
import QtCore

QtObject {
    signal sidebarRightRequested(string screenName, string action)   // action: toggle | open | close
    signal sidebarLeftRequested(string screenName, string action)
    signal sessionRequested(string screenName)
    signal overviewRequested(string screenName)
    signal wallpaperSelectorRequested(string screenName)
    // 이 그림에서 테마 색을 뽑아 달라는 요청 (E4WallpaperSelector 가 처리)
    signal wallpaperColorRequested(string path)
    // 잠금 화면 그림을 이 그림으로 (E4WallpaperSelector 가 처리)
    signal lockScreenSyncRequested(string path)
    // 이 그림을 배경화면으로 (프리셋 적용 등). seed 가 있으면 색을 뽑지 않고 그 색을 쓴다
    signal applyWallpaperRequested(string path, string seed)
    // 배경화면이 바뀔 때마다 1씩 오른다 (배경 그림을 쓰는 곳이 다시 읽는다)
    // YASB 날씨 설명(영어, Open-Meteo WMO)을 한국어로
    readonly property var weatherKoMap: ({
        "Clear sky": "맑음", "Mainly clear": "대체로 맑음", "Partly cloudy": "구름 조금", "Overcast": "흐림",
        "Fog": "안개", "Depositing rime fog": "서리 안개",
        "Light drizzle": "약한 이슬비", "Moderate drizzle": "이슬비", "Dense drizzle": "짙은 이슬비",
        "Light freezing drizzle": "약한 어는 이슬비", "Dense freezing drizzle": "어는 이슬비",
        "Slight rain": "약한 비", "Moderate rain": "비", "Heavy rain": "강한 비",
        "Light freezing rain": "약한 어는 비", "Heavy freezing rain": "강한 어는 비",
        "Slight snow fall": "약한 눈", "Moderate snow fall": "눈", "Heavy snow fall": "많은 눈", "Snow grains": "싸락눈",
        "Slight rain showers": "약한 소나기", "Moderate rain showers": "소나기", "Violent rain showers": "강한 소나기",
        "Slight snow showers": "약한 눈 소나기", "Heavy snow showers": "강한 눈 소나기",
        "Thunderstorm": "뇌우", "Thunderstorm with slight hail": "약한 우박 뇌우", "Thunderstorm with heavy hail": "강한 우박 뇌우",
        "Unknown": "알 수 없음"
    })
    function weatherKo(text) { const t = String(text || ""); return weatherKoMap[t] !== undefined ? weatherKoMap[t] : t }
    property int wallpaperRev: 0
    // 테마 색이 바뀔 때 새 색으로 넘어가는 시간(ms). 평소 0.9초, Hillview 하늘색을 따라갈 때는 길게 (E4WallpaperSelector 가 정한다)
    property int schemeFadeMs: 900
    // 배경화면 파일(TranscodedWallpaper)은 늘 같은 경로라, 그림을 읽는 곳은 경로 뒤에 ?wallBust 를 붙여 옛 그림을 쓰지 않게 한다.
    // 배경화면이 바뀐 뒤 Windows 가 파일을 쓰는 시점이 들쭉날쭉해서 E4WallpaperSelector 가 몇 번에 나눠 올린다
    property int wallBust: 0
    // 지금 배경화면 그림 주소 (유리 카드, 사이드바 배너, 사용자 카드, 대기 화면이 쓴다)
    readonly property string wallUrl: {
        const c = String(Config.store.wallpaperCurrent || "")
        const base = c !== "" ? "file:///" + c.split("\\").join("/")
            : StandardPaths.writableLocation(StandardPaths.HomeLocation) + "/AppData/Roaming/Microsoft/Windows/Themes/TranscodedWallpaper"
        return base + "?" + wallBust
    }
    // 바탕화면 위젯 배율 (프리셋 화면 크기에 맞춘 값). 유리 바탕이 배경화면 자리를 맞출 때 쓴다
    property real deskScale: 1
    // 동적 배경 비추기(livebackdrop.exe): 내보낸 그림 폴더, 모니터 번호, 새 그림이 나올 때마다 오르는 번호. liveOn 이면 유리 카드는 이 그림을 쓴다
    property string liveDirWin: ""
    property int liveIdx: 0
    property int liveRev: 0
    property bool liveOn: false
    // Hillview 가 잠금 화면 바로 아래에 맨 위 창으로 올라와 있다 (E4IdleLock 이 켜고 끈다). 켜져 있으면 락 배경이 투명해져 그대로 비친다
    property bool hvLifted: false
    // Hillview 가 내보내는 HTTP 주소(있으면 우선). 비어 있으면 livebackdrop.exe 의 파일을 쓴다
    property string liveBase: ""
    readonly property string liveUrl: liveBase !== "" ? liveBase + "/frame/" + liveIdx + ".jpg?" + liveRev
        : liveDirWin === "" ? "" : "file:///" + liveDirWin.split("\\").join("/") + "/live_" + liveIdx + ".jpg?" + liveRev
    // 배경화면 폴더를 안 정하면 사진 폴더 전체가 잡히므로 스크린샷·카메라 사진은 뺀다
    function wallpaperImages(list, folderSet) {
        if (folderSet) return list
        const re = /[\\\/](screenshots|스크린샷|camera roll|카메라 앨범|saved pictures|저장된 사진)[\\\/]/i
        return list.filter(i => !re.test(String(i.path)))
    }
    // 가짜 잠금 화면: shown 이 바뀌면 모든 모니터가 따라 한다. preview 면 건드려도 진짜로 잠그지 않는다
    signal idleLockChanged(bool shown, bool preview)
    signal idleLockPreviewRequested()
    // 전원 메뉴의 "화면 보호기": 대기 화면을 지금 바로 띄운다. 미리보기와 달리 건드리면 진짜 Windows 잠금(Win+L)으로 넘어간다
    signal idleLockNowRequested()
    signal dropoverRequested()
    // 잠금 화면 위에서 마우스를 움직이거나 눌렀다 (주 모니터 위젯이 처리)
    // 대기 화면에서 입력이 있었다. kind: m 마우스 움직임, c 클릭, k 키. (움직임은 밝기만 되돌리고, 클릭·키만 잠금으로 넘어간다)
    signal idleLockEvent(string kind)
    // 위로 밀어 올리는 애니메이션을 시작하라
    signal idleLockSlideRequested()
    // 입력이 오래 없어 대기 화면을 어둡게 한다
    property bool idleDim: false
    signal settingsRequested()
    // 미디어 패널: centerX 는 패널을 맞출 화면 가로 위치 (바의 미디어 위젯 가운데)
    signal mediaPanelRequested(string screenName, real centerX)

    function toggleSidebarRight(screenName) { sidebarRightRequested(screenName, "toggle") }
    function closeSidebarRight(screenName) { sidebarRightRequested(screenName, "close") }
    function toggleSidebarLeft(screenName) { sidebarLeftRequested(screenName, "toggle") }
    function toggleMediaPanel(screenName, centerX) { mediaPanelRequested(screenName, centerX) }
    function openSession(screenName) { sessionRequested(screenName) }
    function toggleOverview(screenName) { overviewRequested(screenName) }
}

# end4-pC → Windows 11 (YASB 3 + Astur) 이식 진행 기록

마지막 갱신: 2026-12-07

## 1. 목표와 환경

- **목표**: [pctrade/end4-pC](https://github.com/pctrade/end4-pC) (illogical-impulse, Quickshell)의 모양과 동작을 Windows 11 에서 최대한 옮긴다.
- **환경**: Windows 11, 모니터 2대 (2560x1440 주 모니터 + 3840x2160 오른쪽), YASB 3 개발판 (v3.0.0, QML 위젯), 타일링 창 관리자 Astur.
- **설치 위치**: `%USERPROFILE%\.config\yasb\` (zip 을 통째로 덮어쓴다). 설정 값은 `end4\settings.ini`.
- **빼기로 한 것**: 화면 캡처(Windows 캡처 도구 사용), 화상 키보드, polkit(권한 요청 창), 이퀄라이저.
- **작업 방식**: 12단계부터 Claude Code 로 옮겨 이 PC 에서 직접 돌려 보며 고친다. 원본은 저장소 `WinHyprland-YASB3\`, 실행 중인 사본은 `%USERPROFILE%\.config\yasb\` (바꾼 파일을 같은 경로로 복사). 사용 안내는 `WinHyprland-Setup-Guide-v3.md` 5-C 장.
- **저장소**: <https://github.com/famomatic/WinHyprland> (`yasb.log`, `end4/settings.ini` 는 올리지 않음).

## 2. 단계별 작업

| 단계 | 한 일 |
|---|---|
| 1 | 공통 부품 `end4\` (Appearance 색·둥글기·글꼴, Config 설정, ColorUtils, Icons 아이콘 코드포인트, GlobalStates 위젯끼리 연락, StyledText, MaterialSymbol, RippleButton 등), end4 바 레이아웃·테마, 바 위젯(워크스페이스, 창 제목, 사용량, 미디어, 시계, 버튼들, 상태 아이콘) |
| 2 | 오른쪽 사이드바: 빠른 설정(Wi-Fi·블루투스·방해 금지·마이크·다크 모드·성능·소리 상세 창), 밝기·볼륨, 미디어, 알림 묶음, 달력·할 일·타이머 |
| 3 | 미디어 패널(LRCLIB 싱크 가사), 알림 팝업(Toasts 대체), 볼륨·마이크·밝기 OSD |
| 4 | 독(작업 표시줄 앱 목록, 고정, 메뉴), 전원 메뉴 화면, 화면 모서리·테두리. 작업 표시줄 숨기기 도우미 `hidetaskbar.exe` |
| 5 | 왼쪽 사이드바(홈, AI 대화: Gemini / OpenAI 호환·로컬 주소, 번역, 미디어), 개요 화면(워크스페이스 + Quick Launch 검색), 첫 바탕화면 위젯 |
| 6 | 설정 앱, 배경화면 고르기 + 대표 색으로 테마 색, Windows 잠금 화면 그림 맞추기(`set-lockscreen.ps1`), 가짜 대기 잠금 화면(`idlewatch.exe`) |
| 7 | 스포츠(ESPN)·애니(전체 연령 그림만) 페이지, 내 프리셋·온라인 프리셋, 다이내믹 아일랜드, 바 팝업, 네트워크 속도, 오버레이·조준점, 화면 번역(OCR), 드롭 선반, 화면 테두리, 바탕화면 오른쪽 클릭 메뉴, 독 창 미리보기, 프리셋에 바탕화면 위젯 담기 |
| 8 | 바탕화면 위젯 꾸밈(픽셀 시계, Material 모양 33가지, 크기 칸, 스티커, 모양 사진, 사진 카드, 소리 막대 모양), 배경 흐림, 가운데 모양 배경화면, 유리 바탕·그림자, 온라인 프리셋 매핑 확장 |
| 9 | 원본 위젯 소스를 확인해 크기 칸(132x120, 사이 12)과 배치를 원본 그대로 다시 만듦: 달력·날씨·미디어·사용량·타이머·할 일·메모·사용자 카드·세계 시계. 프리셋 화면 크기에 맞춘 배율 |
| 10 | 원본 꾸밈 전부: 쿠키 시계(눈금·시침·분침·초침·날짜·가운데 판·시간 글자·계속 돌기), 하루 시계 4종, 한마디, 잠금 화면 시계 모양, 픽셀 시계 유리 모드, 소리 막대 5종, 끌어다 놓기·휠 조절, 문구 바로 고치기, 흐릴 범위, 콜라주, 잠금 화면 그림, 유리 카드, **테마 전환 애니메이션**(색·위젯 이동·나타남) |
| 11 | 바탕화면 도우미 `deskhook.exe`(빈 곳 오른쪽 클릭만 가로채기, 배경 효과 판을 아이콘 뒤에 붙이기, 자동 빌드), **Astur 색 맞추기**(`astur.conf` 끝 묶음), **색 자동 방식**(원본 scheme_for_image: 색 풍부함 40 미만 neutral), 앞뒤 순서(z), 날씨 한국어 |
| 12 | **Claude Code 로 이 PC 에서 디버깅**. Better Glass 하단 글자 화질(QtRendering·그림자 분리), 프리셋 전환 렉·묵은 색(모델이 바뀌는 값 배열인 Repeater 를 개수 + 인덱스로), CPU/MEM/GPU 깜빡임, 독 클릭(감지 띠를 맨 위로), 사이드바·유리 카드 배경 그림 갱신(`GlobalStates.wallUrl`), 바탕화면 미디어 위젯 가사 스크롤·클릭 이동, 커버 아트 다시 시도, Windows 배경화면이 까맣게 되는 문제, 전원 메뉴 **화면 보호기**(가짜 절전)와 최대 절전 삭제, **바 소리 막대**(`E4BarVisualizer` / `E4BarVisualizerR`, 좌우 대칭, 개수·높이·굵기·민감도 설정), 바탕화면 소리 막대 반응(`audioSource`, 선형 보간, 60fps), 설정 앱 **오디오 장치 드롭다운**(Voicemeeter AUX Input), 가사 받기 공유(`LyricsStore`), **잠금 화면 그림**이 안 바뀌던 문제 |

## 3. 색 만들기

- matugen 대신 씨앗 색 하나에서 Material 3 색 역할을 만든다 (`end4\ColorUtils.qml`).
  처음에는 HSL 로 근사해 톤이 맞지 않았다 → CIE LCh 로 바꿔 톤(L*)을 원본과 같게 함. 기본 보라(#6750A4)로 확인하면 M3 기본 색과 거의 같다.
- 씨앗 색: 처음엔 색상 묶음 무게로 골라 칙칙한 색이 나왔다 → Material Score 근사(색상별 비율 ±15도 + 채도 점수)로 바꿈.
- 원본 auto = 색 풍부함(Hasler-Süsstrunk) 40 미만이면 scheme-neutral, 아니면 scheme-tonal-spot. 처음엔 auto 를 tonal-spot 으로 고정해 Teto 같은 프리셋 색이 어긋났다 → 같은 식으로 고르게 고침.
- 숨은 칸(implicitWidth 0)의 Canvas 는 그려지지 않아 색 뽑기가 실패했다 → 뽑는 동안만 작은 창을 띄워 그 안에서 그림.
- 카드 유리 바탕: 원본 blurWidgets 는 흐린 배경 + colLayer1 55% (처음엔 주색을 덧칠해 카키색이 나왔다).

## 4. 문제와 원인 (다시 생기지 않게)

| 증상 | 원인 | 고침 |
|---|---|---|
| YASB 가 로그 없이 멈춤 (화면 모서리) | 새 속성 이름을 `left`, `top` 으로 지음 — Qt 가 바꾸지 못하게 막은(FINAL) 이름 | `isLeft`, `isTop` 으로 |
| YASB 가 로그 없이 멈춤 (바탕화면 위젯) | 소리 막대에 `palette` 라는 속성 — 역시 FINAL | `tones` 로. 검사기에 FINAL 이름 목록 추가 |
| `Property 'get' ... QQuickPalette` | 같은 폴더 파일 이름 `Palette.qml` 이 Qt 기본 타입 `Palette` 에 가려짐 | `NamedColors.qml` 로. 검사기에 Qt 타입 이름 겹침 검사 추가 |
| 알림 팝업 때 YASB 멈춤 | 창 안의 ListView 가 `height: contentHeight` | Column + Repeater |
| `xxx is not a type` | QML 엔진이 폴더 목록을 기억함 | 새 부품은 위젯 폴더에 두고, 새 파일 뒤엔 YASB 를 Exit 후 다시 켬 |
| 읽기 전용 값에 Behavior | QML 이 허용하지 않음 | readonly 뺌 |
| `player: player` 가 자기 자신을 가리킴 | 같은 이름 id 와 속성 | id 를 `nowPlaying` 으로 |
| inline component 에서 바깥 id 못 씀 | QML 범위 규칙 | 값을 속성으로 넘기거나 `Component { id }` |
| 위젯 카드가 2/3 크기, 글자 넘침 | 창 크기와 카드 크기를 묶어 둠 (배율 섞인 모니터에서 Windows 가 창을 줄임) | 카드는 늘 자기 크기, 창 크기는 어긋나면 다시 맞춤 |
| 바가 작업 관리자를 띄울 때만 보임 / 먹통 | 화면 전체 크기의 바탕화면 판을 YASB 가 전체 화면 앱으로 봄 | 판을 바 높이만큼(최소 1px) 비움 |
| 테마를 바꾸면 독이 안 올라옴 | 감지 띠 2px 가 Windows 에 의해 줄어 맨 아래 줄을 못 덮음, 프리셋이 독 고정을 끔 | 띠 6px + 자리 다시 잡기, 프리셋이 "독 쓰기" 는 못 끄게 |
| 프리셋 적용이 중간에 끊김 | 바 모양 때문에 config.yaml 을 고치면 YASB 가 다시 읽음 | 바 모양은 5초 뒤 마지막에 |
| 위젯이 겹치고 빠짐 | 프리셋에 없는 위젯을 끄지 않음, 크기가 원본과 다름, 앞뒤 순서 무시 | 꺼짐 반영, 원본 크기 칸, z 순서 |
| 화질이 낮음, 글자 깨짐 | 배율로 키울 때 Native 글자·레이어가 비트맵으로 늘어남, 레이어 부드럽게 꺼짐 | 키운 창에선 Qt 글자, 레이어 텍스처 크기 키움, `layer.smooth` |
| 옛 배경화면이 남음 (사용자 배너, 유리 바탕) | 같은 경로 그림을 Qt 가 기억 | `cache: false` + 배경화면 바뀌면 다시 읽기 |
| 켜진 시간 0 | PowerSession 은 `refresh()` 를 불러야 채워짐 | 1분마다 refresh |
| 아이콘이 빈칸 | 아이콘 이름이 코드포인트 목록에 없음 | 목록에 추가 (모르는 이름은 빈칸 + 경고) |
| 우클릭 메뉴 때문에 바탕화면 아이콘을 못 누름 | 바탕화면 전체를 투명 판으로 덮음 | deskhook 이 빈 곳 우클릭만 가로채고 판은 아이콘 뒤로 |
| 창 위치에 직접 Behavior (의심) | 창 x/y 는 Qt 가 고정한 속성일 수 있음 | 따로 둔 값을 애니메이션하고 창이 따라가게 |
| 같은 모델 값 배열이 바뀔 때마다 Repeater 가 위젯을 다 지우고 다시 만듦 (깜빡임, 프리셋 전환 렉, 묵은 색) | 모델이 값이나 색을 담은 JS 배열이라 값이 바뀌면 새 배열로 보임 | 모델은 개수, 위젯 안에서 `root.list[index]` 로 읽기 (ResourcesCard, DeskTimers, E4Resources, E4DesktopWidgets) |
| 유리 카드·사이드바 배너가 옛 배경화면 | `TranscodedWallpaper` 를 Windows 가 바로 다시 쓰지 않고 Qt 도 경로로 기억 | 앱이 정한 배경화면 경로 `wallpaperCurrent` + `?wallBust` (1.2·2.5·5초에 올림), 유리는 1/4 해상도로 |
| Windows 잠금 화면이 안 바뀜 | Windows 가 잠금 화면 그림을 **파일 경로로 캐시**하는데 `a`/`b` 두 이름을 번갈아 씀 | 매번 처음 쓰는 이름(`end4-lockscreen-시각-해시`)으로, 직전 파일만 남김 |
| 바탕화면 소리 막대가 거의 안 올라옴 | 소리 입력이 기본 장치가 아님 (Voicemeeter AUX Input), 민감도 환산이 서비스 값과 달랐음 | `audioSource` 설정 + 설정 앱 드롭다운, 민감도 0.5~3 → 0~100(50 이 보통) |
| 바 소리 막대 둘이 가운데에서 어긋남 | 왼쪽·오른쪽 폭이 달라 워크스페이스가 한쪽으로 쏠림 | 같은 개수의 쌍, 오른쪽은 `reverse` 로 거울 |
| 독이 눌리지 않음 | 다른 창이 감지 띠 위로 올라옴 | 위치 잡을 때와 3초마다 `raise()` |
| YASB 가 시작하자마자 꺼짐 (로그 없음) | `config.yaml` 검증 실패 (margin 은 정수, 위젯 목록은 left/center/right/hidden) | 고치기 전에 YAML 로 읽어 보기. `left:` 가 `margin:` 아래에도 있으니 문자열 바꾸기로 고치지 않기 |
| `Get-FileHash` 없음 (이 PC 의 PowerShell 5.1) | 모듈 경로 문제 | .NET `SHA1` 직접 호출 |
| `console.log` 가 로그에 안 나옴 | YASB 로그는 경고 이상만 | `console.warn` |

**YASB 가 멈췄을 때 찾는 법**: 로그가 남지 않으므로 `config.yaml` 의 `E4...` 줄을 하나씩 주석 처리해서 위젯을 찾고,
바탕화면 위젯이면 `settings.ini` 값을 하나씩 꺼서 좁힌다.

## 5. 작업 도구

- **검사기** (`qmlcheck.py`, 내 작업 환경): 배달 전에 모든 E4 파일을 검사한다. 없는 속성·신호, 읽기 전용 + Behavior, 자기 참조,
  inline component 바깥 id, 대문자 속성, FINAL 이름 겹침(left/top/palette 등), Qt 타입 이름과 같은 파일 이름, ListView contentHeight, 타입 확인 등.
- **YASB API 목록** (`apiscan.py`): YASB 3 소스에서 서비스의 속성·신호를 뽑는다 (예: NowPlaying 은 `playerChanged` 만 있음).
- 원본 비교: end4-pC 와 end4-pCpresets 저장소의 QML·프리셋 JSON 을 읽어 크기·색·옵션을 맞춘다. 미리보기 그림(png)은 내 쪽에서 열 수 없어,
  그림 비교는 사용자가 보낸 캡처로 한다.

## 6. 도우미 프로그램

| 파일 | 하는 일 | 빌드 |
|---|---|---|
| `hidetaskbar.cs` | Windows 작업 표시줄 숨기기 | 가이드 6장 |
| `idlewatch.cs` | 입력 없는 시간 감시 (대기 화면) | 가이드 5-C |
| `deskhook.cs` | 바탕화면 빈 곳 우클릭, 배경 효과 판을 아이콘 뒤에 | YASB 가 자동 빌드 |
| `allws.cs` | 모든 모니터 워크스페이스 함께 전환 | 가이드 4.7 |
| `set-lockscreen.ps1` | Windows 잠금 화면 그림 | — |
| `ocr-region.ps1` | 화면 번역용 OCR | — |
| `convert-image.ps1` | 프리셋 webp 등을 png 로 | — |
| `astur-colors.ps1` | Astur 색 묶음 쓰기 | — |

## 7. 아직 다르거나 없는 것

- 원본 소리 막대의 셰이더(aurora·dots·mirror·ring)는 같은 색으로 비슷하게만 그린다. 앨범 그림 색 따르기(colorSource cover) 없음.
- 위젯 뒷면(뒤집어서 설정), 모서리 크기 손잡이 없음 (설정 앱과 휠로 대신).
- 쿠키 시계 AI 자동 꾸밈(aiStyling) 없음. Material 모양은 원본 곡선의 근사.
- 콜라주 나무 형식은 원본 서비스 소스를 다 보지 못해 흔한 형식으로 읽는다 (두 장 나누기는 맞게 나옴).
- 세로 바, Hyprland 전용 설정(창 애니메이션·간격 등), 패럴랙스.
- 색은 HCT 대신 LCh 근사라 색상·채도가 조금 다를 수 있다.
- 확인 못 한 것: 프리셋 전환 직후 미디어 커버 아트가 비는 문제(다시 시도 코드만 넣음, 재현 못 함), 프리셋 전환 렉이 얼마나 줄었는지, 바탕화면 소리 막대 민감도 최종값.
- 앞 단계에서 "직접 돌려 보지 못했다" 고 적은 것들(deskhook, Astur 색 맞추기 등)은 웹 시절 기록이다. 지금은 이 PC 에 모두 설치돼 돌아간다.

## 8. 최근 사용자 확인 상태

- 잘 됨으로 확인: 1~7단계 대부분, 화면 모서리(고친 뒤), 독 창 미리보기, 위젯 위치 따라가기(대체로).
- 확인 중: 프리셋별 색(Teto, Better Glass), 업타임, Rails 겹침 순서, 우클릭 메뉴(deskhook), Astur 색.
- 12단계에서 확인: 잠금 화면 그림 바뀜("이제 잘 바뀐다"), 바탕화면 소리 막대 반응, 바 소리 막대 가운데 맞춤.

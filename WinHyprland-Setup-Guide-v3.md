# WinHyprland v3 --- 초심자용 따라하기 가이드

> **이 문서로 만드는 것**
> Windows 11에서 Hyprland처럼 **Windows 키(Super)** 로 창을 자동 정렬(타일링)하고,
> 화면 위에 Catppuccin 색의 둥근 상단 바를 띄우고, 키보드로 앱을 실행하는 환경.
>
> **대상 환경:** Windows 11 · 듀얼 QHD 모니터 · NVIDIA GPU · 발로란트(Vanguard) 사용
> **예상 소요 시간:** 필수 단계 1시간, 선택 단계 포함 2시간
> **기준 버전:** Astur **v2.4.1 ~ 3.0** (이 문서에서 쓰는 설정은 두 버전 모두 동작)
>
> 이 문서의 설정 이름은 모두 Astur의 기본 설정 파일에서 그대로 가져왔다.
> 3.0부터 설정 폴더 위치만 바뀌었다 (3.3 참고).

------------------------------------------------------------------------

## 목차

0. 먼저 읽기: 이 구성의 한계
1. 준비: 복원 지점 만들기
2. 폰트 설치
3. Astur 설치와 첫 실행
4. Astur 설정 (`astur.conf`)
5. 상단 바 (YASB)
5-B. YASB 3 (개발판)을 쓰는 경우
5-C. end4 (illogical-impulse) 스타일로 바꾸기
6. 작업 표시줄 숨기기
7. 터미널 꾸미기 (Windows Terminal + PowerShell 7)
8. 파일 관리자 (Files)
9. 바탕화면 위젯 (Rainmeter, 선택)
10. 움직이는 배경화면 (Wallpaper Engine, 선택)
11. 발로란트 테스트
12. 자동 시작 켜기
13. 단축키 요약표
14. 문제 해결
15. 원래대로 되돌리기
16. 부록: Win 키 단독 입력 막기 (AutoHotkey, 선택)
17. 부록 A: YASB `config.yaml`
18. 부록 B: YASB `styles.css`
19. 부록 C: `allws.cs`

------------------------------------------------------------------------

## 0. 먼저 읽기: 이 구성의 한계

진짜 Hyprland를 설치하는 것이 아니다. Windows는 그대로 두고, 그 위에서
**Astur**라는 프로그램이 창 위치를 자동으로 정리해 주는 방식이다.

- **안전하다.** 레지스트리나 시스템 파일을 바꾸지 않는다. Astur를 종료하면 바로
  평소 Windows로 돌아간다.
- 모든 앱 창에 블러나 둥근 모서리를 똑같이 입힐 수는 없다.
- Astur는 키보드와 마우스 입력을 감시하는 방식(키보드 훅)으로 동작한다. 발로란트의
  Vanguard와 문제없이 같이 쓸 수 있는지는 **직접 테스트해야 한다** (11단계).
- Astur는 개인이 만드는 작은 오픈소스 프로젝트다. 업데이트 후 동작이 바뀔 수 있으니
  설정 파일을 백업해 둔다.
- Win 키만 **단독으로** 눌렀을 때는 지금처럼 시작 메뉴가 열린다. 막고 싶으면 부록을 본다.

### 사용하는 프로그램

| 프로그램 | 역할 | 필수 여부 |
|---|---|---|
| Astur | 창 자동 정렬, 앱 런처 | 필수 |
| YASB | 상단 바 (달력, 플레이어 등 팝업) | 필수 |
| JetBrainsMono Nerd Font | 바와 터미널 글꼴 | 필수 |
| Windows Terminal + PowerShell 7 | 터미널 | 필수 |
| Files | 탐색기 대신 쓸 파일 관리자 | 권장 |
| Rainmeter | 바탕화면 위젯 | 선택 |
| Wallpaper Engine | 움직이는 배경화면 (Steam 유료) | 선택 |

------------------------------------------------------------------------

## 1. 준비: 복원 지점 만들기

문제가 생겼을 때 지금 상태로 되돌릴 수 있도록 저장해 둔다.

1. 시작 메뉴를 열고 **`복원 지점 만들기`** 를 검색해서 연다.
2. **시스템 보호** 탭에서 `로컬 디스크 (C:)` 의 보호 상태가 **켜짐**인지 본다.
   - **꺼짐**이면: `C:` 선택 → **구성** → **시스템 보호 사용** → **확인**.
3. **만들기** 를 누르고 이름을 `WinHyprland 설치 전` 으로 입력한다.
4. "복원 지점을 만들었습니다"가 뜨면 끝.

### 파일 확장자 보이게 하기

설정 파일을 수정하려면 파일 이름 끝의 `.conf` 가 보여야 편하다.

1. 파일 탐색기(`Win + E`)를 연다.
2. 위쪽 메뉴에서 **보기** → **표시** → **파일 확장명** 에 체크한다.

------------------------------------------------------------------------

## 2. 폰트 설치

상단 바와 터미널에 쓸 글꼴이다.

1. https://www.nerdfonts.com/font-downloads 에 접속한다.
2. **JetBrainsMono** 항목의 **Download** 를 누른다 (`JetBrainsMono.zip`).
3. 받은 zip 파일을 우클릭 → **모두 압축 풀기**.
4. 풀린 폴더에서 `Ctrl + A` 로 `.ttf` 파일을 모두 선택한다.
5. 우클릭 → **추가 옵션 표시** → **모든 사용자용으로 설치**.

> 설치된 글꼴 이름은 **`JetBrainsMono Nerd Font`** 이다. 뒤에서 이 이름을
> 그대로 쓴다 (띄어쓰기 주의).

------------------------------------------------------------------------

## 3. Astur 설치와 첫 실행

### 3.1 설치

1. https://github.com/Page011/Astur/releases 에 접속한다.
2. 맨 위 **Latest** 표시가 있는 릴리스의 **Assets** 를 펼친다.
3. **`Astur-Setup-버전.exe`** 를 받는다.
   - `astur-windows-x64.exe` 는 설정 화면이 없는 포터블 버전이다. **받지 않는다.**
4. 받은 파일을 실행한다. 관리자 권한은 필요 없다.
   - "Windows의 PC 보호" 경고가 뜨면 **추가 정보** → **실행**.
5. 설치 화면에 **로그인할 때 자동 시작** 같은 옵션이 있으면 **지금은 끈다.**
   모든 테스트가 끝난 뒤 12단계에서 켠다.

### 3.2 첫 실행 확인

Astur를 실행하면:

- 화면 오른쪽 아래 트레이(시계 옆 `^`)에 **Astur 아이콘**이 생긴다.
- 열려 있던 창들이 **자동으로 나란히 정렬**된다.
- 화면 위에 **상단 바**가 생긴다.

이 시점에는 아직 **왼쪽 Alt** 가 조작 키다. 다음을 눌러 동작을 확인해 본다.

| 눌러 볼 키 | 결과 |
|---|---|
| `왼쪽 Alt + Enter` | 터미널이 열리고 자동 정렬됨 |
| `왼쪽 Alt + J` | 다음 창으로 포커스 이동 |
| `왼쪽 Alt + 2` | 2번 워크스페이스(빈 화면)로 이동 |
| `왼쪽 Alt + 1` | 1번으로 돌아옴 |

### 3.3 설정 폴더 열기와 백업

Astur는 처음 실행할 때 설정 파일 두 개를 만든다.

- `astur.conf` : 창 정렬, 단축키, 테두리 색 등
- `navbar.conf` : Astur 내장 상단 바 (이 문서에서는 5단계에서 끄고 YASB를 쓴다)

**여는 법:** 파일 탐색기 주소창에 아래를 붙여넣고 Enter.

```
%APPDATA%\Astur
```

- 폴더가 없다고 나오면 2.x 버전이다. 대신 `%USERPROFILE%\.astur` 를 입력한다.
- 이하 이 문서에서 **"설정 폴더"** 는 둘 중 실제로 열린 폴더를 말한다.

**백업:** 설정 폴더 전체를 복사해서 바탕화면에 붙여넣고 이름을 `Astur-원본` 으로
바꾼다. 설정을 망가뜨려도 이 파일로 되돌릴 수 있다.

------------------------------------------------------------------------

## 4. Astur 설정 (`astur.conf`)

### 4.1 수정하는 방법 (중요)

1. `astur.conf` 를 우클릭 → **연결 프로그램** → **메모장**.
2. 파일이 길고 `#` 로 시작하는 설명이 많다. **아무것도 지우지 않는다.**
3. `Ctrl + End` 로 **파일 맨 끝**으로 이동한다.
4. 아래 4.2의 내용을 **통째로 복사해서 맨 끝에 붙여넣는다.**
5. `Ctrl + S` 로 저장한다. **저장하는 순간 약 0.1초 뒤 자동 적용**된다.
   Astur를 다시 켤 필요가 없다.

> **왜 맨 끝에 붙여넣나?** Astur는 같은 설정이 두 번 나오면 **나중 줄**을 쓴다.
> 그래서 위쪽의 기본값은 그대로 두고 맨 끝에 내 설정만 모아 두면, 실수해도
> 이 블록만 지우면 원래대로 돌아간다.
>
> 나중에 Astur 설정 화면(GUI)에서 같은 항목을 바꾸면 GUI 값이 적용된다.

### 4.2 붙여넣을 내용

```ini
# ============================================================
# WinHyprland 설정 (여기부터 끝까지가 내 설정)
# ============================================================

# --- 조작 키: Windows 키를 Super처럼 사용 ---
main_key = win
# 창 닫기를 Hyprland처럼 Super+Q로 (기본은 W)
key_close_window = Q

# --- 워크스페이스: 모니터마다 1~10번, Super+숫자는 모든 모니터를 함께 전환 ---
# 모니터마다 자기 1~10번을 갖고, 4.7의 allws 도우미가 모든 모니터를 같은 번호로 바꾼다
workspace_mode = per_monitor
workspaces = 10
# Super+숫자는 아래 extra_hotkeys(allws)가 쓰도록, Astur 기본 워크스페이스 키는
# 키보드에 없는 F13~F22로 치워 둔다
workspace_keys = F13 F14 F15 F16 F17 F18 F19 F20 F21 F22
# allws가 "창 보내기(Super+Shift+숫자)"를 할 때 쓰는 Astur 명령 통로 (내 계정에서만 접근 가능)
ipc_enabled = true
# 이름 대신 숫자로 표시 (Hyprland 기본 느낌)
workspace_names =

# --- 레이아웃: 왼쪽 모니터 master, 오른쪽 모니터 dwindle ---
layout = dwindle
monitor_layouts = master, dwindle
master_ratio = 0.55

# --- 창 간격 ---
outer_gap = 10
inner_gap = 8

# --- 애니메이션: Hyprland처럼 살짝 튕기는 전환 ---
animations = true
animation_ms = 180
workspace_anim = spring
window_anim = glide

# --- 테마: Catppuccin Mocha ---
# (5-C end4 를 쓰면 "Astur 색 맞추기" 가 이 파일 맨 끝에 테마 색 묶음을 써서 아래 테두리·런처 색을 덮는다)
theme = dark
# 활성 창 테두리 = Mauve, 비활성 = Surface
border_enabled = true
focused_border = #cba6f7
unfocused_border = #313244
# 포커스 없는 창을 살짝 투명하게 (1.0 = 끔, 0.9 = 10% 투명)
# 발로란트는 window_rules의 ignore로 빠져 있어서 영향 없음
# 오래된 게임이나 화면 캡처 프로그램이 이상해지면 1.0으로 되돌린다 (14번 참고)
unfocused_opacity = 0.92

# --- 런처(Win+Space)와 시스템 메뉴 색상 ---
# 한글 앱 이름이 깨지지 않도록 런처 글꼴은 Segoe UI 유지
popup_font_name = Segoe UI
popup_bg = #1e1e2e
popup_fg = #cdd6f4
popup_muted = #a6adc8
popup_accent = #cba6f7
popup_accent_fg = #1e1e2e
popup_border = #45475a
popup_radius = 14
# 반투명 블러(실험 기능). 런처가 이상하게 보이면 false로
acrylic = true

# --- 실행할 프로그램 ---
terminal = wt.exe
# 비워 두면 기본 브라우저
browser =

# --- 창 규칙 ---
# 발로란트 게임 창은 Astur가 절대 건드리지 않게
# 라이엇 클라이언트, Voicemeeter처럼 크기가 고정된 앱은 떠 있는 창으로
# (한 줄에 이어서 쓴다. 규칙 사이는 ;; 로 구분)
window_rules = ignore|VALORANT-Win64-Shipping.exe ;; float|Riot Client.exe ;; float|voicemeeter8x64.exe ;; float|VoicemeeterMacroButtons.exe ;; float|IDMan.exe ;; float|||Setup ;; float|||Installer ;; float|||설치

# 대화상자와 설치 프로그램은 항상 떠 있는 창으로
# #32770 = Windows 기본 대화상자 (IDM 다운로드 창, 속성 창, 대부분의 NSIS 설치 프로그램)
# MsiDialog... = .msi 설치 프로그램, TWizardForm = Inno Setup 설치 프로그램
float_classes = #32770, MsiDialogCloseClass, MsiDialogNoCloseClass, TWizardForm

# --- 추가 단축키 ---
# Super+Shift+E = 기존 Windows 탐색기 열기
# Super+G       = 지금 워크스페이스를 격자(2x2)로 (4.6 참고)
# Super+Shift+G = 다시 master 레이아웃으로
# Super+1~0         = 모든 모니터를 그 번호로 (4.7 참고)
# Super+Shift+1~0   = 지금 창을 그 번호로 보내고 모든 모니터 전환
# (한 줄이 매우 길지만 반드시 한 줄로 붙여넣는다)
extra_hotkeys = MOD+SHIFT+E|launch|explorer.exe ;; MOD+G|layout|grid ;; MOD+SHIFT+G|layout|master ;; MOD+1|launch|%APPDATA%\Astur\allws.exe 1 ;; MOD+2|launch|%APPDATA%\Astur\allws.exe 2 ;; MOD+3|launch|%APPDATA%\Astur\allws.exe 3 ;; MOD+4|launch|%APPDATA%\Astur\allws.exe 4 ;; MOD+5|launch|%APPDATA%\Astur\allws.exe 5 ;; MOD+6|launch|%APPDATA%\Astur\allws.exe 6 ;; MOD+7|launch|%APPDATA%\Astur\allws.exe 7 ;; MOD+8|launch|%APPDATA%\Astur\allws.exe 8 ;; MOD+9|launch|%APPDATA%\Astur\allws.exe 9 ;; MOD+0|launch|%APPDATA%\Astur\allws.exe 10 ;; MOD+SHIFT+1|launch|%APPDATA%\Astur\allws.exe 1 move ;; MOD+SHIFT+2|launch|%APPDATA%\Astur\allws.exe 2 move ;; MOD+SHIFT+3|launch|%APPDATA%\Astur\allws.exe 3 move ;; MOD+SHIFT+4|launch|%APPDATA%\Astur\allws.exe 4 move ;; MOD+SHIFT+5|launch|%APPDATA%\Astur\allws.exe 5 move ;; MOD+SHIFT+6|launch|%APPDATA%\Astur\allws.exe 6 move ;; MOD+SHIFT+7|launch|%APPDATA%\Astur\allws.exe 7 move ;; MOD+SHIFT+8|launch|%APPDATA%\Astur\allws.exe 8 move ;; MOD+SHIFT+9|launch|%APPDATA%\Astur\allws.exe 9 move ;; MOD+SHIFT+0|launch|%APPDATA%\Astur\allws.exe 10 move

# --- 배경화면 기능은 끔 (Wallpaper Engine과 충돌 방지) ---
workspace_wallpapers =
```

### 4.3 모니터 순서 확인

`monitor_layouts = master, dwindle` 에서 **첫 번째는 가장 왼쪽 모니터**다.
(주 모니터 기준이 아니다.)

- 주 모니터가 **왼쪽**이면 그대로 둔다.
- 주 모니터가 **오른쪽**이면 `monitor_layouts = dwindle, master` 로 바꾼다.

### 4.4 적용 확인

저장한 뒤 다음을 눌러 본다. 이제 **왼쪽 Alt가 아니라 Win 키**로 동작해야 한다.

| 눌러 볼 키 | 결과 |
|---|---|
| `Win + Enter` | 터미널 열림 |
| `Win + Space` | 앱 런처 열림 → `메모장` 입력 후 Enter |
| `Win + 2` | 2번 워크스페이스로 넘어가면서 튕기는 애니메이션 (4.7을 마친 뒤에는 모든 모니터가 함께) |
| `Win + Q` | 현재 창 닫힘 |
| `Win + L` | 화면 잠금 (이건 Windows 기능 그대로) |

**안 되면:** Astur 트레이 아이콘 우클릭 → **Quit** 후 시작 메뉴에서 Astur를 다시
실행한다. 그래도 안 되면 14번 "문제 해결"을 본다.

### 4.5 크기가 고정된 창 처리 (Voicemeeter, IDM, 설치 프로그램)

Hyprland는 크기가 고정된 창과 대화상자를 자동으로 띄워 두지만, **Astur는 그런
자동 판단이 없다.** 그래서 크기를 바꿀 수 없는 창도 칸에 맞춰 늘려서 화면이 깨진다.
4.2에서 붙여넣은 세 가지 규칙이 이걸 막는다.

| 규칙 | 잡아내는 창 |
|---|---|
| `float_classes = #32770, ...` | Windows 기본 대화상자 전체: IDM 다운로드 창, 파일 속성, 대부분의 설치 프로그램 |
| `float_classes` 의 `MsiDialog...`, `TWizardForm` | `.msi` 설치 프로그램, Inno Setup 설치 프로그램 |
| `float\|\|\|Setup`, `float\|\|\|Installer`, `float\|\|\|설치` | 창 제목에 이 단어가 **들어간** 창 (대소문자 무시) |
| `float\|IDMan.exe` | IDM의 모든 창 |
| `float\|voicemeeter8x64.exe` 등 | Voicemeeter Potato, Macro Buttons |

`window_rules` 의 형식은 `동작|exe이름|클래스|제목` 이다. 비워 둔 칸은 "아무거나"라는 뜻이다.
그래서 `float|||Setup` 은 "exe·클래스는 상관없이, 제목에 Setup이 들어가면 띄우기"가 된다.

#### 이미 망가진 창을 바로 고치기

규칙에 안 걸린 창이 늘어나 있으면 **그 창을 클릭하고 `Super + F`**. 바로 떠 있는
창으로 바뀌고 원래 크기로 돌아간다. 다시 누르면 정렬로 돌아간다.

#### 새로 문제가 생긴 앱을 규칙에 추가하기

1. 문제 창을 띄운 상태에서 `Ctrl + Shift + Esc` → **세부 정보** 탭.
2. 그 앱의 **이름** 열(예: `someapp.exe`)을 확인한다.
3. `astur.conf` 의 `window_rules` 줄 끝에 ` ;; float|someapp.exe` 를 붙이고 저장.

- Voicemeeter Banana는 `voicemeeterpro.exe`, 기본판은 `voicemeeter.exe` 처럼 이름이 다르다.
  위 방법으로 확인해서 고친다.
- 앱 전체가 아니라 특정 창만 띄우고 싶으면 제목으로 거른다.
  예: `float|someapp.exe||옵션` → someapp의 창 중 제목에 "옵션"이 들어간 것만.
- 제목 규칙은 넓게 걸린다. 예를 들어 `float|||설치` 는 제목에 "설치"가 들어간 모든 창을
  띄운다. 원치 않는 창까지 뜨면 그 줄을 지운다.

### 4.6 창 4개를 2개 / 2개로 나누기

**상황:** 왼쪽 모니터(master 레이아웃)에 창이 4개 있어서, 왼쪽에 큰 창 1개,
오른쪽에 작은 창 3개가 쌓여 있다. 이걸 왼쪽 2개, 오른쪽 2개로 바꾸고 싶다.

master 레이아웃은 왼쪽 칸에 창을 **하나만** 둔다. 그래서 창을 옮기는 대신
**레이아웃을 격자(grid)로 바꾼다.** 창 4개짜리 격자는 2 × 2가 된다.

| 단축키 | 결과 |
|---|---|
| `Super + G` | 지금 워크스페이스를 격자로: 왼쪽 2개, 오른쪽 2개 |
| `Super + Shift + G` | 다시 master로: 왼쪽 1개, 오른쪽 3개 |
| `Super + Shift + J` / `K` | 창 순서 바꾸기 (어느 창이 어느 칸에 갈지 조정) |

4.2에서 붙여넣은 `extra_hotkeys` 줄에 이미 들어 있다.

- 격자는 창 개수에 맞춰 칸을 나눈다. 창이 6개면 3 × 2, 2개면 1 × 2가 된다.
- 오른쪽 모니터(dwindle)에서 `Super + Shift + G` 를 누르면 그 모니터도 master가 된다.
  원래대로 돌리려면 `Win + Shift + Space` → **Reload** (설정 다시 불러오기).
- `Super + G` 는 원래 Xbox Game Bar 단축키다. Game Bar가 필요하면
  `MOD+G` 를 다른 키(예: `MOD+U`)로 바꾼다.

> **고급: 창 하나만 정확히 옮기고 싶다면** 그 모니터를 `scrolling` 레이아웃으로 쓴다
> (`monitor_layouts = scrolling, dwindle`). scrolling에서는 창을 고른 뒤
> `Super + [` 를 누르면 그 창이 **왼쪽 열로 들어간다**. 오른쪽 3개 중 하나를 골라
> `Super + [` 를 누르면 왼쪽 2개, 오른쪽 2개가 된다. 다만 scrolling은 동작 방식이
> 많이 달라서 익숙해지는 데 시간이 걸린다.


### 4.7 모든 모니터를 함께 전환하기 (allws 도우미)

**원하는 동작:** `Super + 2` 를 누르면 **두 모니터가 동시에** 2번 워크스페이스로 바뀐다.
(Windows의 가상 데스크톱이나 GNOME처럼)

Astur에는 이 기능이 없어서, Astur에 명령을 보내는 작은 도우미 프로그램 `allws.exe` 를
직접 만들어 쓴다. Windows에 기본으로 들어 있는 C# 컴파일러로 만들기 때문에 따로
설치할 것은 없다.

#### ① 소스 파일 저장

1. 설정 폴더(`%APPDATA%\Astur`)를 연다.
2. 메모장으로 새 파일을 만들고 **부록 C**의 내용을 통째로 붙여넣는다.
3. **파일 이름을 `allws.cs`** 로, 파일 형식은 **모든 파일**, 인코딩은 **UTF-8** 로 저장한다.

#### ② 빌드

터미널(PowerShell)에서 아래 두 줄을 그대로 실행한다.

```powershell
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /target:winexe /r:System.Web.Extensions.dll "/out:$env:APPDATA\Astur\allws.exe" "$env:APPDATA\Astur\allws.cs"
```

아무 메시지도 없이 끝나면 성공이다. 설정 폴더에 `allws.exe` 가 생겼는지 확인한다.

#### ③ 확인

4.2의 설정(`workspace_keys = F13 ...`, `ipc_enabled = true`, 긴 `extra_hotkeys` 줄)이 들어가 있어야 한다.

- [ ] 양쪽 모니터에 창을 하나씩 띄우고 `Super + 2` → **두 모니터 모두** 빈 화면이 된다
- [ ] `Super + 1` → 두 모니터 모두 원래 창이 돌아온다
- [ ] 창 하나를 고르고 `Super + Shift + 3` → 그 창이 3번으로 가고, 두 모니터 모두 3번이 된다
- [ ] 포커스(키보드 입력)는 원래 있던 모니터에 그대로 남는다

#### 알아둘 점

- 키를 누르고 바뀌기까지 아주 짧은 지연(0.1초 안팎)이 있다. 별도 프로그램을 실행하는 방식이라 그렇다.
- 상단 바에서 숫자를 **마우스로 누르면** 그 모니터만 바뀐다. 다시 `Super + 숫자` 를 누르면 맞춰진다.
- 동작하지 않으면 `%TEMP%\allws.log` 에 오류가 기록된다. 대부분 4.2의 설정이 빠졌거나
  YASB 연동(`status_bar = yasb`)이 꺼져 있는 경우다.
- 원래대로(모니터마다 따로) 돌리려면 `workspace_keys = 1 2 3 4 5 6 7 8 9 0` 으로 바꾸고,
  `extra_hotkeys` 에서 `allws.exe` 가 들어간 항목을 지운다.


------------------------------------------------------------------------

## 5. 상단 바 (YASB)

Astur 내장 바는 정해진 옵션만 바꿀 수 있고, 눌렀을 때 뜨는 팝업이 없다.
유튜브의 Hyprland 꾸미기 영상처럼 **누르면 달력, 플레이어, 그래프가 뜨는 바**는
**YASB**로 만든다. Astur는 워크스페이스 정보를 YASB에 보내 주는 기능을 갖고 있다.

### 5.1 완성 모습

```
 (⊞) (━1━ · · 3 ·) (♪ 노래제목)          ( 03:14 )          (☀ 3°) (↓57K ↑86K) (🔊 100) (˅) (⏻)
```

- 바 바탕은 투명하고, **위젯 하나하나가 떠 있는 둥근 알약**이다.
- 워크스페이스: 현재 것은 길쭉한 보라→파랑 알약, 창이 있는 것은 숫자, 빈 것은 작은 점.

| 누르는 곳 | 왼쪽 클릭 | 오른쪽 클릭 |
|---|---|---|
| Windows 로고 | 터미널 열기 | - |
| 워크스페이스 숫자 | 그 워크스페이스로 이동 (휠로도 이동) | - |
| 가수 - 제목 (앨범 아트 배경) | **플레이어 팝업** (큰 앨범 아트, 진행 바, 앱 볼륨) | 제목만 표시 |
| 제목 옆 ◀ ▶ ▶▶ | 이전 곡 / 재생·정지 / 다음 곡 | - |
| 시계 | **달력 팝업** (한국 공휴일 빨간색 표시) | 날짜 표시로 전환 |
| 날씨 | **7일 예보 카드** (요일을 누르면 시간별 그래프, 처음엔 도시 검색) | 최저/최고 기온 표시 |
| 네트워크 속도 | **네트워크 상세 팝업** | 표시 형식 전환 |
| 볼륨 | **볼륨 팝업** (전체 볼륨, 출력 장치 선택, `˅` 로 앱별 볼륨 펼치기) | 음소거 |
| `˅` | **트레이 아이콘 팝업** (Voicemeeter, Discord 등) | - |
| 전원 버튼 | **전원 메뉴** (화면 전체가 흐려지고 큰 버튼 6개: 잠금, 절전, 로그아웃, 재시작, 종료, 취소) | - |

음악이 재생 중일 때만 노래 제목이 보인다. 미디어 키를 지원하는 앱(Spotify, 브라우저의 YouTube 등)이면 된다.

### 5.2 Astur 쪽 준비

**`astur.conf`** 맨 끝(내 설정 블록 안)에 두 줄을 추가하고 저장한다.

```ini
# --- 상단 바: YASB 사용 ---
status_bar = yasb
yasb_enabled = true
```

> 3.0 이상은 `status_bar`, 2.x는 `yasb_enabled` 를 읽는다. 둘 다 넣어 두면 어느 버전이든 된다.

**`navbar.conf`** 맨 끝에 한 줄을 추가하고 저장한다. (Astur 내장 바 끄기)

```ini
enabled = false
```

저장하면 Astur 바가 사라진다. 이제 YASB를 설치한다.

### 5.3 YASB 설치

터미널에서:

```powershell
winget install AmN.yasb
```

설치가 끝나면 시작 메뉴에서 **YASB** 를 실행한다. 기본 모양의 바가 뜨면 설치 성공이다.

> 이 문서의 설정은 YASB **v2.0.7** (2026-12 기준 최신 정식 버전)에 맞춰 작성했고,
> 그 버전의 설정 검사 코드로 오류가 없는지 확인했다. 개발 중인 3.0은 설정 방식이
> 완전히 다르다. 나중에 YASB가 3.0으로 업데이트되면 이 설정을 그대로 쓸 수 없다.

### 5.4 설정 파일 넣기

1. 파일 탐색기 주소창에 아래를 입력한다.

   ```
   %USERPROFILE%\.config\yasb
   ```

2. 폴더 안의 `config.yaml` 과 `styles.css` 를 바탕화면에 복사해 백업한다.
3. `config.yaml` 을 메모장으로 열고, **내용을 전부 지운 뒤** 부록 A의 내용을
   통째로 붙여넣고 저장한다.
4. `styles.css` 도 똑같이 **전부 지우고** 부록 B의 내용을 붙여넣고 저장한다.
5. 저장하는 순간 바가 다시 그려진다. 안 바뀌면 트레이의 YASB 아이콘 우클릭 → **Reload**.

> 메모장에서 저장할 때 인코딩은 **UTF-8** 이어야 한다 (Windows 11 메모장 기본값).
> 설정에 오류가 있으면 YASB가 오류 창을 띄워 몇 번째 줄이 틀렸는지 알려 준다.

### 5.5 날씨 도시 설정

1. 바의 날씨 위젯을 왼쪽 클릭한다.
2. 검색 창에 도시 이름을 3글자 이상 입력한다 (예: `Seoul`).
3. 목록에서 고르면 저장된다. 다음부터는 누르면 7일 예보가 뜬다.

날씨 정보는 무료 Open-Meteo 서비스를 써서 가입이나 API 키가 필요 없다.

### 5.6 발로란트에서 바 숨기기

부록 A에 `hide_on_fullscreen: true` 를 넣어 두었다. 게임이 화면을 가득 채우면 바가 숨는다.

그래도 게임 위에 바가 보이면:

1. 발로란트 **설정** → **비디오** → **디스플레이 모드** 를 **전체 화면**으로 바꾼다.
   ("창 전체 화면"보다 확실하게 바를 덮는다.)
2. 그래도 안 되면 `config.yaml` 의 `auto_hide: false` 를 `auto_hide: true` 로 바꾼다.
   바가 평소에 숨어 있다가 마우스를 화면 위 끝에 댈 때만 나타난다.

#### YASB 팝업에서 설정으로 바꿀 수 없는 것

- 달력 오른쪽의 공휴일 날짜는 `25.12` (일.월) 형식으로 YASB 코드에 고정되어 있다.
- `Upcoming holidays`, `Set Alarm`, 날씨의 `Feels like` 같은 영어 문구도 코드에 고정되어 있다.
- 토요일 파랑 / 일요일 빨강 같은 요일별 색도 지원하지 않는다.

#### 볼륨 팝업의 장치 목록 줄이기

볼륨 팝업에는 Windows에 등록된 **모든 출력 장치**가 나온다. Voicemeeter를 쓰면 가상 장치가
십여 개 생겨 목록이 길어진다. YASB에는 장치를 숨기는 옵션이 없으므로 Windows에서 정리한다.

1. **설정** → **시스템** → **소리** → 맨 아래 **모든 사운드 장치**.
2. 쓰지 않는 출력 장치(예: 쓰지 않는 `Voicemeeter In 2~5`, `CABLE In 16ch`, 안 쓰는 모니터 스피커)를 누른다.
3. **오디오** 항목의 **허용 안 함**을 누른다. 다시 필요하면 같은 곳에서 **허용**.

> Voicemeeter 라우팅에 실제로 쓰는 장치는 끄면 안 된다. 하나씩 끄고 소리가 정상인지 확인한다.
>
> 이름을 짧게 바꾸고 싶으면: Windows 검색에서 **소리 설정 변경**(`mmsys.cpl`) → 장치 더블클릭 →
> 맨 위 이름 칸을 `메인 스피커` 처럼 바꾼다. 괄호 안 드라이버 이름은 그대로 남는다.

### 5.7 확인할 것

- [ ] 두 모니터 모두 위쪽에 위젯 알약들이 떠 있다.
- [ ] 왼쪽 섬에 워크스페이스 숫자가 보인다 ("Astur 꺼짐"이 보이면 5.2 다시 확인).
- [ ] `Super + 2` 를 누르면 두 모니터 바의 알약이 모두 2로 옮겨 간다.
- [ ] 시계를 누르면 달력이 뜬다.
- [ ] 음악을 틀고 노래 제목을 누르면 앨범 아트가 있는 플레이어가 뜬다.
- [ ] 자동 정렬된 창이 바 아래로 들어가지 않는다.
  - 들어간다면 `astur.conf` 에서 `outer_gap` 을 늘리거나, Astur를 Quit 후 다시 실행한다.
- [ ] 아이콘이 □로 보이지 않는다 (2단계 폰트 설치를 다시 확인).

### 5.8 더 꾸미고 싶다면

| 하고 싶은 것 | 방법 |
|---|---|
| 다른 사람이 만든 테마 써 보기 | 트레이의 YASB 아이콘 우클릭 → **Get Themes**. 미리보기를 보고 설치. 단, 테마가 Komorebi용 워크스페이스 위젯을 쓰면 부록 A의 `workspaces` 위젯으로 바꿔야 한다 |
| 바를 더 높게/낮게 | `config.yaml` 의 `height: 38` |
| 알약 테두리 색 바꾸기 | `styles.css` 의 `.widget` 안 `border` 색 |
| 바 알약 투명도 | `styles.css` 의 `.widget` 안 `rgba(17, 17, 27, 0.62)` 마지막 숫자 (0 = 완전 투명, 1 = 불투명) |
| 팝업 투명도 | `styles.css` 에서 `rgba(30, 30, 46, 0.28)` 을 모두 찾아 마지막 숫자를 바꾼다 |
| 아이콘 바꾸기 | https://www.nerdfonts.com/cheat-sheet 에서 아이콘을 찾아 코드(예: `f4bc`)를 `` 형식으로 `config.yaml` 에 입력 |
| 앨범 아트를 바에도 표시 | `media` 의 `show_thumbnail: true` |

> **Astur 3.0의 RSB 바:** Astur 3.0에는 팝업을 지원하는 새 내장 바(RSB)가 들어갈
> 예정이다. 아직 막 추가된 기능이라 이 문서는 검증된 YASB를 쓴다.

------------------------------------------------------------------------

## 5-B. YASB 3 (개발판)을 쓰는 경우

YASB 3은 설정 방식이 완전히 바뀌었다 (YAML 위젯 설정 + CSS → **QML 파일**). 위의 5장과 부록 A·B는
YASB 2.x용이다. YASB 3을 설치했다면 이 절을 따른다.

### 넣을 파일

`WinHyprland-YASB3.zip` 을 풀어서 `%USERPROFILE%\.config\yasb` 에 **덮어쓴다**.
(먼저 그 폴더를 통째로 백업해 둔다.)

```text
%USERPROFILE%\.config\yasb
├── config.yaml                          바 설정 (어느 모니터, 어떤 위젯)
├── themes\catppuccin-mocha.qml           색과 글꼴, 반투명
├── layouts\hypr.qml                      바 바탕은 투명, 왼쪽/가운데/오른쪽이 떠 있는 알약
└── widgets
    ├── ControlCenter\                    제어 센터 (새로 만든 위젯)
    ├── Dashboard\ (+ icons)              알림 + 시계 + 달력 + 날씨 (새로 만든 위젯)
    ├── Toasts\                           Hyprland 스타일 알림 팝업 (새로 만든 위젯)
    ├── GlazewmWorkspaces\                Astur 워크스페이스 (기본 위젯 색 변경)
    ├── Stats\                            네트워크↓↑ GPU CPU RAM (폭 고정, 숫자 오른쪽 정렬, 아이콘 오른쪽)
    ├── Media\                            기본 위젯 + 가수, 진행 바 표시
    ├── Weather\                          기본 날씨 위젯 (대시보드와 같은 도시, 팝업 1.2배)
    └── Volume\                           기본 볼륨 위젯 (팝업 1.2배)
```

**파일을 처음 넣은 뒤에는 YASB를 한 번 완전히 껐다 켠다** (트레이의 YASB 아이콘 우클릭 → **Exit**, 그다음
시작 메뉴에서 YASB 실행). YASB는 실행 중에 새로 생긴 QML 파일을 제대로 못 읽어서
`File name case mismatch` 오류를 낸다. 이미 있는 파일을 고치는 건 저장만 하면 바로 다시 그려진다. 오류가 있으면 YASB가 알림 창으로 몇 번째 줄인지 알려 주고,
`yasb.log` 에도 남는다. 터미널에서 `yasbc log` 로 실시간으로 볼 수 있다.

### 제어 센터 (오른쪽 끝 톱니 아이콘)

- 사용자 카드: 프로필 사진, 이름, 켜진 시간, 잠금 / Windows 설정 / 전원(절전·로그아웃·다시 시작·종료)
- 슬라이더: 볼륨, 마이크, 밝기(지원하는 모니터만)
- 빠른 토글: 방해 금지, 소리 끄기, 마이크 끄기, 다크 모드
- 원형 게이지: CPU, RAM, GPU, VRAM
- 지금 재생 중: 앨범 아트, 진행 바(눌러서 이동), 이전/재생/다음

### 대시보드 (가운데 시계)

- 왼쪽: Windows 알림 목록. 누르면 그 앱이 열리고, X로 하나씩, 휴지통 버튼으로 모두 지운다. 달 모양 버튼은 방해 금지.
- 오른쪽: 큰 시계, 달력(일요일 빨강, 토요일 파랑, `<` `>` 로 달 넘기기, 제목을 누르면 이번 달로), 날씨.
- 날씨는 처음에 도시 검색 칸이 보인다. `Wonju` 처럼 입력하고 목록에서 고른다. 돋보기 버튼으로 도시를 바꾼다.
- 알림 목록이 비어 있고 안내 문구가 보이면: **설정 → 개인 정보 및 보안 → 알림** 에서 앱의 알림 접근을 켠다.

### 알림 팝업 (Toasts)

새 알림이 오면 화면 오른쪽 위에 반투명 카드가 미끄러져 들어온다. 6초 뒤 사라지고(마우스를 올리면 멈춤),
누르면 그 앱이 열린다. 포커스를 가져가지 않아서 게임이나 타이핑을 방해하지 않고, 전체 화면일 때는 뜨지 않는다.
주 모니터에서만 뜬다.

**Windows 기본 알림과 두 번 보이지 않게 하기** (둘 중 하나)

- 방법 A, 간단: Windows **방해 금지**를 켠다 (설정 → 시스템 → 알림 → 방해 금지). Windows 배너는 안 뜨고
  알림은 알림 센터에 쌓이므로, YASB 팝업만 보인다. `Toasts.qml` 의 `respectDoNotDisturb` 는 `false` 그대로 둔다.
  단, 방해 금지 "우선순위 알림"에 등록된 앱은 Windows 배너도 같이 뜬다.
- 방법 B, 앱별: 설정 → 시스템 → 알림 → 앱 이름 → **알림 배너 표시** 끄기. 자주 오는 앱(Discord, 카카오톡 등)만
  끄면 된다.

### 단축키로 열기 (선택)

각 위젯 파일 위쪽 `Settings` 의 `hotkey` 에 값을 넣는다. 예: 제어 센터 `"win+alt+c"`, 대시보드 `"win+alt+n"`.
Astur 단축키와 겹치지 않는 조합을 고른다.

### 고치고 싶을 때

- 색, 크기, 글꼴: 각 파일 맨 위 `component Settings` 안의 값만 바꾸면 된다. 주석에 뜻이 적혀 있다.
- 전체 투명도: `themes\catppuccin-mocha.qml` 의 `Qt.alpha(색, 숫자)` 에서 숫자.
- 제어 센터와 대시보드 크기: 각 파일 `Settings` 의 `zoom` (기본 1.2). 알림 팝업 크기: `Toasts.qml` 의 `size` (기본 1.5).
- 바에 보이는 위젯 순서: `config.yaml` 의 `widgets`.
- 미디어 위젯은 YASB 3 기본 위젯이라 `제목 - 가수` 순서로만 보인다 (2.x처럼 순서를 바꾸는 설정이 없다).

> 이 파일들은 YASB 3 개발판의 공식 문서와 기본 위젯 소스를 기준으로 작성했고, `config.yaml` 은 YASB 3의
> 설정 검사 코드로 확인했다. QML 파일은 Windows에서 직접 실행해 보지 못했으므로, 처음 적용할 때 오류 알림이
> 뜨면 그 내용을 그대로 알려 주면 고칠 수 있다.

------------------------------------------------------------------------


## 5-C. end4 (illogical-impulse) 스타일로 바꾸기

[end4-pC](https://github.com/pctrade/end4-pC) 는 Hyprland용 셸(Quickshell)이라 Windows에서 그대로 돌릴 수 없다.
그래서 디자인과 동작을 YASB 3 위젯으로 하나씩 옮겼다. 지금까지의 작업 순서와 고친 문제는 함께 주는
**`end4-진행기록.md`** 에 적어 두었다.

| 단계 | 내용 |
|---|---|
| 1 | 공통 디자인(Material 3 색, 글꼴, 애니메이션) + 상단 바 |
| 2 | 오른쪽 사이드바 (빠른 설정, 알림, 달력·할 일·타이머) |
| 3 | 미디어 패널(가사), 알림 팝업, 볼륨·밝기 OSD |
| 4 | 독, 전원 메뉴, 화면 모서리 |
| 5 | 왼쪽 사이드바(AI·번역·미디어), 개요 화면 |
| 6 | 설정 앱, 배경화면 고르기 + 테마 색 자동, 잠금 화면 그림, 가짜 대기 잠금 화면 |
| 7 | 스포츠·애니 페이지, 프리셋, 다이내믹 아일랜드, 바 팝업, 오버레이, 화면 번역, 드롭 선반, 화면 테두리, 바탕화면 오른쪽 클릭 메뉴, 독 창 미리보기 |
| 8~10 | 바탕화면 위젯을 원본 크기·모양·꾸밈 그대로, 배경화면 효과, 온라인 프리셋 전부, 테마 전환 애니메이션 |
| 11 | 바탕화면 도우미(deskhook), Astur 색 맞추기, 색 자동 방식(원본 auto) |
| 12 | 화면 보호기(가짜 절전), 바 소리 막대, 소리 입력 장치 고르기, 가사 받기 공유, 잠금 화면 그림 수정, 렉·깜빡임 정리 |

가져오지 않는 것: 화면 캡처(Windows 캡처 도구 사용), 화상 키보드, 권한 요청 창, 이퀄라이저, 세로 바, Hyprland 전용 설정.
Windows의 진짜 잠금 화면은 모양을 바꿀 수 없다. 배경 그림만 바꿀 수 있다.

### 글꼴 4개 설치 (꼭 필요)

end4 아이콘은 글꼴로 그린다. 아이콘 글꼴이 없으면 **아이콘 자리가 빈칸**으로 보이고, 글자는 Segoe UI 로 대신 보인다.
설치 후에도 빈칸이면 글꼴 이름이 `Material Symbols Rounded` 인지 확인한다 (글꼴 파일을 두 번 눌러 맨 위 이름).

1. **Material Symbols Rounded**: <https://github.com/google/material-design-icons/tree/master/variablefont> 에서
   `MaterialSymbolsRounded[FILL,GRAD,opsz,wght].ttf` 를 내려받는다 (파일을 누르고 오른쪽 위 내려받기 버튼).
2. **Google Sans Flex**: <https://fonts.google.com/specimen/Google+Sans+Flex> 에서 `Get font` → `Download all`.
   (바탕화면 숫자·픽셀 시계가 이 글꼴의 너비·둥글기 축을 쓴다.)
3. **Space Grotesk**: <https://fonts.google.com/specimen/Space+Grotesk>.
4. **JetBrainsMono Nerd Font**: 2장에서 이미 설치했다.

프리셋이 Caveat, Pacifico 같은 글꼴을 쓰면 그 글꼴도 설치해야 그대로 보인다 (없으면 기본 글꼴).
각 파일을 마우스 오른쪽 버튼으로 누르고 **모든 사용자용으로 설치** 를 고른다. 그다음 YASB를 완전히 껐다 켠다.

### 넣을 파일

`WinHyprland-YASB3.zip` 의 내용을 `%USERPROFILE%\.config\yasb\` 에 덮어쓴다.

```
.config\yasb\
├─ config.yaml            ← end4 바를 쓰도록 바뀜 (margin 은 정수, 위젯은 left/center/right/hidden)
├─ config-hypr.yaml       ← 예전 Catppuccin 알약 바 (되돌릴 때 이 파일을 config.yaml 로)
├─ end4\                  ← 공통 부품 (모든 end4 위젯이 함께 씀)
│   ├─ Appearance, Config, ColorUtils, Icons, GlobalStates  (색·설정·아이콘·위젯끼리 연락)
│   ├─ StyledText, MaterialSymbol, RippleButton, StyledSlider, StyledSwitch, ...
│   └─ settings.ini        ← 처음 실행할 때 자동으로 생김 (모든 설정 값)
├─ themes\end4.qml, layouts\end4.qml
├─ widgets\E4...\         ← 바 위젯 + 화면에 따로 뜨는 end4 위젯들
└─ helpers\                ← hidetaskbar.cs, idlewatch.cs, deskhook.cs,
                             set-lockscreen.ps1, ocr-region.ps1, convert-image.ps1, astur-colors.ps1
```

- 파일을 새로 넣었으면 **트레이의 YASB 아이콘 → Exit 로 완전히 끄고 다시 켠다** (새 파일은 다시 켜야 읽는다).
- 덮어쓰기는 **지운 파일을 지우지 않는다**. 이름이 바뀐 파일의 옛 파일은 직접 지운다:
  `widgets\E4DesktopWidgets\Palette.qml`, `widgets\E4IdleLock\Palette.qml` (지금은 `NamedColors.qml`),
  `widgets\E4DesktopWidgets\MediaShaped.qml`.

### 바 구성

- 왼쪽: 검색 버튼(왼쪽 클릭 왼쪽 사이드바, 오른쪽 클릭 개요), 지금 창의 앱 이름 / 제목
- 가운데: 소리 막대(왼쪽) · 워크스페이스 · 소리 막대(오른쪽, 거울)
- 오른쪽: 시계 · 캡처/마이크/다크 모드 버튼 · 네트워크 속도, 트레이, 상태 아이콘 (방해 금지, 블루투스, 네트워크, 소리)
- 왼쪽에는 검색 버튼·창 제목에 이어 메모리·CPU·GPU 게이지와 미디어가 있다.

| 위치 | 동작 |
|---|---|
| 워크스페이스 숫자 | 누르면 모든 모니터가 그 번호로 바뀐다 (4.7의 `allws.exe` 사용). 휠로 앞뒤 이동 |
| 미디어 | 왼쪽 클릭 미디어 패널(가사), 가운데 클릭 재생/정지, 오른쪽 클릭 다음 곡, 휠로 다른 플레이어 |
| 바 소리 막대 | 가운데 워크스페이스 양옆. 소리가 날 때만 움직인다. 설정 앱 > 바 에서 켜고 끄기, 칸 수(한쪽), 높이, 굵기, 민감도 |
| 시스템 게이지 | 누르면 작업 관리자, 마우스를 올리면 CPU 속도·메모리·GPU 온도 |
| 시계 | 누르면 오른쪽 사이드바, 마우스를 올리면 달력·켜진 시간·남은 할 일 |
| 상태 아이콘 | 누르면 오른쪽 사이드바, 휠로 볼륨, 가운데 클릭 음소거. 종 아이콘은 알림 팝업이 꺼져 있다는 뜻 |
| 네트워크 속도 | 마우스를 올리면 1분 그래프 |
| 다크 모드 버튼 | end4 색과 Windows 앱 모드를 함께 바꾼다 |

### 오른쪽 사이드바

시계나 상태 아이콘을 누르거나 **Ctrl + Alt + N**. 바깥을 누르거나 Esc 로 닫는다. 다른 모니터의 시계를 누르면 그 모니터에 열린다.

| 부분 | 내용 |
|---|---|
| 배너 | 배경화면, 날짜, 사용자 사진·이름·켜진 시간. 오른쪽 버튼: YASB 다시 불러오기, 설정, 전원 메뉴 |
| 빠른 설정 | 인터넷, 블루투스, 방해 금지 / 마이크, 어두운 모드, 최고 성능, 소리 |
| 슬라이더 | 밝기(모니터가 지원할 때), 볼륨 |
| 미디어 | 재생 중일 때만. 흐린 앨범 아트, 진행 막대(끌어서 이동), 이전/재생/다음 |
| 알림 | 앱별로 묶임. 숫자 버튼으로 펼치기, 누르면 그 앱 열기, 가운데 클릭으로 하나 지우기, X 로 앱 알림 모두 지우기 |
| 아래 묶음 | 달력 / 할 일 / 타이머(집중 타이머·스톱워치). 오른쪽 화살표로 접기 |

- **2칸짜리 버튼**(인터넷, 블루투스, 소리)은 왼쪽 아이콘이 켜고 끄기, 글자 부분이 상세 창(Wi-Fi 목록과 암호, 블루투스 기기, 출력 장치와 앱별 볼륨). 1칸 버튼은 오른쪽 클릭이 상세 창.
- 알림 목록에 "권한이 없어요" 가 보이면 버튼을 눌러 Windows 설정에서 알림 접근을 허용한다.
- 알림 칸 왼쪽 아래 종 버튼은 **알림 팝업만 끈다**. 빠른 설정의 방해 금지는 Windows 방해 금지다.

### 미디어 패널, 알림 팝업, OSD

**미디어 패널**: 바의 미디어를 왼쪽 클릭. 흐린 앨범 아트 배경, 큰 앨범 아트, 진행 막대, 섞기/이전/재생/다음/반복, 플레이어 바꾸기.
**가사**: [LRCLIB](https://lrclib.net) 에서 싱크 가사를 받아 지금 줄을 크게 보여 준다. 줄을 누르면 그 위치로. "(Official Video)" 같은 꼬리는 떼고 찾는다.
미디어 패널, 왼쪽 사이드바, 바탕화면 미디어 위젯(1x3 가사 켜기, 2x3)이 **가사를 한 번만 받아 함께 쓴다** (`end4\LyricsStore.qml`). 가사가 길면 지금 줄이 가운데로 스크롤되고 줄을 누르면 그 위치로 간다.

**알림 팝업**: 새 알림이 오면 화면 오른쪽 위에 end4 카드로 뜬다 (기본 7초, 마우스를 올리면 멈춤). 앱 아이콘은 사이드바와 같은 방식으로 그린다.
Windows 배너와 두 번 보이지 않게 하려면 **Windows 방해 금지를 켜 둔다**. end4 팝업은 방해 금지와 상관없이 뜬다.

**OSD**: 볼륨, 마이크, 밝기가 바뀌면 화면 위 가운데에 1초 동안 알약이 뜬다.

### 독, 전원 메뉴, 화면 모서리

**독**: 화면 아래 가운데. 마우스를 **화면 맨 아래 가운데**에 대면 올라온다 (6장의 `hidetaskbar` 로 작업 표시줄을 숨겨야 한다).
- 왼쪽 클릭 열기 / 창 전환, 가운데 클릭 새로 열기, 오른쪽 클릭 메뉴(창 목록, 고정, 모두 닫기).
- **창 미리보기**: 아이콘에 마우스를 올리면 그 앱의 창들이 실시간 미리보기로 뜬다. 누르면 그 창으로, 가운데 클릭이나 X 로 닫기.
- 맨 왼쪽 핀 버튼으로 늘 보이게 고정. 프리셋을 바꿔도 "독 쓰기" 는 꺼지지 않는다 (꺼져 있으면 설정 앱 > 독·바탕화면).

**전원 메뉴**: 사이드바의 전원 버튼이나 **Ctrl + Alt + End**. 잠금 / 절전 / **화면 보호기** / 로그아웃 / 작업 관리자 / 종료 / 다시 시작. 최대 절전은 뺐다 (일반 절전이 이 PC 에선 이미 전원이 꺼진다).
**화면 보호기**는 end4 의 가짜 절전이다: 대기 화면을 바로 띄우고, 입력하면 진짜 Windows 잠금(Win+L)으로 넘어간다.

**화면 모서리**: 네 모서리를 둥글게 보이게 하는 장식. 화면 테두리(설정 앱 > 독·바탕화면 > 화면)도 여기서 그린다.

### 왼쪽 사이드바, 개요

**왼쪽 사이드바**: 바 맨 왼쪽 버튼이나 **Ctrl + Alt + A**. 홈 / AI / 번역 / 미디어 / 스포츠 / 애니.
- **AI**: Gemini 또는 OpenAI 호환 API. **로컬 AI**: 톱니바퀴 → "OpenAI 호환 / 로컬" → Ollama / LM Studio / llama.cpp 단추나 주소 직접 입력(끝은 보통 `/v1`), "목록 불러오기" 로 모델 고르기. 키는 `settings.ini` 에 그대로 저장되므로 그 파일을 남과 나누지 않는다.
- **번역**: 입력하면 잠시 뒤 자동 번역(Google 번역 무료 주소).
- **스포츠**: 리그별 날짜별 경기, 실시간 점수(1분마다), 순위표 (ESPN 공개 데이터).
- **애니**: yande.re / Konachan / Danbooru / waifu.im 그림 검색, **전체 연령 그림만**.

**개요**: 바 맨 왼쪽 버튼 **오른쪽 클릭**이나 **Ctrl + Alt + W**. 워크스페이스 칸과 창 미리보기, 바로 글자를 치면 Quick Launch 검색.

### 바탕화면 위젯

주 모니터 바탕화면에 뜨는 end4-pC 배경 위젯들이다. 다른 창 뒤에 있다. 켜고 끄기와 모양은 **설정 앱 > 독·바탕화면**,
또는 바탕화면 오른쪽 클릭 메뉴 > 위젯.

크기는 원본과 같은 **칸**(한 칸 132x120, 사이 12)으로 정한다. `1x3` 은 1줄 3칸(420x120), `2x3` 은 2줄 3칸(420x252).
카드는 원본처럼 주색 계열(primaryContainer) 바탕에 아주 둥근 모서리다.

| 위젯 | 모양 |
|---|---|
| 시계 | **쿠키**(쿠키 판 + 눈금·시침·분침·초침·날짜를 각각 고름, 가운데 시 눈금 판·시간 글자, 계속 돌기), **숫자**(글꼴·크기·굵기·너비·둥글기·색, 시와 분 위아래), **픽셀**(겹친 굵은 숫자, 가로 / 2x2), **하루**(배지 / 아침 / 필기체 / 굵은 카드). 아래 한마디(quote), 잠금 화면에서만 보이기 |
| 날씨 | 1x1 / 1x2 / 1x3 / 2x2 / 2x3 (습도·비·바람·자외선·해 뜸·해 짐). 설명은 한국어 |
| 미디어 | 1x1 / 1x2 / 1x3(아래 가사 켜기) / 2x2 / 2x3(가사 패널). 재생 중일 때만 |
| 사용량 | CPU · 메모리 · 배터리(없으면 디스크) 카드 세 장, 가로 / 세로 |
| 타이머 | 집중 타이머 · 스톱워치 · 카운트다운(+1분, +5분) 카드 세 장, 가로 / 세로. 모양 단추로 시작·멈춤, 오른쪽 클릭 처음으로 |
| 달력 | 1x1 오늘 / 1x2 이번 주 / 2x2 달 / 2x3 큰 날짜 + 달 |
| 할 일 · 메모 | 276x252 색 줄 목록. + 로 쓰기, 줄을 누르면 고치기, 오른쪽 클릭 지우기. 할 일은 사이드바와 같은 목록 |
| 사용자 카드 | 1x1 사진 / 1x2 인사 / 2x2 흐린 배경 + 단추 / 2x3 배너 + 켜진 시간. 프리셋의 사진·배너가 있으면 그것 |
| 세계 시계 | 2x2 도시 카드 넷 / 아날로그 시계 1~4개(가로·세로) |
| 소리 막대 | 막대 / 거울 / 점 / 오로라(화면 바닥 전체 너비), 고리(가운데 앨범 그림). 소리가 없으면 사라진다. 어느 프리셋에서든 쓸 수 있고, 소리 입력은 아래 "소리 입력 장치" 를 따른다 |
| 사진 카드 · 돌아가는 사진 | 그림 하나 / 폴더의 그림을 돌아가며. 그림을 끌어다 놓으면 바뀐다 |
| 모양 사진 | 그림을 Material 모양(33가지)으로 오림. 끌어다 놓기, 휠로 크기 |
| 스티커 | 투명 png 에 테두리. 끌어다 놓기, 휠 크기, Ctrl+휠 기울기, 두 번 클릭 기울기 되돌리기 |
| 문구 | 두 번 클릭해서 바로 고치기(Ctrl+Enter 저장, Esc 취소), 휠로 글자 크기 |

- **유리 바탕**: 카드 뒤에 흐린 배경화면 + 어두운 덧칠(원본 blurWidgets). **유리 카드**: 흐린 배경 + 주색 빛 + 밝은 테두리(원본 glass). 그림자 켜고 끄기.
- **옮기기**: 끌어서 옮기면 위치가 저장된다. 위치 고정 스위치로 막는다. "위치 처음으로" 로 되돌린다.
- **위젯 배율**: 0 이면 자동. 온라인 프리셋은 만든 사람 화면 크기(배경화면 이름의 `1920x1200` 같은 크기, 없으면 위젯 위치로 짐작)에 맞춰 위젯과 위치를 같은 비율로 키운다.
- **앞뒤 순서**: 프리셋의 z 값대로 겹친다 (예: Rails 의 날씨가 시계 모서리 위에 올라간다).
- 날씨는 YASB 날씨 위젯과 같은 위치를 쓴다. 켜진 시간은 1분마다 새로 읽는다.

### 소리 입력 장치 (소리 막대)

소리 막대(바·바탕화면·다이내믹 아일랜드)는 기본값 `auto` 로 소리를 잡는다. Voicemeeter 처럼 소리가 다른 장치로 나가면 막대가 거의 안 움직인다.
**설정 앱 > 독·바탕화면 > 소리 막대 > 스펙트럼 오디오 장치** 드롭다운에서 장치(예: `Voicemeeter AUX Input`)를 고른다. 값은 `settings.ini` 의 `audioSource` 에 저장되고 프리셋에는 담기지 않는다.
바탕화면 소리 막대 민감도는 설정 앱 값 0.5~3 이 내부 0~100(50 이 보통)으로 바뀐다. 반응이 약하면 장치부터 확인하고 그다음 민감도를 올린다.

### 배경화면 효과

설정 앱 > 독·바탕화면 > 배경화면 효과.

- **배경화면 흐리게**: 흐림 정도, 흐릴 범위(전체 / 절반 / 4분의 1, 왼쪽·오른쪽, 경계는 부드럽게).
- **가운데 모양 배경화면**: 단색 바탕 가운데에 그림을 모양으로 오림. "잠금(대기) 화면에서만" 을 켜면 대기 화면에만 나온다.
- **콜라주**: 온라인 프리셋의 여러 그림 배치(사이·여백·둥글기). 뒤에는 첫 그림을 흐리게 깐다.
- **잠금 화면 그림**: 대기 화면 배경 그림 (프리셋의 lockWall 을 받아 넣는다).
- 이 효과들은 바탕화면 위에 판을 한 장 깔아 그린다. 아래 deskhook 이 있으면 그 판을 **바탕화면 아이콘 뒤**에 붙여서 아이콘이 가려지지 않고 눌린다.
- 판은 화면 전체 크기가 되지 않게 위쪽 바 높이만큼 비운다 (전체 화면 크기 창이 있으면 YASB 가 전체 화면 앱으로 보고 바를 숨기기 때문).

### 바탕화면 오른쪽 클릭 메뉴와 deskhook

바탕화면 빈 곳을 오른쪽 클릭하면 end4 메뉴가 열린다: 배경화면 줄, 배경화면과 스타일, 위젯 켜고 끄기, 드롭 선반, end4 설정, 디스플레이·개인 설정, 터미널.
자리가 모자라면 마우스 왼쪽·위로 뒤집어 열린다. 빈 곳을 왼쪽 클릭하면 닫힌다.

이 클릭은 작은 도우미 **`deskhook.exe`** 가 받는다.
- 바탕화면 **빈 곳**의 오른쪽 클릭만 가로채고, 아이콘·휴지통 위는 원래 Windows 메뉴가 그대로 열린다.
- 배경화면 효과 판을 아이콘 뒤(WorkerW)에 붙인다.
- YASB 가 처음 켜질 때 `helpers\deskhook.cs` 를 `%APPDATA%\Astur\deskhook.exe` 로 **알아서 빌드**한다 (Windows 에 들어 있는 .NET Framework 4 의 csc).
  YASB 가 실행하고, YASB 가 꺼지면 같이 꺼진다. 직접 빌드하려면:

```powershell
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /target:exe "/out:$env:APPDATA\Astur\deskhook.exe" "$env:USERPROFILE\.config\yasb\helpers\deskhook.cs"
```

도우미가 없으면 예전 방식(바탕화면 위에 투명한 판을 깔아 클릭을 받음)으로 돌아간다. 이때는 바탕화면 아이콘을 누를 수 없다.

### 프리셋

설정 앱 > 프리셋.
- **내 프리셋**: 지금 상태(색, 바, 독, 바탕화면 위젯 전부, 배경화면 효과)와 배경화면을 저장하고 다시 적용한다.
- **온라인 프리셋**: [end4-pCpresets](https://github.com/pctrade/end4-pCpresets) 의 프리셋을 받는다. 색 방식, 투명도, 바 모양, 독 고정,
  바탕화면 위젯(켜짐·위치·앞뒤·크기 칸·모양·꾸밈 전부), 배경화면 효과, 콜라주, 배경화면 전환 효과를 옮긴다.
  배경화면·스티커·사진·사용자 사진·배너·잠금 화면 그림도 함께 받는다 (webp 는 png 로 바꿔 둔다, `helpers\convert-image.ps1`).
- **테마 전환**: 색이 0.9초 동안 부드럽게 바뀌고, 위젯은 차례로 새 자리로 미끄러지며, 켜지고 꺼지는 위젯은 나타나고 사라진다.
  배경화면은 YASB 전환 효과(원·마름모·나누기·위에서)로 바뀐다.
- 바 모양이 바뀌는 프리셋은 5초 뒤 `config.yaml` 여백을 고쳐 YASB 를 다시 읽게 한다.

### 색

end4 의 matugen 대신 씨앗 색 하나에서 Material 3 색을 만든다. 밝기 단계는 원본과 같은 L*(톤)를 쓰고, 색상·채도는 CIE LCh 로 근사한다.
- **씨앗 색 고르기**: 배경화면에서 원본(Material Score)처럼 색상별 비율과 채도로 점수를 매겨 고른다.
- **색 방식** (설정 앱 > 테마): 자동 / 기본(tonal-spot) / 차분(neutral) / 선명 / 대담 / 흑백 / 그림 그대로(content).
  **자동**은 원본과 같다: 배경화면의 색 풍부함(Hasler-Süsstrunk)이 40 미만이면 차분, 아니면 기본. 그래서 색이 적은 그림은 회색 두 가지에 흰 글자로 나온다.
- **Astur 색 맞추기**: 테마 색이 바뀌면 `astur.conf` 맨 끝의 `# >>> end4 colors` ~ `# <<< end4 colors` 묶음(창 테두리, 런처 색)을 다시 쓴다.
  Astur 는 저장하면 바로 적용한다. 4.2 에서 넣은 테두리·런처 색은 이 묶음이 덮는다. 설정 앱 > 테마 에서 끌 수 있다.

### 설정 앱, 배경화면 고르기, 대기 화면

**설정 앱**: 사이드바 톱니바퀴나 **Ctrl + Alt + I**. 테마 / 프리셋 / 바 / 사이드바·알림 / 독·바탕화면 / 잠금 화면 / AI / 정보.
바꾸면 바로 적용되고 `end4\settings.ini` 에 저장된다.

**배경화면 고르기**: **Ctrl + Alt + T**. 폴더(설정 앱에서 정함)의 그림 격자. 폴더를 정하지 않으면 사진 폴더 전체에서 스크린샷·카메라 앨범을 뺀 그림.
그림을 누르면 모든 모니터 배경화면이 바뀌고, 테마 색과 Windows 잠금 화면 그림도 바뀐다
(잠금 화면은 **Windows 설정 > 개인 설정 > 잠금 화면** 을 "사진" 으로 해 둬야 보인다.
Windows 는 잠금 화면 그림을 파일 경로로 기억하므로, `set-lockscreen.ps1` 이 매번 새 이름 파일을 만들어 지정하고 직전 파일만 남긴다).

**대기 화면 (가짜 잠금 화면)**: 입력이 없으면(기본 5분) end4 잠금 화면을 띄우고, 건드리면 곧바로 진짜 Windows 잠금(Win+L)으로 넘긴다.
시계는 기본 큰 숫자 또는 바탕화면 시계 모양(설정 앱 > 독·바탕화면 > 잠금 화면 시계). 가운데 모양 배경화면과 잠금 화면 그림도 여기에 나온다.
입력 감시는 도우미 `idlewatch.exe` 가 한다. `helpers\idlewatch.cs` 를 `%APPDATA%\Astur\` 에 복사하고:

```powershell
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /target:exe "/out:$env:APPDATA\Astur\idlewatch.exe" "$env:APPDATA\Astur\idlewatch.cs"
```

### 그 밖의 것

- **다이내믹 아일랜드**: `config.yaml` 의 `E4DynamicIsland` 줄 앞 `#` 를 지운다.
- **오버레이** (Ctrl+Alt+G): 화면 위에 시계·시스템·미디어·메모·조준점 패널. 조준점은 안티치트 게임(발로란트 등)에서 쓰지 않는다.
- **화면 번역** (Ctrl+Alt+X): 영역을 끌어 고르면 Windows OCR 로 읽어 번역한다.
- **드롭 선반**: 화면 오른쪽 가장자리 가운데로 파일을 끌어 와 잠깐 올려 둔다.

### settings.ini 직접 고치기

YASB 를 끄고 `end4\settings.ini` 를 메모장으로 열어 `[end4]` 아래 값을 바꾼다. 대부분은 설정 앱에서 바꿀 수 있다.

| 키 | 뜻 | 값 |
|---|---|---|
| `seedColor` | 씨앗 색 | `#rrggbb` |
| `schemeVariant` | 색 방식 | `auto`, `tonalspot`, `neutral`, `vibrant`, `expressive`, `monochrome`, `content` |
| `darkMode` | 어두운 모드 | `true` / `false` |
| `barStyle` | 바 모양 | `hug`, `float`, `islands` |
| `asturSync` | Astur 색 맞추기 | `true` / `false` |
| `desktopWidgets` | 바탕화면 위젯 전부 | `true` / `false` |
| `desktopMenu` | 바탕화면 오른쪽 클릭 메뉴 | `true` / `false` |
| `desktopWidgetScale` | 위젯 배율 | `0`(자동), `1`, `1.33` … |
| `bgBlur`, `bgCentered`, `bgCollage` | 배경화면 효과 | `true` / `false` |
| `barVisualizer` | 바 소리 막대 | `true` / `false` |
| `barVizBands`, `barVizHeight`, `barVizWidth`, `barVizSensitivity` | 바 소리 막대 칸 수(한쪽) / 높이 / 굵기 / 민감도 | 20 / 18 / 2 / 55 |
| `audioSource` | 소리 막대가 듣는 장치 | `auto` 또는 장치 이름 |

### 문제가 생기면 (end4)

- **YASB 가 로그 없이 멈추거나 바가 안 뜬다**: YASB 는 위젯 파일에 치명적인 실수가 있으면 아무것도 남기지 않고 멈춘다.
  `config.yaml` 의 `hidden:` 아래 `E4...` 줄 앞에 `#` 를 하나씩 붙여 가며 켜 보면 어느 위젯인지 찾을 수 있다.
  찾으면 그 위젯 이름을 알려 준다. 바탕화면 위젯이면 `settings.ini` 에서 `desktopVisualizer`, `desktopClock`, `bgBlur` 같은 값을 하나씩 `false` 로 바꿔 더 좁힌다.
- **경고 줄**: YASB 로그(`%LOCALAPPDATA%\YASB` 의 로그, 또는 `yasbc log`)에 `qml:` 이나 `.qml:줄번호` 가 붙은 줄을 그대로 알려 준다.
- **YASB 가 켜지자마자 꺼진다**: `config.yaml` 이 틀렸을 가능성이 크다 (margin 은 정수, 위젯 목록은 `left` / `center` / `right` / `hidden` 만). 파일을 YAML 로 읽어 보고, 바꿀 때 문자열 바꾸기를 쓰지 않는다 (`left:` 가 `margin:` 아래에도 있다).
- **새 위젯 폴더, 새 설정 키, 새 파일을 넣었는데 반영이 안 된다**: 있는 QML 파일의 수정은 저장하면 바로 적용되지만, 새 위젯 폴더·`Config.qml` 새 키·`qmldir` 새 줄·GlobalStates 새 신호는 YASB 를 트레이에서 Exit 후 다시 켜야 한다.
- **소리 막대가 안 움직인다**: 설정 앱에서 소리 입력 장치를 고른다 (위 "소리 입력 장치").
- **프리셋을 바꿀 때 렉이나 깜빡임**: 위젯 목록에 값이나 색 배열을 모델로 쓰면 값이 바뀔 때마다 위젯이 다시 만들어진다. 모델은 개수로, 값은 `list[index]` 로 읽는다.
- **바가 작업 관리자를 띄울 때만 보인다**: 화면 전체 크기 창이 있으면 YASB 가 바를 숨긴다. 지금은 바탕화면 판이 바 높이만큼 비워 두므로 생기지 않아야 한다.

### 저작권

end4-pC 는 GPL-3.0 이다. 이 이식본(`end4\`, `E4...` 위젯, `layouts\end4.qml`, `themes\end4.qml`, `helpers\deskhook.cs` 등)도 GPL-3.0 을
따른다. 혼자 쓰는 데는 제한이 없고, 남에게 나눠 줄 때는 소스와 함께 GPL-3.0 으로 공개해야 한다.

------------------------------------------------------------------------

## 6. 작업 표시줄 숨기기

상단 바와 독이 있으니 아래 작업 표시줄은 숨긴다. Windows 설정에는 작업 표시줄을 **완전히 끄는 항목이 없다**.
설정의 "자동으로 숨기기" 는 화면 맨 아래에 마우스를 대면 작업 표시줄이 올라오므로, end4 독과 같은 자리를 두고 겹친다.
그래서 작은 도우미 `hidetaskbar.exe` 로 작업 표시줄 창을 숨긴다. 탐색기를 바꾸지 않고 창만 숨기므로 되돌리기 쉽다.

### 6.1 작업 표시줄 항목 정리 (선택)

1. 작업 표시줄 빈 곳을 우클릭 → **작업 표시줄 설정**.
2. **작업 표시줄 항목** 에서 검색, 작업 보기, 위젯을 모두 끈다.

### 6.2 hidetaskbar 만들기

`WinHyprland-YASB3.zip` 의 `helpers\hidetaskbar.cs` 를 `%APPDATA%\Astur\` 에 복사한다 (allws.cs 와 같은 폴더).
PowerShell 에 붙여넣는다:

```powershell
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /target:winexe "/out:$env:APPDATA\Astur\hidetaskbar.exe" "$env:APPDATA\Astur\hidetaskbar.cs"
Start-Process "$env:APPDATA\Astur\hidetaskbar.exe"
```

작업 표시줄이 사라지면 성공이다. 이 프로그램은 계속 켜져 있으면서, 작업 표시줄이 다시 나타나면(탐색기 재시작,
시작 메뉴 등) 곧바로 다시 숨긴다. 자동 숨기기도 같이 켜서 창이 화면 아래 끝까지 쓰도록 한다. 메모리는 몇 MB 다.

시작 메뉴(Win 키), 알림 센터, 빠른 설정은 그대로 열린다. 트레이 아이콘은 YASB 바의 트레이에서 쓴다.

### 6.3 Windows 시작할 때 자동 실행

```powershell
$s = (New-Object -ComObject WScript.Shell).CreateShortcut("$([Environment]::GetFolderPath('Startup'))\hidetaskbar.lnk")
$s.TargetPath = "$env:APPDATA\Astur\hidetaskbar.exe"
$s.Save()
```

### 6.4 되돌리기

```powershell
& "$env:APPDATA\Astur\hidetaskbar.exe" show
```

감시를 끝내고 작업 표시줄을 다시 보이게 하고 자동 숨기기를 끈다. 자동 실행도 없애려면
`shell:startup` 폴더(Win+R 에 입력)에서 `hidetaskbar.lnk` 를 지운다.
작업 관리자에서 `hidetaskbar.exe` 를 그냥 끝내면 작업 표시줄은 숨은 채로 남는다. 그때도 위 명령을 실행하면 된다.

------------------------------------------------------------------------

## 7. 터미널 꾸미기 (Windows Terminal + PowerShell 7)

### 7.1 설치

시작 메뉴에서 **터미널** 을 검색해 연다. (Windows 11에는 Windows Terminal이 기본 설치되어 있다.)
아래를 붙여넣고 Enter.

```powershell
winget install Microsoft.PowerShell
```

설치가 끝나면 터미널을 닫았다가 다시 연다.

### 7.2 Catppuccin Mocha 테마 적용

1. 터미널 창 위쪽의 `˅` → **설정**.
2. 왼쪽 맨 아래 **JSON 파일 열기**. (메모장 등 편집기로 열린다.)
3. `"schemes": [` 를 찾는다. 바로 다음 줄에 아래 내용을 붙여넣는다.
   - `"schemes": []` 처럼 비어 있으면 `[` 와 `]` 사이에 넣고, 끝의 쉼표(`,`)는 지운다.

```json
        {
            "name": "Catppuccin Mocha",
            "background": "#1E1E2E",
            "foreground": "#CDD6F4",
            "cursorColor": "#F5E0DC",
            "selectionBackground": "#585B70",
            "black": "#45475A",
            "red": "#F38BA8",
            "green": "#A6E3A1",
            "yellow": "#F9E2AF",
            "blue": "#89B4FA",
            "purple": "#F5C2E7",
            "cyan": "#94E2D5",
            "white": "#BAC2DE",
            "brightBlack": "#585B70",
            "brightRed": "#F38BA8",
            "brightGreen": "#A6E3A1",
            "brightYellow": "#F9E2AF",
            "brightBlue": "#89B4FA",
            "brightPurple": "#F5C2E7",
            "brightCyan": "#94E2D5",
            "brightWhite": "#A6ADC8"
        },
```

4. 저장하고 다시 터미널 **설정** 화면으로 간다.
5. 왼쪽 **프로필** → **기본값** → **모양**:
   - **색 구성표**: `Catppuccin Mocha`
   - **글꼴**: `JetBrainsMono Nerd Font`
   - **배경 불투명도**: 85% 정도 (선택)
6. 왼쪽 **시작** → **기본 프로필**: `PowerShell` (검은 아이콘, 버전 7).
7. **저장**.

### 7.3 Clink + Powerlevel10k 느낌 만들기

cmd의 Clink와 zsh의 Powerlevel10k에 해당하는 것을 PowerShell 7에 설치한다.

| 원하는 것 | PowerShell에서 쓰는 것 |
|---|---|
| Powerlevel10k 같은 색 프롬프트 (git 브랜치, 실행 시간 등) | **Oh My Posh** |
| 회색 글씨 자동 추천, Tab 자동완성, 히스토리 검색 (Clink 기능) | **PSReadLine** (PowerShell 7에 내장) + **CompletionPredictor** |
| `Ctrl + R` 히스토리 퍼지 검색 | **fzf** + **PSFzf** |
| `ls` 에 파일 아이콘 | **Terminal-Icons** |
| `z 폴더이름` 으로 자주 가는 폴더 이동 | **zoxide** |

#### ① 스크립트 실행 허용과 프로필 파일 만들기

Windows Terminal에서 **PowerShell 7** 탭을 열고 한 줄씩 붙여넣는다.

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

확인 질문이 나오면 `Y` 를 입력한다.

```powershell
if (!(Test-Path $PROFILE)) { New-Item -Path $PROFILE -ItemType File -Force }
```

#### ② 프로그램 설치

```powershell
winget install JanDeDobbeleer.OhMyPosh --source winget
winget install junegunn.fzf
winget install ajeetdsouza.zoxide
```

```powershell
Install-Module PSFzf, Terminal-Icons, CompletionPredictor -Scope CurrentUser
```

"신뢰할 수 없는 리포지토리" 질문이 나오면 `A` (모두 예)를 입력한다.

**설치가 끝나면 터미널을 완전히 닫았다가 다시 연다.** (새 프로그램을 인식시키기 위해)

#### ③ 프롬프트 테마 받기

테마를 내 PC에 저장해 두면 터미널이 더 빨리 열린다.

```powershell
New-Item -ItemType Directory -Force "$HOME\.config\ohmyposh" | Out-Null
Invoke-WebRequest "https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/catppuccin_mocha.omp.json" -OutFile "$HOME\.config\ohmyposh\theme.omp.json"
```

> **Powerlevel10k와 최대한 비슷하게** 하고 싶다면 위 주소의 `catppuccin_mocha` 를
> `powerlevel10k_rainbow` 로 바꿔서 다시 실행한다. 다른 테마는
> https://ohmyposh.dev/docs/themes 에서 미리 볼 수 있다.

#### ④ 프로필에 설정 넣기

```powershell
notepad $PROFILE
```

메모장이 열리면 아래를 **통째로** 붙여넣고 저장한다.

```powershell
# ============================================================
# WinHyprland PowerShell 프로필
# ============================================================

# --- 자동 추천과 자동완성 (Clink 스타일) ---
Import-Module CompletionPredictor
Set-PSReadLineOption -PredictionSource HistoryAndPlugin
Set-PSReadLineOption -PredictionViewStyle InlineView
Set-PSReadLineOption -HistorySearchCursorMovesToEnd
Set-PSReadLineOption -Colors @{ InlinePrediction = '#6c7086' }
# Tab: 후보를 메뉴로 보여 주기
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
# 위/아래 방향키: 지금까지 입력한 글자로 시작하는 명령만 히스토리에서 찾기
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

# --- ls 아이콘 ---
Import-Module Terminal-Icons

# --- fzf: Ctrl+R 히스토리 검색, Ctrl+T 파일 찾기 ---
Import-Module PSFzf
Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'

# --- 프롬프트 (Powerlevel10k 스타일) ---
oh-my-posh init pwsh --config "$HOME\.config\ohmyposh\theme.omp.json" | Invoke-Expression

# --- zoxide: z 폴더이름 (반드시 맨 마지막) ---
Invoke-Expression (& { (zoxide init powershell | Out-String) })
```

터미널을 닫았다가 다시 연다.

#### ⑤ 확인

- [ ] 프롬프트가 색 블록으로 바뀌었다. git 폴더에 들어가면 브랜치 이름이 보인다.
- [ ] 명령을 치기 시작하면 뒤에 **회색 추천**이 보인다. `→` 키로 받아들인다.
- [ ] `F2` 를 누르면 추천이 목록 형태로 바뀐다. (다시 누르면 원래대로)
- [ ] `git ch` 까지 치고 `Tab` 을 누르면 후보 메뉴가 뜬다.
- [ ] `Ctrl + R` 로 지난 명령을 퍼지 검색할 수 있다.
- [ ] `ls` 결과에 파일 아이콘이 보인다.
- [ ] 한 번 `cd` 로 가 본 폴더는 `z 폴더이름일부` 로 바로 이동한다.

#### ⑥ cmd(Clink)에도 같은 프롬프트 적용 (선택)

Clink 1.7 이상이면 Oh My Posh를 기본 지원한다. **cmd** 에서 실행:

```bat
clink config prompt use oh-my-posh
clink set ohmyposh.theme "%USERPROFILE%\.config\ohmyposh\theme.omp.json"
```

cmd를 다시 열면 PowerShell과 같은 프롬프트가 보인다.

#### 문제가 생기면

| 증상 | 해결 |
|---|---|
| 프롬프트와 `ls` 아이콘이 ◆ □ ? 로 보임 | 터미널 글꼴이 Nerd Font가 아니다. 아래 "아이콘이 깨질 때" 참고 |
| 배경이 Catppuccin 색이 아니라 새까맣다 | 글꼴과 같은 원인. 아래 "아이콘이 깨질 때"의 2번 |
| "프로필을 로드하는 데 1000ms 이상" | 프롬프트 첫 표시가 느린 것. 프로필에서 `Import-Module Terminal-Icons` 와 `Import-Module CompletionPredictor` 줄 앞에 `#` 을 붙여 하나씩 꺼 보고 차이가 큰 것만 끈다 |
| "스크립트를 실행할 수 없습니다" | ①의 `Set-ExecutionPolicy` 다시 실행 |
| `oh-my-posh` / `zoxide` / `fzf` 를 찾을 수 없다고 나옴 | 터미널을 완전히 닫고 다시 열기. 그래도 안 되면 PC 재시작 |
| 터미널이 열리는 데 오래 걸림 | 프로필에서 `Import-Module Terminal-Icons` 줄 앞에 `#` 을 붙여 끄기 |
| 설정이 꼬임 | `notepad $PROFILE` 로 열어 내용을 모두 지우고 저장하면 기본 상태 |

#### 아이콘이 깨질 때 (◆, □, ?)

**1. 글꼴이 설치됐는지 확인**

```powershell
(New-Object System.Drawing.Text.InstalledFontCollection).Families | Where-Object Name -like '*JetBrains*'
```

`JetBrainsMono Nerd Font` 가 목록에 없으면 Oh My Posh로 바로 설치한다.

```powershell
oh-my-posh font install JetBrainsMono
```

설치 후 터미널을 **완전히 닫았다가** 다시 연다.

**2. 지금 쓰는 프로필에 글꼴과 색이 들어갔는지 확인**

7.2에서 **기본값**에 설정해도, 개별 프로필(PowerShell, Windows PowerShell 등)에 따로 지정된
값이 있으면 그게 이긴다.

1. 터미널 설정 → 왼쪽 **프로필** → 지금 쓰는 **PowerShell** (검은 아이콘) → **모양**.
2. **색 구성표**와 **글꼴** 옆에 **원래대로**(↺) 버튼이 보이면 눌러서 기본값을 따르게 한다.
   또는 여기서 직접 `Catppuccin Mocha`, `JetBrainsMono Nerd Font` 로 고른다.
3. **저장**.

JSON으로 확실하게 넣으려면 `settings.json` 의 `"profiles"` → `"defaults"` 를 이렇게 만든다.

```json
"defaults": {
    "colorScheme": "Catppuccin Mocha",
    "font": { "face": "JetBrainsMono Nerd Font", "size": 11 },
    "opacity": 85
},
```


------------------------------------------------------------------------

## 8. 파일 관리자 (Files)

### 8.1 설치

1. https://files.community/ 에 접속한다.
2. 다운로드 버튼으로 설치한다. (Microsoft Store 버전은 후원용 유료 버전이고 기능은 같다.)
3. 설정에서 테마를 **어둡게** 로 바꾼다.

### 8.2 Win + E로 Files 열기

1. Files 실행 → 오른쪽 위 톱니바퀴(설정) → **고급** (또는 **실험적 기능**).
2. **Files를 기본 파일 관리자로 설정** 을 켠다.
3. `Win + E` 를 눌러 Files가 열리는지 확인한다.

> 이 기능은 실험 기능이다. 바탕화면의 폴더를 더블클릭했을 때 열리지 않는 등
> 문제가 생기면 이 옵션만 끄면 원래대로 돌아간다.
>
> 기존 탐색기가 필요할 때는 `Win + Shift + E` (4.2에서 설정함). 만약 이 키로도
> Files가 열린다면 Files의 기본 파일 관리자 옵션이 탐색기 실행까지 가로챈 것이다.
> 탐색기가 필요할 때 잠시 옵션을 끄면 된다.

`explorer.exe` 는 **절대 삭제하거나 이름을 바꾸지 않는다.** 파일 열기/저장 창 등
Windows의 많은 기능이 여전히 탐색기를 쓴다.

------------------------------------------------------------------------

## 9. 바탕화면 위젯 (Rainmeter, 선택)

Astur에는 바탕화면 위젯 기능이 없어서 Rainmeter를 쓴다. Rainmeter는 키보드 훅을
쓰지 않아서 게임 호환성 부담이 적다.

1. https://www.rainmeter.net/ 에서 최신 버전을 받아 설치한다.
2. 처음 실행하면 기본 위젯(illustro)이 바탕화면에 뜬다.
3. 원하는 스킨을 찾는다: https://www.deviantart.com/rainmeter 또는
   Reddit의 r/Rainmeter에서 `catppuccin` 으로 검색.
   - 스킨 파일은 `.rmskin` 이다. 더블클릭하면 설치된다.
4. 위젯을 우클릭 → **설정** → **위치** → **바탕화면** 으로 두면 창 아래에 깔린다.
5. 필요 없는 기본 위젯은 우클릭 → **스킨 언로드**.

> 창이 자동 정렬되면 바탕화면이 거의 가려진다. 위젯은 **빈 워크스페이스**
> (예: `Win + 0`)에서 주로 보게 된다. 위젯 전용 워크스페이스를 하나 정해 두면 좋다.
>
> 시스템 사용량(CPU/RAM/GPU)을 보고 싶다면 상단 바 대신 Rainmeter 위젯으로 두면 좋다.

------------------------------------------------------------------------

## 10. 움직이는 배경화면 (Wallpaper Engine, 선택)

1. Steam에서 Wallpaper Engine을 구매·설치한다.
2. 각 모니터에 배경을 따로 지정할 수 있다.
3. Wallpaper Engine **설정** → **성능** 에서
   **다른 애플리케이션이 전체 화면일 때: 일시정지** 로 설정한다. (게임 중 GPU 절약)
4. 4.2에서 `workspace_wallpapers =` 를 비워 두었는지 확인한다. 이 값이 있으면
   워크스페이스를 바꿀 때마다 Astur가 배경을 덮어쓴다.

> 창이 미끄러지는 애니메이션(glide)은 배경화면의 정지 사진 위에 그려진다. 움직이는
> 배경을 쓰면 애니메이션 순간에 배경이 잠깐 멈춘 것처럼 보일 수 있다. 정상이다.

------------------------------------------------------------------------

## 11. 발로란트 테스트

이 구성에서 키보드 훅을 쓰는 프로그램은 **Astur 하나**다. 문제가 생기면 원인을
찾기 쉽다.

### 11.1 테스트 순서

Astur를 켠 상태에서 하나씩 확인하고 체크한다.

- [ ] 라이엇 클라이언트가 정상적으로 열린다 (떠 있는 창으로 뜸)
- [ ] 발로란트가 정상 실행되고 Vanguard 오류가 없다
- [ ] 게임 안에서 Alt 키 바인딩이 정상 동작한다 (Win 모드라서 Alt는 게임에 그대로 전달됨)
- [ ] 게임 화면 위에 상단 바가 겹치지 않는다 (겹치면 5.6)
- [ ] 게임을 끈 뒤 `Win + 1` 등 Astur 단축키가 다시 동작한다
- [ ] 두 모니터 사이로 마우스가 정상적으로 이동한다
- [ ] 사용자 지정 대전 1판을 끝까지 문제없이 마친다

### 11.2 문제가 생기면

1. 먼저 `Win + T` 로 타일링만 끄고 다시 해 본다.
2. 그래도 문제면 Astur 트레이 아이콘 우클릭 → **Quit** 후 게임한다.
   (Quit하면 창 위치가 원래대로 복원된다.)
3. 이 방법으로 해결되면 **"게임할 때는 Astur 종료"** 를 운영 규칙으로 정한다.
4. 상단 바가 게임 위에 겹치면 5.6을 따라 한다.
5. YASB 자체가 의심되면 트레이의 YASB 아이콘 우클릭 → **Exit** 후 테스트한다.
   YASB는 키보드 훅을 쓰지 않아서 Vanguard 문제의 원인일 가능성은 낮다.

> 게임 중 실수로 Win 키를 누르면 시작 메뉴가 열려 게임이 내려갈 수 있다. 이건
> 원래 Windows 동작이다. 거슬리면 부록을 본다.

------------------------------------------------------------------------

## 12. 자동 시작 켜기

모든 테스트를 통과한 뒤에 켠다.

- **방법 1:** Astur 설정 화면(트레이 아이콘 → Settings)에서 Windows 시작 시 실행 옵션을 켠다.
- **방법 2 (설정에 없을 때):**
  1. 파일 탐색기 주소창에 `shell:startup` 입력 → Enter.
  2. 시작 메뉴에서 Astur를 찾아 우클릭 → **파일 위치 열기**.
  3. 그 폴더의 Astur 바로가기를 1번 폴더에 복사해서 붙여넣는다.
- **YASB:** 트레이의 YASB 아이콘 우클릭 메뉴에 자동 시작 옵션이 있으면 켠다. 없으면
  방법 2와 같은 방식으로 YASB 바로가기를 `shell:startup` 폴더에 넣는다.

재부팅해서 Astur와 YASB가 자동으로 켜지고, 바에 워크스페이스가 표시되는지 확인한다.

**마지막으로** Astur 설정 폴더와 `%USERPROFILE%\.config\yasb` 폴더를 통째로 복사해 백업한다. PowerShell 프로필(`$PROFILE`)도 같이 복사해 두면 좋다.

------------------------------------------------------------------------

## 13. 단축키 요약표

`Super` = **Windows 키**

### 자주 쓰는 것

| 단축키 | 기능 |
|---|---|
| `Super + Space` | 앱 런처 (앱, 파일 검색, 계산기) |
| `Super + Enter` | 터미널 |
| `Super + Shift + Enter` | 브라우저 |
| `Super + Q` | 창 닫기 |
| `Super + F` | 창을 떠 있게/정렬로 전환 |
| `Super + 1 ~ 0` | 모든 모니터를 그 번호의 워크스페이스로 (4.7) |
| `Super + Shift + 1 ~ 0` | 현재 창을 그 번호로 보내고 모든 모니터 전환 (4.7) |
| `Super + E` | Files |
| `Super + Shift + E` | 기존 탐색기 |
| `Super + Shift + Space` | 시스템 메뉴 (잠금, 재시작, 설정 다시 불러오기) |
| `Super + L` | 화면 잠금 |

### 창 다루기

| 단축키 | 기능 |
|---|---|
| `Super + J` / `K` | 다음/이전 창으로 포커스 |
| `Super + Shift + J` / `K` | 다음/이전 창과 자리 바꾸기 |
| `Super + 방향키` | 그 방향 창으로 포커스 |
| `Super + Shift + 방향키` | 창을 그 방향으로 이동 (다른 모니터 포함) |
| `Super + H` / `O` | 크기 줄이기/늘리기 (`L` 은 잠금이라 `O` 로 자동 변경됨) |
| `Super + M` | 현재 창을 큰 자리(master)로 |
| `Super + T` | 자동 정렬 전체 켜기/끄기 |
| `Super + G` | 격자 레이아웃 (창 4개면 2개/2개) |
| `Super + Shift + G` | master 레이아웃으로 복귀 |
| `Super + 마우스 왼쪽 드래그` | 창 옮기기 |
| `Super + 마우스 오른쪽 드래그` | 창 크기 조절 |

### end4 (5-C)

| 단축키 | 기능 |
|---|---|
| `Ctrl + Alt + N` | 오른쪽 사이드바 |
| `Ctrl + Alt + A` | 왼쪽 사이드바 (AI, 번역, 미디어, 스포츠, 애니) |
| `Ctrl + Alt + W` | 개요 (워크스페이스 + 검색) |
| `Ctrl + Alt + T` | 배경화면 고르기 |
| `Ctrl + Alt + I` | end4 설정 앱 |
| `Ctrl + Alt + End` | 전원 메뉴 |
| `Ctrl + Alt + G` | 오버레이 |
| `Ctrl + Alt + X` | 화면 번역 |
| 바탕화면 빈 곳 오른쪽 클릭 | end4 바탕화면 메뉴 |

### 복구용 (Windows 기본)

| 단축키 | 기능 |
|---|---|
| `Ctrl + Shift + Esc` | 작업 관리자 |
| `Ctrl + Alt + Delete` | 보안 화면 |
| `Win` 단독 | 시작 메뉴 |

> Astur 단축키는 같은 자리의 Windows 단축키를 대신한다. 예를 들어 `Win + T`,
> `Win + M`, `Win + Q`, `Win + F` 의 원래 Windows 기능은 더 이상 동작하지 않는다.
> `Win + Space` 의 입력 언어 전환도 런처로 바뀐다. 한/영 전환은 **한/영 키**를 쓴다.

------------------------------------------------------------------------

## 14. 문제 해결

| 증상 | 해결 |
|---|---|
| Win 키 단축키가 안 먹고 왼쪽 Alt가 먹음 | `astur.conf` 맨 끝에 `main_key = win` 이 있는지 확인. 저장 후에도 안 되면 Astur Quit → 재실행 |
| 설정을 바꿨는데 반영이 안 됨 | 메모장에서 저장했는지 확인. 오타가 있으면 조용히 무시됨. `Win + Shift + Space` → **Reload** |
| 설정을 망가뜨림 | Astur Quit → 설정 폴더를 지우고 바탕화면의 `Astur-원본` 을 원래 자리에 복사한 뒤 원래 폴더 이름(`Astur` 또는 `.astur`)으로 변경 |
| 창이 엉뚱하게 배치됨 | `Win + T` 두 번 (정렬 껐다 켜기) |
| 어떤 앱이 자꾸 이상하게 정렬됨 | 그 앱을 떠 있는 창으로: 작업 관리자 → **세부 정보** 탭에서 프로세스 이름(예: `app.exe`) 확인 → `window_rules` 줄 끝에 ` ;; float|app.exe` 추가 |
| Astur가 멈춤 | `Ctrl + Shift + Esc` → 작업 관리자에서 Astur 끝내기 |
| 작업 관리자 같은 관리자 창은 정렬 안 됨 | 정상. 필요하면 Astur를 관리자 권한으로 실행한다 |
| 상단 바가 안 보임 | YASB가 실행 중인지 트레이에서 확인. `config.yaml` 오류 창이 떴다면 그 줄 수정 |
| 바에 "Astur 꺼짐" 표시 | `astur.conf` 에 `status_bar = yasb`, `yasb_enabled = true` 확인 후 Astur Quit → 재실행 |
| 워크스페이스 숫자 대신 `m12345-w2` 같은 글자가 보임 | 부록 A의 `workspaces` 위젯이 `{display_name}` 을 쓰는지 확인 |
| 바에서 워크스페이스를 눌렀더니 창이 다 사라짐 | 빈 워크스페이스로 이동한 것. `Super + 1` 이나 바의 1번을 누르면 돌아온다 |
| 바가 두 줄(Astur 바 + YASB) | `navbar.conf` 맨 끝에 `enabled = false` |
| 바에 한글이 □로 보임 | `styles.css` 맨 위 `font-family` 에 `'Malgun Gothic'` 이 있는지 확인 |
| 바 아이콘 대신 □가 보임 | 2단계 폰트를 "모든 사용자용"으로 설치했는지 확인. 그래도 안 되면 `styles.css` 의 `'JetBrainsMono NFP'` 를 `'JetBrainsMono Nerd Font Propo'` 로 |
| 플레이어 팝업 버튼이 □로 보임 | Windows 11 기본 글꼴 `Segoe Fluent Icons` 가 필요하다. Windows 업데이트 확인 |
| 크기 고정 앱이나 설치 창이 늘어나서 깨짐 | 그 창에서 `Super + F`. 영구 해결은 4.5 참고 |
| 런처가 이상하게 보임 | `astur.conf` 의 `acrylic = false` |
| 옛날 게임이나 캡처 프로그램이 이상함 | `unfocused_opacity = 1.0` 인지 확인 (1.0 미만이면 모든 창 방식이 바뀜) |
| 다른 앱 창이 갑자기 앞으로 튀어나옴 | Astur는 포커스 이동을 위해 Windows의 "포커스 뺏기 방지"를 끈다. 거슬리면 `foreground_lock_disable = false` |
| 설정 폴더를 못 찾겠음 | `%APPDATA%\Astur` 또는 `%USERPROFILE%\.astur`. 또는 `Win + Shift + Space` → **open_config** |
| 원인을 모르겠음 | 설정 폴더의 `astur.log` 확인. GitHub Issues에 올릴 때는 터미널에서 Astur 설치 폴더로 이동해 `astur.exe --check` 결과를 첨부 |

------------------------------------------------------------------------

## 15. 원래대로 되돌리기

**잠깐 끄기:** 트레이의 Astur 아이콘 우클릭 → **Quit**. 창 위치가 복원된다.

**완전히 제거:**

1. Astur Quit.
2. **설정** → **앱** → **설치된 앱** → Astur → **제거**.
3. 설정 폴더 삭제 (`%APPDATA%\Astur` 또는 `%USERPROFILE%\.astur`).
4. **설정** → **앱** → YASB 제거, `%USERPROFILE%\.config\yasb` 폴더 삭제.
5. 작업 표시줄 설정에서 **자동으로 숨기기** 해제.
6. Files의 **기본 파일 관리자** 옵션 끄기.
7. 12단계에서 시작 프로그램 폴더에 넣은 바로가기 삭제.

**그래도 이상하면:** 1단계에서 만든 복원 지점으로 되돌린다.
시작 메뉴 → `복원 지점 만들기` → **시스템 복원** → `WinHyprland 설치 전` 선택.

------------------------------------------------------------------------

## 16. 부록: Win 키 단독 입력 막기 (AutoHotkey, 선택)

Astur는 `Win + 다른 키` 를 누를 때만 시작 메뉴가 안 뜨게 막아 준다.
Hyprland처럼 **Win만 눌렀을 때도 아무 일도 없게** 하고 싶을 때만 따라 한다.

> **주의:** 키보드 훅을 쓰는 프로그램이 하나 더 늘어난다. Astur와 같은 Win 키를
> 다루므로 충돌할 수 있고, 11단계 발로란트 테스트를 **처음부터 다시** 해야 한다.
> 꼭 필요하다고 느껴질 때만 적용한다.

1. https://www.autohotkey.com/ 에서 **v2** 를 받아 설치한다.
2. 바탕화면 우클릭 → **새로 만들기** → **AutoHotkey Script** → 이름 `NoStartMenu`.
3. 파일 우클릭 → **연결 프로그램** → **메모장**. 기존 내용 아래에 한 줄 추가:

```ahk
~LWin::Send "{Blind}{vkE8}"
```

4. 저장 후 파일을 더블클릭해 실행한다.
5. 확인할 것:
   - [ ] Win만 눌렀다 떼면 시작 메뉴가 안 열린다
   - [ ] `Win + Space`, `Win + 1`, `Win + L` 은 여전히 정상이다
   - [ ] 발로란트 테스트 통과
6. 문제가 있으면 트레이의 초록색 **H** 아이콘 우클릭 → **Exit**, 파일 삭제.
7. 계속 쓰려면 12단계 방법 2처럼 이 파일의 바로가기를 `shell:startup` 에 넣는다.

시작 메뉴가 필요할 때는 `Ctrl + Esc` 로 열 수 있다.

------------------------------------------------------------------------

## 17. 부록 A: YASB `config.yaml`

5.4단계에서 `%USERPROFILE%\.config\yasb\config.yaml` 에 통째로 붙여넣는다.
YASB v2.0.7의 설정 검사 코드로 오류가 없는지 확인한 내용이다.

```yaml
# ============================================================
# WinHyprland - YASB 설정 (YASB v2.0.7 기준)
# 위치: C:\Users\<사용자>\.config\yasb\config.yaml
# 저장하면 바로 다시 불러온다 (watch_config).
# ============================================================
watch_config: true
watch_stylesheet: true
debug: false
update_check: true
show_systray: true

tooltip:
  offset: 8
  blur_effect:
    enabled: true
    dark_mode: true
    round_corners: true
    round_corners_type: "small"
    border_color: "None"

bars:
  hypr-bar:
    enabled: true
    screens: ["**"]               # 모든 모니터
    class_name: "yasb-bar"
    alignment:
      position: "top"
      align: "center"
    blur_effect:
      enabled: false              # 바 배경은 투명, 섬(island)만 그린다
      dark_mode: false
      round_corners: false
      round_corners_type: "normal"
      border_color: "None"
    window_flags:
      always_on_top: false
      windows_app_bar: true       # 창이 바 아래로 들어가지 않게 자리 확보
      hide_on_fullscreen: true    # 발로란트 등 전체 화면에서는 숨김
      hide_on_maximized: false
      auto_hide: false
    dimensions:
      width: "100%"
      height: 38
    padding:
      top: 6
      left: 10
      bottom: 0
      right: 10
    animation:
      enabled: true
      duration: 250
      type: "slide"
    widgets:
      left:   ["logo", "workspaces", "media"]
      center: ["clock"]
      right:  ["weather", "traffic", "gpu", "cpu", "memory", "volume", "systray", "power_menu"]

widgets:
  # ---------- 왼쪽 ----------
  logo:
    # 장식용 로고. 왼쪽 클릭: 터미널 열기
    type: "yasb.custom.CustomWidget"
    options:
      label: "\uf17a"
      label_alt: "\uf17a"
      class_name: "logo-widget"
      callbacks:
        on_left: "exec wt"
        on_right: "do_nothing"

  workspaces:
    # Astur가 GlazeWM과 같은 방식으로 워크스페이스 정보를 보낸다 (astur.conf: yasb_enabled = true)
    type: "glazewm.workspaces.GlazewmWorkspacesWidget"
    options:
      offline_label: "Astur 꺼짐"
      hide_if_offline: false
      # 각 모니터 바에는 그 모니터의 워크스페이스만 표시
      # (Super+숫자는 allws 도우미가 모든 모니터를 함께 바꾸므로 번호가 항상 같다)
      monitor_exclusive: true
      enable_scroll_switching: true
      # Astur 내부 이름({name}: m123-w2 같은 값) 대신 화면용 번호를 표시
      populated_label: "{display_name}"
      active_populated_label: "{display_name}"
      active_empty_label: "{display_name}"
      # 빈 워크스페이스는 숫자 없이 작은 점으로 (styles.css에서 점 모양 처리)
      empty_label: " "

  media:
    # 누르면 앨범 아트 + 재생 컨트롤 팝업
    type: "yasb.media.MediaWidget"
    options:
      # 앨범 아트를 제목 뒤에 은은하게 깔고, 오른쪽에 이전/재생/다음 버튼
      # "가수 - 제목" 형식, 전체 26글자에서 "…"로 자른다 (오른쪽 클릭: 제목만 표시)
      label: "\uf001  {artist}{s}{title}"
      label_alt: "\uf001  {title}"
      separator: " - "
      hide_empty: true
      max_field_size:
        label: 26
        label_alt: 26
        truncate_whole_label: true
      show_thumbnail: true
      thumbnail_alpha: 90
      thumbnail_padding: 0
      thumbnail_corner_radius: 12
      symmetric_corner_radius: true
      thumbnail_edge_fade: true
      controls_only: false
      controls_left: false
      controls_hide: false
      icons:
        prev_track: "\uf048"
        next_track: "\uf051"
        play: "\uf04b"
        pause: "\uf04c"
      progress_bar:
        enabled: true
        alignment: "bottom"
      scrolling_label:
        enabled: false
      callbacks:
        on_left: "toggle_media_menu"
        on_middle: "toggle_play_pause"
        on_right: "toggle_label"
      media_menu:
        blur: true
        round_corners: true
        round_corners_type: "normal"
        border_color: "#cba6f7"
        alignment: "left"
        direction: "down"
        offset_top: 8
        offset_left: 0
        thumbnail_corner_radius: 12
        thumbnail_size: 120
        max_title_size: 60
        max_artist_size: 30
        max_source_size: 20
        show_source: true
        show_volume_slider: true

  # ---------- 가운데 ----------
  clock:
    # 왼쪽 클릭: 달력 팝업 / 오른쪽 클릭: 날짜 표시 전환
    type: "yasb.clock.ClockWidget"
    options:
      label: "<span>\uf017</span> {%H:%M}"
      label_alt: "<span>\uf073</span> {%Y-%m-%d (%a)}"
      locale: "ko_KR"
      update_interval: 1000
      calendar:
        blur: true
        round_corners: true
        round_corners_type: "normal"
        border_color: "#45475a"
        alignment: "center"
        direction: "down"
        offset_top: 8
        offset_left: 0
        country_code: "KR"
        show_holidays: true
        holiday_color: "#f38ba8"
        show_week_numbers: false
        show_years: true
        extended: true
      callbacks:
        on_left: "toggle_calendar"
        on_middle: "do_nothing"
        on_right: "toggle_label"

  # ---------- 오른쪽 ----------
  weather:
    # 처음 누르면 도시 검색 창이 뜬다. 이후 누르면 7일 예보 카드.
    type: "yasb.open_meteo.OpenMeteoWidget"
    options:
      label: "<span>{icon}</span> {temp}"
      label_alt: "{location} {min_temp} / {max_temp}"
      tooltip: true
      update_interval: 600
      hide_decimal: true
      units: "metric"
      forecast_days: 7
      weather_card:
        blur: true
        round_corners: true
        round_corners_type: "normal"
        border_color: "#cba6f7"
        alignment: "right"
        direction: "down"
        offset_top: 8
        offset_left: 0
        icon_size: 56
        # 요일 카드를 누르면 그날의 시간별 그래프 (기온 / 비 / 눈 전환 버튼)
        show_hourly_forecast: true
        time_format: "24h"
        hourly_point_spacing: 64
        hourly_icon_size: 28
        icon_smoothing: true
        temp_line_width: 2
        current_line_color: "#cba6f7"
        current_line_width: 1
        current_line_style: "dot"
        hourly_gradient:
          enabled: true
          # 그래프 아래 채우기: 은은한 남색에서 배경색(#181825)으로 자연스럽게 사라지게
          top_color: "#3e4a75"
          bottom_color: "#181825"
        hourly_forecast_buttons:
          enabled: true
          default_view: "temperature"
        weather_animation:
          enabled: true
          snow_overrides_rain: true
          temp_line_animation_style: "both"
          rain_effect_intensity: 0.6
          snow_effect_intensity: 0.8
          scale_with_chance: true
      callbacks:
        on_left: "toggle_card"
        on_middle: "do_nothing"
        on_right: "toggle_label"

  traffic:
    # 왼쪽 클릭: 네트워크 상세 팝업
    type: "yasb.traffic.TrafficWidget"
    options:
      label: "<span>\ueab4</span>{download_speed} <span>\ueab7</span>{upload_speed}"
      label_alt: "다운 {download_speed} | 업 {upload_speed}"
      update_interval: 1000
      hide_decimal: true
      # 숫자 길이가 바뀌어도 폭이 고정되도록 항상 9칸으로 맞춤
      max_label_length: 9
      max_label_length_align: "right"
      menu:
        blur: true
        round_corners: true
        round_corners_type: "normal"
        border_color: "#cba6f7"
        alignment: "right"
        direction: "down"
        offset_top: 8
        offset_left: 0
        show_interface_name: true
        show_internet_info: true
      callbacks:
        on_left: "toggle_menu"
        on_right: "toggle_label"


  gpu:
    # 왼쪽 클릭: 온도/VRAM 표시 / 오른쪽 클릭: 사용률 그래프 팝업
    # {...:>3} = 항상 3칸 폭으로 오른쪽 정렬 (숫자가 바뀌어도 꿈틀거리지 않게)
    type: "yasb.gpu.GpuWidget"
    options:
      label: "<span>\uf2db</span>{info[utilization]:>3}%"
      label_alt: "<span>\uf2db</span>{info[temp]:>3}°C {info[mem_used]}/{info[mem_total]}"
      update_interval: 2000
      hide_decimal: true
      callbacks:
        on_left: "toggle_label"
        on_right: "toggle_menu"
      menu:
        enabled: true
        show_graph: true
        show_graph_grid: true
        graph_history_size: 60

  cpu:
    type: "yasb.cpu.CpuWidget"
    options:
      label: "<span>\uf4bc</span>{info[percent][total]:>3}%"
      label_alt: "<span>\uf4bc</span>{info[freq][current]:>5} MHz"
      update_interval: 2000
      hide_decimal: true
      callbacks:
        on_left: "toggle_label"
        on_right: "toggle_menu"
      menu:
        enabled: true
        show_graph: true
        show_graph_grid: true
        graph_history_size: 60

  memory:
    # 이 위젯은 칸 맞춤 문법이 안 먹어서 styles.css의 최소 폭으로 고정한다
    type: "yasb.memory.MemoryWidget"
    options:
      label: "<span>\udb80\udf5b</span>{virtual_mem_percent}%"
      label_alt: "<span>\udb80\udf5b</span>{virtual_mem_free} 남음"
      update_interval: 3000
      hide_decimal: true
      callbacks:
        on_left: "toggle_label"
        on_right: "toggle_menu"
      menu:
        enabled: true
        show_graph: true
        show_graph_grid: true
        graph_history_size: 60

  volume:
    # 왼쪽 클릭: 앱별 볼륨 팝업 / 오른쪽 클릭: 음소거 / 휠: 볼륨 조절
    type: "yasb.volume.VolumeWidget"
    options:
      label: "<span>{icon}</span> {level}"
      label_alt: "{level}"
      icons:
        "muted": "\ueee8"
        "10": "\uf026"
        "30": "\uf027"
        "60": "\uf027"
        "100": "\uf028"
      audio_menu:
        blur: true
        round_corners: true
        round_corners_type: "normal"
        border_color: "#cba6f7"
        alignment: "right"
        direction: "down"
        offset_top: 8
        offset_left: 0
        # 아래쪽에 앱별 볼륨 (Discord, 브라우저, 게임 등)
        show_apps: true
        show_app_labels: true
        show_app_icons: true
        show_apps_expanded: false
      callbacks:
        on_left: "toggle_volume_menu"
        on_right: "toggle_mute"

  systray:
    # 숨겨진 작업 표시줄 대신 트레이 아이콘 (Voicemeeter, Discord 등)
    type: "yasb.systray.SystrayWidget"
    options:
      class_name: "systray"
      label_collapsed: "\uf078"
      label_expanded: "\uf077"
      label_position: "left"
      icon_size: 16
      pin_click_modifier: "alt"
      show_unpinned: false
      show_unpinned_button: true
      show_in_popup: true
      icons_per_row: 6
      popup:
        blur: true
        round_corners: true
        round_corners_type: "normal"
        border_color: "#cba6f7"
        alignment: "right"
        direction: "down"
        offset_top: 8
        offset_left: 0

  power_menu:
    type: "yasb.power_menu.PowerMenuWidget"
    options:
      # wlogout(Hyprland 전원 메뉴) 스타일: 큰 정사각형 버튼 6개를 한 줄로
      label: "\uf011"
      uptime: true
      show_user: false            # true면 이름/이메일이 화면에 크게 나온다 (방송 중 노출 주의)
      blur: false
      blur_background: true
      animation_duration: 200
      button_row: 6
      menu_style: "fullscreen"
      buttons:
        lock: ["\uf023", "잠금"]
        sleep: ["\uf186", "절전"]
        signout: ["\uf08b", "로그아웃"]
        restart: ["\uf01e", "다시 시작"]
        shutdown: ["\uf011", "종료"]
        cancel: ["\uf00d", "취소"]
```

------------------------------------------------------------------------

## 18. 부록 B: YASB `styles.css`

5.4단계에서 `%USERPROFILE%\.config\yasb\styles.css` 에 통째로 붙여넣는다.

```css
/* ============================================================
   WinHyprland - YASB 스타일 (Catppuccin Mocha, "떠 있는 섬" 스타일)
   위치: C:\Users\<사용자>\.config\yasb\styles.css
   저장하면 바로 다시 불러온다 (watch_stylesheet).

   색상표 (Catppuccin Mocha)
   crust #11111b  mantle #181825  base #1e1e2e
   surface0 #313244  surface1 #45475a  overlay0 #6c7086
   text #cdd6f4  subtext0 #a6adc8
   mauve #cba6f7  lavender #b4befe  blue #89b4fa  sapphire #74c7ec
   teal #94e2d5  green #a6e3a1  yellow #f9e2af  peach #fab387
   red #f38ba8  pink #f5c2e7
   ============================================================ */

/* ---------- 기본 글꼴과 색 ---------- */
* {
    font-family: 'JetBrainsMono NFP', 'Malgun Gothic';
    font-size: 13px;
    color: #cdd6f4;
}

/* ---------- 바 자체는 투명: 섬만 떠 있게 ---------- */
.yasb-bar {
    background-color: transparent;
    padding: 0;
    margin: 0;
}

/* ---------- 구역(왼쪽/가운데/오른쪽)은 투명 ---------- */
/* YASB는 구역 상자를 화면 폭의 1/3씩 꽉 채워 그리므로,
   상자에 배경을 주면 거대한 띠가 된다. 대신 위젯마다 알약을 만든다. */
.container-left,
.container-center,
.container-right {
    background-color: transparent;
    border: none;
    padding: 0;
    margin: 0;
}

/* ---------- 위젯 하나하나가 떠 있는 알약 ---------- */
.widget {
    background-color: rgba(17, 17, 27, 0.62);
    border: 1px solid rgba(203, 166, 247, 0.30);
    border-radius: 13px;
    padding: 0 8px;
    margin: 0 3px;
}
.widget .widget-container {
    background-color: transparent;
    border: none;
    padding: 0 2px;
}
.widget:hover {
    background-color: rgba(30, 30, 46, 0.80);
    border: 1px solid rgba(203, 166, 247, 0.75);
}
.widget .label {
    padding: 0 2px;
    font-weight: 600;
}
.widget .label.alt {
    color: #f9e2af;
}
.icon {
    font-size: 15px;
    padding: 0 4px 0 2px;
}

/* ---------- 로고 ---------- */
.logo-widget .widget-container .label {
    color: #89b4fa;
    font-size: 17px;
    padding: 0 4px;
}
.logo-widget .widget-container:hover .label {
    color: #cba6f7;
}

/* ---------- 워크스페이스 (현재 것은 길쭉한 보라 알약) ---------- */
.glazewm-workspaces {
    margin: 0;
    padding: 0 2px;
}
.glazewm-workspaces .ws-btn {
    font-size: 12px;
    font-weight: 700;
    border: none;
    border-radius: 9px;
    margin: 0 2px;
    padding: 0;
    min-width: 18px;
    max-height: 18px;
    color: #6c7086;
    background-color: transparent;
}
/* 빈 워크스페이스 = 작은 점 */
.glazewm-workspaces .ws-btn.empty {
    min-width: 8px;
    max-width: 8px;
    min-height: 8px;
    max-height: 8px;
    border-radius: 4px;
    margin: 0 3px;
    font-size: 1px;
    color: transparent;
    background-color: #45475a;
}
.glazewm-workspaces .ws-btn.populated {
    color: #cdd6f4;
    background-color: rgba(69, 71, 90, 0.28);
}
.glazewm-workspaces .ws-btn.empty:hover {
    background-color: #b4befe;
}
.glazewm-workspaces .ws-btn.populated:hover {
    color: #11111b;
    background-color: #b4befe;
}
.glazewm-workspaces .ws-btn.active_populated,
.glazewm-workspaces .ws-btn.active_empty {
    color: #11111b;
    background-color: #45475a;
    min-width: 28px;
}
/* focused_* 는 반드시 active_* 보다 아래에 있어야 한다 */
.glazewm-workspaces .ws-btn.focused_populated,
.glazewm-workspaces .ws-btn.focused_empty {
    color: #11111b;
    background-color: qlineargradient(x1:0, y1:0, x2:1, y2:0, stop:0 #cba6f7, stop:1 #89b4fa);
    min-width: 36px;
}
.glazewm-workspaces .offline-status {
    color: #f38ba8;
    font-size: 12px;
}

/* ---------- 위젯별 아이콘 색 ---------- */
.clock-widget .icon,
.clock-widget .label { color: #b4befe; font-weight: 700; }
.open-meteo-widget .icon { color: #fab387; }
.traffic-widget .label { color: #94e2d5; }
.gpu-widget .icon { color: #a6e3a1; }
.cpu-widget .icon { color: #89b4fa; }
.memory-widget .icon { color: #f9e2af; }
.volume-widget .icon { color: #cba6f7; }
.volume-widget .icon.muted { color: #6c7086; }
.power-menu-widget .label,
.power-menu-widget .icon { color: #f38ba8; font-size: 15px; }

/* 사용률이 높을 때 경고 색 */
.cpu-widget .widget-container .label.status-high,
.gpu-widget .label.status-high,
.memory-widget .widget-container .label.status-high { color: #fab387; }
.cpu-widget .widget-container .label.status-critical,
.gpu-widget .label.status-critical,
.memory-widget .widget-container .label.status-critical { color: #f38ba8; }

/* ---------- 시스템 트레이 ---------- */
.systray .unpinned-visibility-btn {
    border: none;
    border-radius: 8px;
    padding: 0 4px;
    color: #a6adc8;
    background-color: transparent;
}
.systray .unpinned-visibility-btn:hover,
.systray .unpinned-visibility-btn:checked {
    color: #11111b;
    background-color: #cba6f7;
}
.systray .button {
    border-radius: 6px;
    padding: 0 2px;
}
.systray .button:hover {
    background-color: #45475a;
}
.systray-popup {
    background-color: rgba(30, 30, 46, 0.28);
    border-radius: 12px;
    padding: 6px;
}
.systray-popup .button:hover {
    background-color: #45475a;
}

/* ============================================================
   팝업 공통 (달력, 플레이어, 볼륨, 그래프, 네트워크, 날씨)
   ============================================================ */
.cpu-popup,
.gpu-popup,
.memory-popup {
    background-color: rgba(30, 30, 46, 0.28);
    border-radius: 14px;
    padding: 10px;
}

/* ---------- CPU / GPU / RAM 그래프 팝업 ---------- */
.cpu-popup .header .text,
.gpu-popup .header .text,
.memory-popup .header .text {
    font-size: 14px;
    font-weight: 700;
    color: #cba6f7;
}
.cpu-popup .stats .stat-label,
.gpu-popup .stats .stat-label,
.memory-popup .stats .stat-label {
    color: #a6adc8;
    font-size: 11px;
}
.cpu-popup .stats .stat-value,
.gpu-popup .stats .stat-value,
.memory-popup .stats .stat-value {
    color: #cdd6f4;
    font-size: 14px;
    font-weight: 700;
}
.cpu-popup .stats .stat-item,
.gpu-popup .stats .stat-item,
.memory-popup .stats .stat-item {
    background-color: rgba(69, 71, 90, 0.28);
    border-radius: 8px;
    padding: 6px;
}

/* ---------- 툴팁 ---------- */
.tooltip {
    background-color: rgba(30, 30, 46, 0.80);
    border: 1px solid #45475a;
    border-radius: 8px;
    color: #cdd6f4;
    padding: 6px 10px;
    font-size: 12px;
}

/* ---------- 오른쪽 클릭 메뉴 ---------- */
.context-menu {
    background-color: rgba(30, 30, 46, 0.80);
    border: 1px solid #45475a;
    border-radius: 8px;
    padding: 4px;
}
.context-menu::item {
    padding: 6px 12px;
    border-radius: 6px;
    color: #cdd6f4;
}
.context-menu::item:selected {
    background-color: rgba(69, 71, 90, 0.28);
    color: #cba6f7;
}

/* ============================================================
   숫자 위젯 폭 고정 (꿈틀거림 방지)
   - 고정폭 글꼴(JetBrainsMono NF)을 써서 숫자/공백 한 칸 폭을 같게
   - config.yaml에서 칸 수를 맞추고, 여기서 최소 폭과 오른쪽 정렬로 한 번 더 고정
   ============================================================ */
.cpu-widget .label,
.gpu-widget .label,
.memory-widget .label,
.traffic-widget .label {
    font-family: 'JetBrainsMono NF';
    qproperty-alignment: 'AlignVCenter | AlignRight';
}
.cpu-widget .label { min-width: 38px; }
.gpu-widget .label { min-width: 38px; }
.memory-widget .label { min-width: 38px; }
.traffic-widget .label { min-width: 74px; }
/* 다른 정보로 전환했을 때(오른쪽 클릭)는 폭 고정 해제 */
.cpu-widget .label.alt,
.gpu-widget .label.alt,
.memory-widget .label.alt,
.traffic-widget .label.alt { min-width: 0; }

/* ============================================================
   바의 미디어 위젯 (앨범 아트 배경 + 진행 바 + 버튼)
   ============================================================ */
/* 앨범 아트와 진행 바가 알약의 둥근 테두리 밖으로 튀어나오지 않도록
   알약 안쪽에 여백을 두고 그 안에 그린다 */
.media-widget {
    padding: 3px 4px 3px 4px;
}
.media-widget .widget-container {
    padding: 0;
    border-radius: 10px;
}
.media-widget .label,
.media-widget .label.alt {
    color: #cdd6f4;
    font-weight: 700;
    padding: 0 8px 0 10px;
}
.media-widget .label.alt {
    color: #a6adc8;
    font-weight: 500;
}
.media-widget .btn {
    color: #cdd6f4;
    background-color: transparent;
    border: none;
    padding: 0 6px;
    font-size: 12px;
}
.media-widget .btn:hover {
    color: #94e2d5;
}
.media-widget .btn.play {
    color: #94e2d5;
    font-size: 14px;
}
.media-widget .btn.disabled,
.media-widget .btn.disabled:hover {
    color: #45475a;
}
.media-widget .progress-bar {
    max-height: 2px;
    background-color: transparent;
    border: none;
    margin: 0 12px 1px 12px;
}
.media-widget .progress-bar::chunk {
    background-color: #94e2d5;
    border-radius: 1px;
}

/* ============================================================
   전원 메뉴 (wlogout 스타일, 전체 화면)
   ============================================================ */
.power-menu-overlay {
    background-color: rgba(17, 17, 27, 0.55);
}
.power-menu-overlay .uptime {
    font-family: 'JetBrainsMono NF';
    font-size: 15px;
    color: #a6adc8;
    padding: 0 0 60px 0;
}
.power-menu-popup {
    background-color: transparent;
    padding: 0;
}
.power-menu-popup .buttons {
    background-color: transparent;
}
.power-menu-popup .button {
    background-color: rgba(30, 30, 46, 0.28);
    border: 2px solid #313244;
    border-radius: 24px;
    min-width: 150px;
    max-width: 150px;
    min-height: 150px;
    max-height: 150px;
    margin: 10px;
    padding: 0;
}
.power-menu-popup .button .icon {
    font-family: 'JetBrainsMono NFP';
    font-size: 52px;
    color: #cdd6f4;
    padding: 18px 0 0 0;
}
.power-menu-popup .button .label {
    font-family: 'Malgun Gothic';
    font-size: 15px;
    font-weight: 700;
    color: #a6adc8;
    padding: 0 0 18px 0;
}
.power-menu-popup .button.hover {
    background-color: rgba(69, 71, 90, 0.55);
    border: 2px solid #cba6f7;
}
.power-menu-popup .button.hover .label {
    color: #cdd6f4;
}
/* 버튼마다 마우스를 올렸을 때 아이콘 색 */
.power-menu-popup .button.lock.hover .icon     { color: #89b4fa; }
.power-menu-popup .button.sleep.hover .icon    { color: #b4befe; }
.power-menu-popup .button.signout.hover .icon  { color: #f9e2af; }
.power-menu-popup .button.restart.hover .icon  { color: #fab387; }
.power-menu-popup .button.shutdown.hover .icon { color: #f38ba8; }
.power-menu-popup .button.cancel.hover .icon   { color: #a6e3a1; }
.power-menu-popup .button.shutdown.hover { border: 2px solid #f38ba8; }
.power-menu-popup .button.restart.hover  { border: 2px solid #fab387; }

/* ============================================================
   볼륨 팝업
   ============================================================ */
.audio-menu {
    background-color: rgba(30, 30, 46, 0.28);
    border-radius: 14px;
    padding: 12px;
    min-width: 340px;
    max-width: 340px;
}
.audio-menu,
.audio-menu * {
    font-family: 'Segoe UI', 'Malgun Gothic';
}
/* 전체 볼륨 슬라이더: 굵고 둥글게 */
.audio-menu .system-volume-container {
    background-color: rgba(69, 71, 90, 0.28);
    border-radius: 10px;
    padding: 10px 12px;
    margin: 0 0 8px 0;
}
.audio-menu .system-volume-container .volume-slider {
    border: none;
    min-height: 20px;
}
.audio-menu .system-volume-container .volume-slider::groove {
    background: #45475a;
    height: 6px;
    border-radius: 3px;
}
.audio-menu .system-volume-container .volume-slider::sub-page {
    background: qlineargradient(x1:0, y1:0, x2:1, y2:0, stop:0 #cba6f7, stop:1 #89b4fa);
    border-radius: 3px;
}
.audio-menu .system-volume-container .volume-slider::handle {
    background: #cdd6f4;
    width: 16px;
    height: 16px;
    margin: -5px 0;
    border-radius: 8px;
}
/* 출력 장치 목록: 작고 촘촘하게, 선택된 장치만 강조 */
.audio-menu .audio-container .device {
    background-color: transparent;
    border: none;
    border-radius: 8px;
    padding: 5px 10px;
    margin: 1px 0;
    font-size: 12px;
    color: #a6adc8;
    text-align: left;
}
.audio-menu .audio-container .device:hover {
    background-color: rgba(69, 71, 90, 0.6);
    color: #cdd6f4;
}
.audio-menu .audio-container .device.selected {
    background-color: rgba(203, 166, 247, 0.18);
    border-left: 3px solid #cba6f7;
    color: #cdd6f4;
    font-weight: 700;
}
/* 앱별 볼륨 펼치기 버튼 */
.audio-menu .toggle-apps {
    background-color: transparent;
    border: none;
    border-radius: 6px;
    min-height: 24px;
    min-width: 24px;
    color: #a6adc8;
    font-family: 'JetBrainsMono NFP';
}
.audio-menu .toggle-apps:hover,
.audio-menu .toggle-apps.expanded {
    background-color: rgba(69, 71, 90, 0.28);
    color: #cba6f7;
}
/* 앱별 볼륨 */
.audio-menu .apps-container {
    background-color: rgba(69, 71, 90, 0.28);
    border-radius: 10px;
    padding: 8px;
    margin-top: 8px;
}
.audio-menu .apps-container .app-volume {
    border-radius: 8px;
    padding: 2px 4px;
}
.audio-menu .apps-container .app-volume:hover {
    background-color: rgba(69, 71, 90, 0.6);
}
.audio-menu .apps-container .app-volume .app-label {
    font-size: 11px;
    color: #a6adc8;
}
.audio-menu .apps-container .app-volume .app-icon-container {
    min-width: 32px;
    min-height: 32px;
    max-width: 32px;
    max-height: 32px;
    border-radius: 8px;
    margin-right: 6px;
}
.audio-menu .apps-container .app-volume .app-icon-container:hover {
    background-color: #45475a;
}
.audio-menu .apps-container .app-volume .app-slider::groove {
    background: #45475a;
    height: 4px;
    border-radius: 2px;
}
.audio-menu .apps-container .app-volume .app-slider::sub-page {
    background: #89b4fa;
    border-radius: 2px;
}
.audio-menu .apps-container .app-volume .app-slider::handle {
    background: #cdd6f4;
    width: 12px;
    height: 12px;
    margin: -4px 0;
    border-radius: 6px;
}

/* ============================================================
   네트워크 팝업
   ============================================================ */
.traffic-menu {
    background-color: rgba(30, 30, 46, 0.28);
    border-radius: 14px;
    min-width: 300px;
    max-width: 300px;
    padding: 0 0 8px 0;
}
.traffic-menu,
.traffic-menu * {
    font-family: 'Segoe UI', 'Malgun Gothic';
}
.traffic-menu .header {
    background-color: transparent;
    border-bottom: 1px solid #313244;
}
.traffic-menu .header .title {
    padding: 10px 12px;
    font-size: 15px;
    font-weight: 700;
    color: #cba6f7;
}
.traffic-menu .header .reset-button {
    background-color: rgba(69, 71, 90, 0.28);
    border: none;
    border-radius: 8px;
    padding: 4px 10px;
    margin-right: 10px;
    font-size: 11px;
    font-weight: 600;
    color: #a6adc8;
}
.traffic-menu .header .reset-button:hover,
.traffic-menu .reset-button:hover {
    background-color: #45475a;
    color: #cdd6f4;
}
.traffic-menu .reset-button:pressed {
    background-color: #cba6f7;
    color: #11111b;
}
/* 현재 속도: 큰 숫자 두 개를 카드로 */
.traffic-menu .download-speed,
.traffic-menu .upload-speed {
    background-color: rgba(69, 71, 90, 0.28);
    border: none;
    border-radius: 12px;
    padding: 10px 6px 8px 6px;
    margin: 12px 6px 4px 6px;
}
.traffic-menu .download-speed { margin-left: 12px; }
.traffic-menu .upload-speed { margin-right: 12px; }
.traffic-menu .speed-separator {
    max-width: 0;
    background-color: transparent;
}
.traffic-menu .download-speed-value,
.traffic-menu .upload-speed-value {
    font-family: 'JetBrainsMono NF';
    font-size: 24px;
    font-weight: 800;
}
.traffic-menu .download-speed-value { color: #94e2d5; }
.traffic-menu .upload-speed-value { color: #f5c2e7; }
.traffic-menu .download-speed-unit,
.traffic-menu .upload-speed-unit {
    font-size: 11px;
    font-weight: 600;
    color: #a6adc8;
    padding-top: 2px;
}
.traffic-menu .download-speed-placeholder,
.traffic-menu .upload-speed-placeholder {
    font-size: 11px;
    color: #6c7086;
    padding: 0 0 2px 0;
}
/* 누적 사용량 구역 */
.traffic-menu .section {
    background-color: transparent;
}
.traffic-menu .session-section,
.traffic-menu .today-section,
.traffic-menu .alltime-section {
    background-color: transparent;
    border-bottom: 1px solid #313244;
    margin: 6px 12px 0 12px;
    padding: 0 2px 8px 2px;
}
.traffic-menu .section-title {
    font-size: 12px;
    font-weight: 700;
    color: #b4befe;
    margin-bottom: 4px;
}
.traffic-menu .data-text {
    font-size: 12px;
    color: #a6adc8;
    padding: 1px 0;
}
.traffic-menu .data-value {
    font-family: 'JetBrainsMono NF';
    font-size: 12px;
    color: #cdd6f4;
    padding: 1px 0;
}
.traffic-menu .interface-info {
    font-size: 11px;
    color: #6c7086;
    padding: 8px 12px 0 12px;
}
.traffic-menu .internet-info {
    font-size: 11px;
    font-weight: 700;
    padding: 2px 12px 0 12px;
}
.traffic-menu .internet-info.checking { color: #f9e2af; }
.traffic-menu .internet-info.connected { color: #a6e3a1; }
.traffic-menu .internet-info.disconnected { color: #f38ba8; }

/* ============================================================
   미디어 플레이어 팝업
   ============================================================ */
.media-menu {
    background-color: rgba(30, 30, 46, 0.28);
    border-radius: 16px;
    padding: 14px;
    min-width: 420px;
    max-width: 420px;
}
.media-menu,
.media-menu * {
    font-family: 'Segoe UI', 'Malgun Gothic';
}
.media-menu .thumbnail {
    margin: 0 14px 0 0;
}
.media-menu .title {
    font-size: 15px;
    font-weight: 700;
    color: #cdd6f4;
    padding: 2px 0 0 0;
}
.media-menu .artist {
    font-size: 12px;
    color: #a6adc8;
    padding: 2px 0 6px 0;
}
.media-menu .source {
    font-size: 10px;
    font-weight: 600;
    color: #6c7086;
    background-color: rgba(69, 71, 90, 0.28);
    border-radius: 6px;
    padding: 2px 8px;
    margin-left: 6px;
}
.media-menu .source.youtube,
.media-menu .source.youtube-music { color: #f38ba8; }
.media-menu .source.spotify { color: #a6e3a1; }
.media-menu .source.chrome,
.media-menu .source.edge { color: #89b4fa; }

/* 재생 버튼: 동그란 버튼, 가운데 재생 버튼만 크고 보라색 */
.media-menu .btn {
    font-family: 'Segoe Fluent Icons';
    font-size: 14px;
    color: #cdd6f4;
    background-color: transparent;
    border: none;
    border-radius: 18px;
    min-width: 36px;
    max-width: 36px;
    min-height: 36px;
    max-height: 36px;
    margin: 0 2px;
    padding: 0;
}
.media-menu .btn:hover {
    background-color: #45475a;
}
.media-menu .btn.play {
    font-size: 16px;
    color: #11111b;
    background-color: #cba6f7;
    border-radius: 22px;
    min-width: 44px;
    max-width: 44px;
    min-height: 44px;
    max-height: 44px;
}
.media-menu .btn.play:hover {
    background-color: #b4befe;
}
.media-menu .btn.disabled,
.media-menu .btn.disabled:hover {
    color: #45475a;
    background-color: transparent;
}

/* 진행 바와 시간 */
.media-menu .media-timeline-container {
    margin: 12px 0 0 0;
}
.media-menu .playback-time {
    font-family: 'JetBrainsMono NF';
    font-size: 11px;
    color: #a6adc8;
}
.media-menu .progress-slider {
    min-height: 16px;
}
.media-menu .progress-slider::groove {
    background: #45475a;
    height: 4px;
    border-radius: 2px;
}
.media-menu .progress-slider::groove:hover {
    height: 6px;
    border-radius: 3px;
}
.media-menu .progress-slider::sub-page {
    background: qlineargradient(x1:0, y1:0, x2:1, y2:0, stop:0 #cba6f7, stop:1 #89b4fa);
    border-radius: 2px;
}
.media-menu .progress-slider::handle {
    background: #cdd6f4;
    width: 12px;
    height: 12px;
    margin: -4px 0;
    border-radius: 6px;
}
.media-menu .progress-slider::handle:hover {
    background: #ffffff;
}

/* 앱 볼륨 (오른쪽 세로 슬라이더) */
.media-menu .app-volume-container {
    margin-left: 10px;
}
.media-menu .app-volume-container .volume-slider::groove {
    background: #45475a;
    width: 4px;
    border-radius: 2px;
}
.media-menu .app-volume-container .volume-slider::add-page {
    background: #89b4fa;
    border-radius: 2px;
}
.media-menu .app-volume-container .volume-slider::sub-page {
    background: #45475a;
    border-radius: 2px;
}
.media-menu .app-volume-container .volume-slider::handle {
    background: #cdd6f4;
    width: 12px;
    height: 12px;
    margin: 0 -4px;
    border-radius: 6px;
}
.media-menu .app-volume-container .mute-button,
.media-menu .app-volume-container .unmute-button {
    font-family: 'Segoe Fluent Icons';
    font-size: 13px;
    background-color: transparent;
    border: none;
    color: #a6adc8;
}
.media-menu .no-media {
    color: #6c7086;
    font-size: 13px;
    padding: 20px;
}

/* ============================================================
   날씨 카드
   ============================================================ */
.open-meteo-card {
    background-color: rgba(30, 30, 46, 0.28);
    border-radius: 16px;
    padding: 14px;
}
.open-meteo-card,
.open-meteo-card * {
    font-family: 'Segoe UI', 'Malgun Gothic';
}
/* 맨 위: 도시와 현재 기온 */
.open-meteo-card-today .label {
    font-size: 12px;
    color: #a6adc8;
}
.open-meteo-card-today .label.location {
    font-size: 22px;
    font-weight: 800;
    color: #cdd6f4;
    padding-bottom: 2px;
}
.open-meteo-card-today .label.sunrisesunset {
    font-family: 'JetBrainsMono NF';
    font-size: 12px;
    color: #f9e2af;
}
.open-meteo-card-today .label.sunrisesunset-icon {
    font-family: 'JetBrainsMono NFP';
    font-size: 14px;
    color: #fab387;
}
/* 요일 카드 */
.open-meteo-card-day {
    background-color: rgba(69, 71, 90, 0.28);
    border: 1px solid transparent;
    border-radius: 12px;
    padding: 6px 2px;
    margin: 0 2px;
    min-width: 76px;
}
.open-meteo-card-day:hover {
    background-color: #45475a;
}
.open-meteo-card-day.active {
    background-color: rgba(203, 166, 247, 0.18);
    border: 1px solid #cba6f7;
}
.open-meteo-card-day .day-name {
    font-size: 12px;
    font-weight: 700;
    color: #cdd6f4;
}
.open-meteo-card-day .day-temp-max {
    font-family: 'JetBrainsMono NF';
    font-size: 15px;
    font-weight: 800;
    color: #fab387;
}
.open-meteo-card-day .day-temp-min {
    font-family: 'JetBrainsMono NF';
    font-size: 12px;
    color: #89b4fa;
}
/* 시간별 그래프 */
.open-meteo-card .hourly-container {
    background-color: rgba(17, 17, 27, 0.18);
    border: 1px solid #313244;
    border-radius: 12px;
    margin-top: 10px;
    min-height: 150px;
}
.open-meteo-card .hourly-data {
    font-family: 'JetBrainsMono NF';
    font-size: 11px;
    color: #a6adc8;
    background-color: transparent;
}
.open-meteo-card .hourly-data.temperature { color: #fab387; }
.open-meteo-card .hourly-data.rain { color: #89b4fa; }
.open-meteo-card .hourly-data.snow { color: #cdd6f4; }
/* 비/눈 구간: color = 빗방울·눈송이, background-color = 그 구간을 칠하는 색
   구간 칠하기는 완전히 투명하게: 경계선(사각형)이 보이지 않고 빗방울만 내린다 */
.open-meteo-card .hourly-data .hourly-rain-animation {
    color: rgba(137, 180, 250, 0.40);
    background-color: transparent;
}
.open-meteo-card .hourly-data .hourly-snow-animation {
    color: rgba(205, 214, 244, 0.70);
    background-color: transparent;
}
/* 기온 / 비 / 눈 전환 버튼 (카드 왼쪽 위): 작고 은은하게 */
.open-meteo-card .hourly-data-buttons {
    margin: 4px 0 0 4px;
}
.open-meteo-card .hourly-data-button {
    font-family: 'JetBrainsMono NFP';
    font-size: 13px;
    color: #6c7086;
    background-color: transparent;
    border: none;
    border-radius: 7px;
    min-width: 24px;
    max-width: 24px;
    min-height: 22px;
    max-height: 22px;
    margin-bottom: 2px;
}
.open-meteo-card .hourly-data-button:hover {
    color: #cdd6f4;
    background-color: rgba(69, 71, 90, 0.28);
}
.open-meteo-card .hourly-data-button.active {
    color: #cba6f7;
    background-color: rgba(203, 166, 247, 0.15);
}
/* 도시 검색 화면 */
.open-meteo-card .search-head {
    font-size: 15px;
    font-weight: 700;
    color: #cba6f7;
}
.open-meteo-card .search-description {
    font-size: 12px;
    color: #a6adc8;
}
.open-meteo-card .search-input {
    background-color: rgba(69, 71, 90, 0.28);
    border: 1px solid #45475a;
    border-radius: 8px;
    padding: 6px 10px;
    color: #cdd6f4;
}
.open-meteo-card .search-input:focus {
    border: 1px solid #cba6f7;
}
.open-meteo-card .search-results {
    background-color: transparent;
    border: none;
    color: #cdd6f4;
}
.open-meteo-card .search-results::item {
    padding: 6px 8px;
    border-radius: 6px;
}
.open-meteo-card .search-results::item:hover {
    background-color: rgba(69, 71, 90, 0.28);
}
.open-meteo-card .no-data-icon {
    font-family: 'JetBrainsMono NFP';
    color: #6c7086;
}
.open-meteo-card .no-data-text {
    color: #6c7086;
}

/* ============================================================
   달력 팝업
   ============================================================ */
.clock-popup.calendar {
    background-color: rgba(30, 30, 46, 0.28);
    border-radius: 16px;
    padding: 12px 14px;
}
.clock-popup.calendar,
.clock-popup.calendar * {
    font-family: 'Segoe UI', 'Malgun Gothic';
}
/* 왼쪽: 오늘 날짜 */
.clock-popup.calendar .day-label {
    font-size: 14px;
    font-weight: 700;
    color: #cba6f7;
    padding-top: 6px;
}
.clock-popup.calendar .month-label {
    font-size: 13px;
    color: #a6adc8;
}
.clock-popup.calendar .year-label {
    font-size: 12px;
    color: #6c7086;
}
.clock-popup.calendar .date-label {
    font-size: 52px;
    font-weight: 800;
    color: #cdd6f4;
    padding: 0 12px;
    qproperty-alignment: AlignCenter;
}
.clock-popup.calendar .day-label,
.clock-popup.calendar .month-label,
.clock-popup.calendar .year-label {
    padding-left: 12px;
    padding-right: 12px;
    qproperty-alignment: AlignCenter;
}
.clock-popup.calendar .holiday-label {
    font-size: 11px;
    color: #f38ba8;
}
/* 가운데: 달력 표 */
.clock-popup.calendar .calendar-table {
    background-color: transparent;
    border: none;
    color: #cdd6f4;
    font-size: 13px;
    outline: none;
    selection-background-color: transparent;
}
/* 이번 달이 아닌 날짜를 흐리게 (Qt가 지원하는 경우에만 적용) */
.clock-popup.calendar .calendar-table:disabled {
    color: #585b70;
}
.clock-popup.calendar .calendar-table::item {
    background-color: transparent;
    border: none;
    border-radius: 9px;
    min-width: 30px;
    min-height: 26px;
}
.clock-popup.calendar .calendar-table::item:hover {
    background-color: rgba(69, 71, 90, 0.28);
}
.clock-popup.calendar .calendar-table::item:selected {
    background-color: #cba6f7;
    color: #11111b;
    font-weight: 800;
    border-radius: 9px;
}
/* 오른쪽: 알람/타이머 버튼과 다가오는 공휴일 */
.clock-popup.calendar .extended-container {
    margin-left: 14px;
    padding-left: 14px;
    border-left: 1px solid #313244;
    min-width: 170px;
}
.clock-popup.calendar .extended-container .button,
.clock-popup.calendar .extended-container .button.alarm.small,
.clock-popup.calendar .extended-container .button.timer.small {
    background-color: rgba(69, 71, 90, 0.28);
    color: #cdd6f4;
    border: none;
    border-radius: 9px;
    padding: 6px 10px;
    margin-bottom: 6px;
    font-size: 12px;
    font-weight: 600;
}
.clock-popup.calendar .extended-container .button:hover,
.clock-popup.calendar .extended-container .button.alarm.small:hover,
.clock-popup.calendar .extended-container .button.timer.small:hover {
    background-color: #cba6f7;
    color: #11111b;
}
.clock-popup.calendar .extended-container .upcoming-events-header {
    font-size: 12px;
    font-weight: 700;
    color: #b4befe;
    padding: 8px 0 4px 2px;
}
.clock-popup.calendar .extended-container .upcoming-events-item {
    font-size: 12px;
    color: #cdd6f4;
    border-radius: 7px;
    padding: 3px 6px;
}
.clock-popup.calendar .extended-container .upcoming-events-item:hover {
    background-color: rgba(69, 71, 90, 0.28);
}

/* 알람/타이머 창 (달력의 Set Alarm / Set Timer 버튼) */
.clock-popup {
    background-color: rgba(30, 30, 46, 0.28);
    border-radius: 16px;
}
.clock-popup .button {
    background-color: rgba(69, 71, 90, 0.28);
    color: #cdd6f4;
    border: none;
    border-radius: 9px;
    padding: 6px 12px;
}
.clock-popup .button:hover {
    background-color: #45475a;
}
.clock-popup .button.save,
.clock-popup .button.start {
    background-color: #cba6f7;
    color: #11111b;
    font-weight: 700;
}
.clock-popup .button.delete,
.clock-popup .button.cancel:hover {
    color: #f38ba8;
}
```

------------------------------------------------------------------------

## 19. 부록 C: `allws.cs` (모든 모니터 함께 전환 도우미)

4.7단계에서 `%APPDATA%\Astur\allws.cs` 로 저장한다.

```csharp
// allws.cs - 모든 모니터의 워크스페이스를 한꺼번에 전환하는 Astur 도우미
//
// 사용법 (Astur의 extra_hotkeys에서 실행):
//   allws.exe 3        모든 모니터를 3번 워크스페이스로
//   allws.exe 3 move   지금 창을 3번으로 보내고, 모든 모니터를 3번으로
//
// 필요한 Astur 설정 (astur.conf):
//   workspace_mode = per_monitor
//   status_bar = yasb          (또는 yasb_enabled = true)  -> ws://127.0.0.1:6123
//   ipc_enabled = true         ("move"를 쓸 때만)          -> \\.\pipe\astur
//
// 빌드 (Windows 기본 포함 .NET Framework 컴파일러, C# 5):
//   csc /nologo /target:winexe /r:System.Web.Extensions.dll /out:allws.exe allws.cs

using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.IO.Pipes;
using System.Net.WebSockets;
using System.Text;
using System.Threading;
using System.Web.Script.Serialization;

class AllWs
{
    const string WsUri = "ws://127.0.0.1:6123";
    const string PipeName = "astur";

    static int Main(string[] args)
    {
        int n;
        if (args.Length < 1 || !int.TryParse(args[0], out n) || n < 1) return 1;
        bool move = args.Length > 1 && args[1].Equals("move", StringComparison.OrdinalIgnoreCase);

        try
        {
            // 1) 창 이동은 Astur IPC로 (지금 포커스된 모니터 기준, 창을 따라감)
            if (move) PipeCommand("move " + n);

            // 2) 모든 모니터를 같은 번호로
            using (var ws = new ClientWebSocket())
            {
                ws.ConnectAsync(new Uri(WsUri), Timeout(2000)).Wait();

                var reply = Ask(ws, "query monitors");
                var monitors = (ArrayList)((Dictionary<string, object>)reply["data"])["monitors"];

                var others = new List<string>();
                string focused = null;
                foreach (Dictionary<string, object> m in monitors)
                {
                    string handle = Convert.ToString(m["handle"]);
                    bool hasFocus = false;
                    foreach (Dictionary<string, object> w in (ArrayList)m["children"])
                    {
                        object f;
                        if (w.TryGetValue("hasFocus", out f) && f is bool && (bool)f) hasFocus = true;
                    }
                    if (hasFocus) focused = handle; else others.Add(handle);
                }

                // 다른 모니터 먼저, 지금 모니터를 마지막에: 포커스가 지금 모니터에 남는다
                if (focused != null) others.Add(focused);
                foreach (var h in others)
                    Ask(ws, "command focus --workspace m" + h + "-w" + n);

                ws.CloseAsync(WebSocketCloseStatus.NormalClosure, "", Timeout(1000)).Wait();
            }
            return 0;
        }
        catch (Exception e)
        {
            try
            {
                File.AppendAllText(
                    Path.Combine(Path.GetTempPath(), "allws.log"),
                    DateTime.Now.ToString("s") + " " + e + Environment.NewLine);
            }
            catch { }
            return 2;
        }
    }

    static CancellationToken Timeout(int ms)
    {
        return new CancellationTokenSource(ms).Token;
    }

    static Dictionary<string, object> Ask(ClientWebSocket ws, string text)
    {
        var bytes = Encoding.UTF8.GetBytes(text);
        ws.SendAsync(new ArraySegment<byte>(bytes), WebSocketMessageType.Text, true, Timeout(2000)).Wait();

        var buffer = new byte[64 * 1024];
        while (true)
        {
            var ms = new MemoryStream();
            WebSocketReceiveResult r;
            do
            {
                r = ws.ReceiveAsync(new ArraySegment<byte>(buffer), Timeout(2000)).Result;
                ms.Write(buffer, 0, r.Count);
            } while (!r.EndOfMessage);

            var json = Encoding.UTF8.GetString(ms.ToArray());
            var obj = new JavaScriptSerializer { MaxJsonLength = int.MaxValue }
                .Deserialize<Dictionary<string, object>>(json);
            object type, msg;
            // 이벤트 메시지는 건너뛰고, 내가 보낸 명령의 응답만 받는다
            if (obj.TryGetValue("messageType", out type) && "client_response".Equals(type)
                && obj.TryGetValue("clientMessage", out msg) && text.Equals(msg))
                return obj;
        }
    }

    static void PipeCommand(string line)
    {
        using (var pipe = new NamedPipeClientStream(".", PipeName, PipeDirection.InOut))
        {
            pipe.Connect(1000);
            var w = new StreamWriter(pipe, new UTF8Encoding(false)) { AutoFlush = true };
            var r = new StreamReader(pipe, Encoding.UTF8);
            w.Write(line + "\n");
            r.ReadLine();
        }
    }
}
```

------------------------------------------------------------------------

## 참고 링크

- Astur: https://github.com/Page011/Astur
- Files: https://files.community/
- Nerd Fonts: https://www.nerdfonts.com/font-downloads
- Catppuccin: https://catppuccin.com/
- Rainmeter: https://www.rainmeter.net/
- AutoHotkey: https://www.autohotkey.com/
- YASB: https://github.com/amnweb/yasb

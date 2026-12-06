# end4 테마 색을 Astur 설정(astur.conf)의 창 테두리·런처 색으로 넣는다. YASB(end4)가 테마가 바뀔 때 부른다.
# 파일 맨 끝의 "# >>> end4 colors" ~ "# <<< end4 colors" 묶음만 바꾸고, 나머지는 건드리지 않는다 (Astur 는 나중 줄을 쓴다).
param([string]$Focused, [string]$Unfocused, [string]$Bg, [string]$Fg, [string]$Muted, [string]$Accent, [string]$AccentFg, [string]$Border)
$paths = @("$env:APPDATA\Astur\astur.conf", "$env:USERPROFILE\.astur\astur.conf")
$conf = $paths | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $conf) { Write-Output "noconf"; exit 0 }
$text = [IO.File]::ReadAllText($conf)
$text = [Text.RegularExpressions.Regex]::Replace($text, "(?s)\r?\n?# >>> end4 colors.*?# <<< end4 colors\r?\n?", "")
$block = @"

# >>> end4 colors (YASB end4 가 테마에 맞춰 자동으로 쓴다. 끄려면 end4 설정 > 테마 > Astur 색 맞추기)
focused_border = $Focused
unfocused_border = $Unfocused
popup_bg = $Bg
popup_fg = $Fg
popup_muted = $Muted
popup_accent = $Accent
popup_accent_fg = $AccentFg
popup_border = $Border
# <<< end4 colors
"@
$text = $text.TrimEnd() + "`r`n" + ($block -replace "`r?`n", "`r`n")
[IO.File]::WriteAllText($conf, $text, (New-Object Text.UTF8Encoding($false)))
Write-Output "ok"

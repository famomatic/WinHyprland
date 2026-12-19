# astur-set.ps1 - astur.conf 의 한 줄(key = value)만 바꾼다. 나머지는 건드리지 않고, 값이 이미 같으면 파일을 쓰지 않는다.
# 사용: powershell -File astur-set.ps1 -Key workspace_mode -Value shared
# 출력: "same" (이미 같음) | "changed" (바꿈) | "added" (없어서 맨 앞 설정 위에 넣음) | "error <메시지>"
param([string]$Key, [string]$Value)
try {
    $path = Join-Path $env:APPDATA "Astur\astur.conf"
    if (-not (Test-Path $path)) { Write-Output "error astur.conf 없음"; exit 1 }
    $enc = New-Object System.Text.UTF8Encoding($false)
    $text = [System.IO.File]::ReadAllText($path, $enc)
    $pattern = '(?m)^(\s*' + [regex]::Escape($Key) + '\s*=\s*)(.*?)(\r?)$'
    $m = [regex]::Match($text, $pattern)
    if ($m.Success) {
        if ($m.Groups[2].Value.Trim() -eq $Value) { Write-Output "same"; exit 0 }
        $re = New-Object System.Text.RegularExpressions.Regex($pattern)
        $val = $Value
        $new = $re.Replace($text, [System.Text.RegularExpressions.MatchEvaluator]{ param($x) $x.Groups[1].Value + $val + $x.Groups[3].Value }, 1)
        [System.IO.File]::WriteAllText($path, $new, $enc)
        Write-Output "changed"
    } else {
        $nl = "`r`n"
        [System.IO.File]::WriteAllText($path, ($Key + " = " + $Value + $nl + $text), $enc)
        Write-Output "added"
    }
} catch { Write-Output ("error " + $_.Exception.Message); exit 1 }

# set-lockscreen.ps1 - Windows 잠금 화면 그림을 바꾼다 (관리자 권한 필요 없음).
#   powershell -NoProfile -ExecutionPolicy Bypass -File set-lockscreen.ps1 "C:\그림\경로.jpg"
# 그림을 %LOCALAPPDATA%\YASB\end4-lockscreen.<확장자> 로 복사한 뒤 WinRT LockScreen.SetImageFileAsync 로 지정한다.
# 확장자가 없는 파일(Windows 배경화면 캐시 TranscodedWallpaper 등)은 .jpg 로 복사한다.
# Windows 설정 > 개인 설정 > 잠금 화면 이 "사진" 이어야 보인다 (Windows 추천(Spotlight) 이면 덮어쓴다).
param([Parameter(Mandatory = $true)][string]$Path)
$ErrorActionPreference = 'Stop'
try {
    if (-not (Test-Path -LiteralPath $Path)) { throw "파일이 없습니다: $Path" }
    $ext = [IO.Path]::GetExtension($Path)
    if ([string]::IsNullOrEmpty($ext)) { $ext = '.jpg' }
    $dir = Join-Path $env:LOCALAPPDATA 'YASB'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    # Windows 는 잠금 화면 그림을 파일 경로로 캐시한다. a/b 두 이름을 번갈아 쓰면 예전에 쓴 이름이 다시 나올 때 옛 그림이 보이므로,
    # 매번 처음 쓰는 이름(시각 + 내용 해시)으로 복사한다. 직전 파일만 남기고 그보다 오래된 것은 지운다.
    # (Get-FileHash 명령은 모듈 경로 문제로 없는 PC 가 있어 .NET 으로 직접 계산한다)
    $sha = [System.Security.Cryptography.SHA1]::Create()
    $fs = [System.IO.File]::OpenRead($Path)
    try { $hash = ([BitConverter]::ToString($sha.ComputeHash($fs)) -replace '-', '').Substring(0, 8).ToLower() } finally { $fs.Dispose(); $sha.Dispose() }
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $target = Join-Path $dir ("end4-lockscreen-$stamp-$hash" + $ext)
    Copy-Item -LiteralPath $Path -Destination $target -Force
    $old = Get-ChildItem -LiteralPath $dir -Filter 'end4-lockscreen*' -File | Where-Object { $_.FullName -ne $target } | Sort-Object CreationTime -Descending

    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
    $asTaskAction = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and -not $_.IsGenericMethod -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncAction' })[0]
    function Await($op, [Type]$type) { $t = $asTaskGeneric.MakeGenericMethod($type).Invoke($null, @($op)); $t.Wait(-1) | Out-Null; $t.Result }
    function AwaitAction($op) { $t = $asTaskAction.Invoke($null, @($op)); $t.Wait(-1) | Out-Null }

    [Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime] | Out-Null
    [Windows.System.UserProfile.LockScreen, Windows.System.UserProfile, ContentType = WindowsRuntime] | Out-Null
    $file = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync($target)) ([Windows.Storage.StorageFile])
    AwaitAction ([Windows.System.UserProfile.LockScreen]::SetImageFileAsync($file))
    # 직전 것 하나는 남기고 나머지는 지운다 (Windows 가 막 지정한 그림을 읽는 동안 지우지 않게)
    foreach ($f in ($old | Select-Object -Skip 1)) { Remove-Item -LiteralPath $f.FullName -ErrorAction SilentlyContinue }
    Write-Output "ok $target"
    exit 0
} catch {
    Write-Output ("error " + $_.Exception.Message)
    exit 1
}

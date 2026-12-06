# Qt 가 못 읽는 그림(webp, avif, heic)을 png 로 바꾼다. Windows 의 그림 코덱(WIC)을 쓴다.
# 사용: convert-image.ps1 <원본> <png 경로>
param([string]$In, [string]$Out)
try {
    Add-Type -AssemblyName PresentationCore
    $uri = New-Object System.Uri($In)
    $dec = [System.Windows.Media.Imaging.BitmapDecoder]::Create($uri, [System.Windows.Media.Imaging.BitmapCreateOptions]::None, [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
    $enc = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add($dec.Frames[0])
    $fs = [System.IO.File]::Create($Out)
    $enc.Save($fs)
    $fs.Close()
    Write-Output "ok"
} catch {
    Write-Output ("error: " + $_.Exception.Message)
}

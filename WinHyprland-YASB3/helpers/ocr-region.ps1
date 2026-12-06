# ocr-region.ps1 - 화면의 한 영역을 찍어 Windows OCR 로 글자를 읽는다 (E4ScreenTranslator 가 쓴다).
#   powershell -NoProfile -ExecutionPolicy Bypass -File ocr-region.ps1 <x> <y> <폭> <높이>   (물리 픽셀)
# 결과: 한 줄 JSON {"ok":true,"text":"...","lang":"ko"} 또는 {"ok":false,"error":"..."}
# Windows 에 깔린 OCR 언어(설정 > 시간 및 언어 > 언어)로 읽는다.
param([int]$X, [int]$Y, [int]$W, [int]$H)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
try {
    Add-Type -TypeDefinition 'using System.Runtime.InteropServices; public static class Dpi { [DllImport("user32.dll")] public static extern bool SetProcessDPIAware(); }'
    [Dpi]::SetProcessDPIAware() | Out-Null
    Add-Type -AssemblyName System.Drawing
    if ($W -lt 4 -or $H -lt 4) { throw "영역이 너무 작습니다" }
    $bmp = New-Object System.Drawing.Bitmap $W, $H
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($X, $Y, 0, 0, $bmp.Size)
    $g.Dispose()
    # 작은 글씨는 키워서 읽어야 잘 읽힌다
    $scale = if ($H -lt 300) { 2 } else { 1 }
    if ($scale -gt 1) {
        $big = New-Object System.Drawing.Bitmap ($W * $scale), ($H * $scale)
        $g2 = [System.Drawing.Graphics]::FromImage($big)
        $g2.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g2.DrawImage($bmp, 0, 0, $W * $scale, $H * $scale)
        $g2.Dispose(); $bmp.Dispose(); $bmp = $big
    }
    $png = Join-Path $env:TEMP 'end4-ocr.png'
    $bmp.Save($png, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()

    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
    function Await($op, [Type]$type) { $t = $asTaskGeneric.MakeGenericMethod($type).Invoke($null, @($op)); $t.Wait(-1) | Out-Null; $t.Result }

    [Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime] | Out-Null
    [Windows.Storage.Streams.IRandomAccessStream, Windows.Storage.Streams, ContentType = WindowsRuntime] | Out-Null
    [Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics.Imaging, ContentType = WindowsRuntime] | Out-Null
    [Windows.Graphics.Imaging.SoftwareBitmap, Windows.Graphics.Imaging, ContentType = WindowsRuntime] | Out-Null
    [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime] | Out-Null
    [Windows.Media.Ocr.OcrResult, Windows.Foundation, ContentType = WindowsRuntime] | Out-Null

    $file = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync($png)) ([Windows.Storage.StorageFile])
    $stream = Await ($file.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
    $decoder = Await ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
    $soft = Await ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
    $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
    if ($null -eq $engine) { throw "Windows OCR 언어가 설치되어 있지 않습니다" }
    $result = Await ($engine.RecognizeAsync($soft)) ([Windows.Media.Ocr.OcrResult])
    $lines = @($result.Lines | ForEach-Object { $_.Text })
    $stream.Dispose()
    $out = @{ ok = $true; text = ($lines -join "`n"); lang = $engine.RecognizerLanguage.LanguageTag }
    Write-Output ($out | ConvertTo-Json -Compress)
} catch {
    Write-Output (@{ ok = $false; error = $_.Exception.Message } | ConvertTo-Json -Compress)
}

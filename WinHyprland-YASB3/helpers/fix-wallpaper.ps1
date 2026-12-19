# 배경화면을 같은 그림으로 한 번 더 지정한다 (IDesktopWallpaper, 모든 모니터).
# 모니터마다 배율이 다를 때 YASB 가 그림을 바꾼 직후 Windows 가 그림을 1/배율 폭 타일로 틀어지게 그리는 일이 있어, 이렇게 다시 지정하면 바로잡힌다.
# 사용: fix-wallpaper.ps1 <그림 경로>   출력: ok 또는 error <메시지>
param([Parameter(Mandatory = $true)][string]$Path)
$ErrorActionPreference = "Stop"
try {
    if (-not (Test-Path -LiteralPath $Path)) { "error 파일이 없어요"; exit 1 }
    if (-not ("DeskWall" -as [type])) {
        Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
[ComImport, Guid("B92B56A9-8B55-4E14-9A89-0199BBB6F93B"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IDeskWall {
    void SetWallpaper([MarshalAs(UnmanagedType.LPWStr)] string monitor, [MarshalAs(UnmanagedType.LPWStr)] string wallpaper);
}
[ComImport, Guid("C2CF3110-460E-4fc1-B9D0-8A1C0C9CC4BD")] class DeskWallClass {}
public static class DeskWall {
    public static void Set(string path) { ((IDeskWall)new DeskWallClass()).SetWallpaper(null, path); }
}
"@
    }
    [DeskWall]::Set($Path)
    "ok"
} catch {
    "error " + $_.Exception.Message
    exit 1
}

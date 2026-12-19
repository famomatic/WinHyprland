# 프리징·검은 화면 원인 추적용 기록기. 3초마다 한 줄씩 %LOCALAPPDATA%\YASB\end4-diag.log 에 남긴다.
# 컴퓨터가 통째로 멈추면 앱 로그는 남지 않으므로, 멈추기 직전 마지막 줄(어느 GPU 를 누가 얼마나 썼는지)이 단서가 된다.
# 줄마다 파일에 바로 쓰고, 2MB 가 넘으면 .old 로 넘긴다. 부하는 거의 없다 (3초에 한 번 카운터 읽기).
$ErrorActionPreference = 'SilentlyContinue'
$dir = Join-Path $env:LOCALAPPDATA 'YASB'
$log = Join-Path $dir 'end4-diag.log'
New-Item -ItemType Directory -Force $dir | Out-Null
$mtx = New-Object System.Threading.Mutex($false, 'WinHyprland.DiagLog')
if (-not $mtx.WaitOne(0)) { exit }
# 어느 어댑터가 어느 GPU 인지 (luid 끝 4글자 -> 이름)
$names = @{}
Get-CimInstance Win32_VideoController | ForEach-Object { $names[$_.Name] = $_.AdapterRAM }
# luid 는 부팅마다 바뀌므로 시작할 때 전용 메모리가 가장 큰 쪽을 RTX(dGPU), 나머지를 iGPU 로 이름 붙인다
$lab = @{}
$mem = (Get-Counter '\GPU Adapter Memory(*)\Dedicated Usage' -MaxSamples 1).CounterSamples | Where-Object { $_.InstanceName -match 'luid_0x[0-9a-fA-F]+_0x([0-9a-fA-F]+)_phys' } | ForEach-Object { [pscustomobject]@{ k = ($Matches[1].Substring([Math]::Max(0, $Matches[1].Length - 4))); v = $_.CookedValue } } | Sort-Object v -Descending
$i = 0; foreach ($m in $mem) { $lab[$m.k] = $(if ($i -eq 0) { 'RTX' } elseif ($i -eq 1) { 'iGPU' } else { 'g' + $i }); $i++ }
function Short($inst) { if ($inst -match 'luid_0x[0-9a-fA-F]+_0x([0-9a-fA-F]+)') { $k = $Matches[1].Substring([Math]::Max(0, $Matches[1].Length - 4)); if ($lab.ContainsKey($k)) { return $lab[$k] } return $k } return '?' }
Add-Content $log ("{0} START pid={1} gpus={2}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $PID, (($names.Keys) -join ' | '))
while ($true) {
    try {
        if ((Get-Item $log).Length -gt 2MB) { Move-Item $log "$log.old" -Force }
        $t = Get-Date -Format 'HH:mm:ss'
        $c = (Get-Counter '\GPU Engine(*engtype_3D)\Utilization Percentage' -MaxSamples 1).CounterSamples | Where-Object { $_.CookedValue -gt 1 }
        $byAd = @{}
        foreach ($s in $c) { $k = Short $s.InstanceName; $byAd[$k] += $s.CookedValue }
        $top = $c | ForEach-Object { if ($_.InstanceName -match 'pid_(\d+)_') { [pscustomobject]@{ pid = [int]$Matches[1]; ad = (Short $_.InstanceName); v = $_.CookedValue } } } |
            Group-Object pid, ad | ForEach-Object { [pscustomobject]@{ n = $_.Group[0].pid; ad = $_.Group[0].ad; v = ($_.Group | Measure-Object v -Sum).Sum } } | Sort-Object v -Descending | Select-Object -First 3
        $topTxt = ($top | ForEach-Object { $p = Get-Process -Id $_.n; "{0}({1})@{2}={3:N0}" -f $p.ProcessName, $_.n, $_.ad, $_.v }) -join ' '
        $ad = ($byAd.GetEnumerator() | Sort-Object Name | ForEach-Object { "{0}={1:N0}" -f $_.Name, $_.Value }) -join ' '
        $y = Get-Process yasb | Select-Object -First 1
        $h = Get-Process hillview | Select-Object -First 1
        $os = Get-CimInstance Win32_OperatingSystem
        # RTX 의 온도·전력·클럭·제한 사유 (멈추기 직전 과열이나 전력 문제를 보려고)
        $nv = (& nvidia-smi --query-gpu=utilization.gpu,memory.used,temperature.gpu,power.draw,clocks.sm,clocks_throttle_reasons.active --format=csv,noheader 2>$null) -replace '\s+', ''
        $line = "{0} gpu[{1}] nv[{7}] top[{2}] yasb[{3} {4:N0}MB] hv[{5}] freeRAM={6:N0}MB" -f $t, $ad, $topTxt,
            $(if ($y) { if ($y.Responding) { 'ok' } else { 'HUNG' } } else { 'none' }), $(if ($y) { $y.WorkingSet64 / 1MB } else { 0 }),
            $(if ($h) { 'up' } else { 'none' }), ($os.FreePhysicalMemory / 1KB), $nv
        Add-Content $log $line
    } catch { Add-Content $log ("{0} ERR {1}" -f (Get-Date -Format 'HH:mm:ss'), $_.Exception.Message) }
    Start-Sleep -Seconds 3
}

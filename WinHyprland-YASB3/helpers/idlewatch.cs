// idlewatch.cs - 1초마다 "마지막 입력 뒤 지난 밀리초,잠김여부(0/1)" 를 한 줄씩 출력한다.
// 잠김여부: Windows 잠금 화면이 떠 있으면 1 (그때는 사용자 프로그램이 입력 데스크톱을 열 수 없다).
// YASB 의 E4IdleLock 위젯이 실행해 읽는다 (YASB 가 꺼지면 같이 꺼진다).
// 빌드: csc /nologo /target:exe /out:idlewatch.exe idlewatch.cs   (C# 5, .NET Framework 4)
using System;
using System.Runtime.InteropServices;
using System.Threading;

static class IdleWatch
{
    [StructLayout(LayoutKind.Sequential)]
    struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }

    [DllImport("user32.dll")] static extern bool GetLastInputInfo(ref LASTINPUTINFO info);
    [DllImport("kernel32.dll")] static extern uint GetTickCount();
    [DllImport("user32.dll", SetLastError = true)] static extern IntPtr OpenInputDesktop(uint flags, bool inherit, uint access);
    [DllImport("user32.dll")] static extern bool CloseDesktop(IntPtr desk);
    const uint DESKTOP_SWITCHDESKTOP = 0x0100;

    static bool IsLocked()
    {
        IntPtr d = OpenInputDesktop(0, false, DESKTOP_SWITCHDESKTOP);
        if (d == IntPtr.Zero) return true;
        CloseDesktop(d);
        return false;
    }

    static int Main(string[] args)
    {
        int interval = 1000;
        if (args.Length > 0) int.TryParse(args[0], out interval);
        if (interval < 200) interval = 200;
        var info = new LASTINPUTINFO();
        info.cbSize = (uint)Marshal.SizeOf(typeof(LASTINPUTINFO));
        while (true)
        {
            uint idle = 0;
            if (GetLastInputInfo(ref info)) idle = unchecked(GetTickCount() - info.dwTime);
            try
            {
                Console.Out.WriteLine(idle + "," + (IsLocked() ? "1" : "0"));
                Console.Out.Flush();
            }
            catch { return 0; }   // 읽는 쪽(YASB)이 사라지면 끝낸다
            Thread.Sleep(interval);
        }
    }
}

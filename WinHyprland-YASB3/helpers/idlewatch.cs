// idlewatch.cs - 1초마다 "마지막 입력 뒤 지난 밀리초,잠김여부(0/1)" 를 한 줄씩 출력한다.
// 잠김여부: Windows 잠금 화면이 떠 있으면 1 (그때는 사용자 프로그램이 입력 데스크톱을 열 수 없다).
// 그 밖에 입력이 있을 때마다 "E,m"(마우스 움직임) "E,c"(마우스 버튼) "E,k"(키) 를 바로 한 줄 낸다. 시작할 때 "V,2" 한 줄.
// 입력 종류는 저수준 후크로 읽는다 (내용은 보지 않고 종류만 센다. 키 값은 읽지도 저장하지도 않는다).
// YASB 의 E4IdleLock 위젯이 실행해 읽는다 (YASB 가 꺼지면 같이 꺼진다).
// 빌드: csc /nologo /target:exe /out:idlewatch.exe idlewatch.cs   (C# 5, .NET Framework 4)
using System;
using System.Diagnostics;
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

    // ---- 입력 종류 (저수준 후크). 후크 안에서는 깃발만 세우고, 쓰는 건 다른 스레드가 한다
    delegate IntPtr HookProc(int code, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll", SetLastError = true)] static extern IntPtr SetWindowsHookEx(int id, HookProc fn, IntPtr mod, uint thread);
    [DllImport("user32.dll")] static extern IntPtr CallNextHookEx(IntPtr hook, int code, IntPtr wParam, IntPtr lParam);
    [DllImport("user32.dll")] static extern int GetMessage(out MSG msg, IntPtr hwnd, uint min, uint max);
    [DllImport("kernel32.dll")] static extern IntPtr GetModuleHandle(string name);
    [StructLayout(LayoutKind.Sequential)] struct MSG { public IntPtr hwnd; public uint message; public IntPtr wParam, lParam; public uint time; public int x, y; }
    static volatile int evMove, evClick, evKey;
    static HookProc mouseProc = MouseHook, keyProc = KeyHook;   // 가비지로 지워지지 않게 붙들어 둔다

    static IntPtr MouseHook(int code, IntPtr w, IntPtr l)
    {
        if (code >= 0)
        {
            int m = (int)w;
            if (m == 0x201 || m == 0x204 || m == 0x207 || m == 0x20B) evClick = 1;   // 왼쪽/오른쪽/가운데/옆 버튼 누름
            else if (m == 0x200 || m == 0x20A) evMove = 1;                            // 움직임, 휠
        }
        return CallNextHookEx(IntPtr.Zero, code, w, l);
    }
    static IntPtr KeyHook(int code, IntPtr w, IntPtr l)
    {
        if (code >= 0) { int m = (int)w; if (m == 0x100 || m == 0x104) evKey = 1; }   // 키 누름 (값은 읽지 않는다)
        return CallNextHookEx(IntPtr.Zero, code, w, l);
    }
    static void HookThread()
    {
        IntPtr mod = GetModuleHandle(null);
        SetWindowsHookEx(14, mouseProc, mod, 0);   // WH_MOUSE_LL
        SetWindowsHookEx(13, keyProc, mod, 0);     // WH_KEYBOARD_LL
        MSG msg;
        while (GetMessage(out msg, IntPtr.Zero, 0, 0) > 0) { }
    }
    static void EventThread()
    {
        long lastMove = 0;
        while (true)
        {
            Thread.Sleep(40);
            string kind = null;
            if (evKey != 0) { evKey = 0; kind = "k"; }
            if (evClick != 0) { evClick = 0; kind = "c"; }          // 클릭이 키보다 우선
            if (evMove != 0) { evMove = 0; if (kind == null && Environment.TickCount - lastMove > 150) { kind = "m"; lastMove = Environment.TickCount; } }
            if (kind == null) continue;
            try { Console.Out.WriteLine("E," + kind); Console.Out.Flush(); }
            catch { Environment.Exit(0); }
        }
    }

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
        try { Console.Out.WriteLine("V,2"); Console.Out.Flush(); } catch { return 0; }
        var hookThread = new Thread(HookThread); hookThread.IsBackground = true; hookThread.Start();
        var eventThread = new Thread(EventThread); eventThread.IsBackground = true; eventThread.Start();
        var info = new LASTINPUTINFO();
        info.cbSize = (uint)Marshal.SizeOf(typeof(LASTINPUTINFO));
        int sinceCheck = 0;
        while (true)
        {
            // 읽는 쪽이 죽어도 파이프 오류가 안 나는 경우가 있어, 10초마다 YASB 가 살아 있는지 직접 본다
            if ((sinceCheck += interval) >= 10000)
            {
                sinceCheck = 0;
                if (Process.GetProcessesByName("yasb").Length == 0) return 0;
            }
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

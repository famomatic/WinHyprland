// hidetaskbar.cs - Windows 작업 표시줄을 완전히 숨기고, 다시 나타나면 곧바로 또 숨긴다.
//   hidetaskbar.exe          숨기기 (계속 실행되며 감시. 하나만 실행된다). YASB 가 꺼지면 작업 표시줄을 되살리고 스스로 끝난다
//   hidetaskbar.exe show     되돌리기 (감시 중인 것을 끝내고, 작업 표시줄을 다시 보이고, 자동 숨기기를 끈다)
// 탐색기를 바꾸지 않고 창만 숨긴다. 탐색기가 다시 시작돼도 감시가 다시 숨긴다.
// 빌드: csc /nologo /target:winexe /out:hidetaskbar.exe hidetaskbar.cs   (C# 5, .NET Framework 4)
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

static class HideTaskbar
{
    [StructLayout(LayoutKind.Sequential)]
    struct RECT { public int Left, Top, Right, Bottom; }

    [StructLayout(LayoutKind.Sequential)]
    struct APPBARDATA
    {
        public int cbSize;
        public IntPtr hWnd;
        public uint uCallbackMessage;
        public uint uEdge;
        public RECT rc;
        public IntPtr lParam;
    }

    const uint ABM_SETSTATE = 0x0000000A;
    const int ABS_AUTOHIDE = 0x1;
    const int ABS_ALWAYSONTOP = 0x2;
    const int SW_HIDE = 0;
    const int SW_SHOWNOACTIVATE = 4;

    delegate bool EnumProc(IntPtr hWnd, IntPtr lParam);

    [DllImport("shell32.dll")] static extern UIntPtr SHAppBarMessage(uint msg, ref APPBARDATA data);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc proc, IntPtr lParam);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr hWnd, StringBuilder name, int max);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr hWnd);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr hWnd, int cmd);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string cls, string title);

    static List<IntPtr> Taskbars()
    {
        var list = new List<IntPtr>();
        EnumWindows(delegate (IntPtr h, IntPtr l)
        {
            var sb = new StringBuilder(64);
            GetClassName(h, sb, sb.Capacity);
            string c = sb.ToString();
            if (c == "Shell_TrayWnd" || c == "Shell_SecondaryTrayWnd") list.Add(h);
            return true;
        }, IntPtr.Zero);
        return list;
    }

    // 자동 숨기기를 켜면 작업 영역(창이 최대화되는 범위)이 화면 전체가 된다
    static void SetAutoHide(bool on)
    {
        IntPtr tray = FindWindow("Shell_TrayWnd", null);
        if (tray == IntPtr.Zero) return;
        var d = new APPBARDATA();
        d.cbSize = Marshal.SizeOf(typeof(APPBARDATA));
        d.hWnd = tray;
        d.lParam = (IntPtr)(on ? ABS_AUTOHIDE : ABS_ALWAYSONTOP);
        SHAppBarMessage(ABM_SETSTATE, ref d);
    }

    static void StopOthers()
    {
        int me = Process.GetCurrentProcess().Id;
        foreach (var p in Process.GetProcessesByName("hidetaskbar"))
        {
            if (p.Id == me) continue;
            try { p.Kill(); p.WaitForExit(2000); } catch { }
        }
    }

    [STAThread]
    static int Main(string[] args)
    {
        if (args.Length > 0 && args[0].Equals("show", StringComparison.OrdinalIgnoreCase))
        {
            StopOthers();
            SetAutoHide(false);
            foreach (var h in Taskbars()) ShowWindow(h, SW_SHOWNOACTIVATE);
            return 0;
        }

        bool created;
        using (var mutex = new Mutex(true, "WinHyprland.HideTaskbar", out created))
        {
            if (!created) return 0;   // 이미 실행 중
            bool autoHideSet = false;
            // 정상적으로 끝날 때(로그오프 등)는 작업 표시줄을 되돌려 놓는다. (강제 종료는 hidetaskbar.exe show 로 되돌린다)
            AppDomain.CurrentDomain.ProcessExit += delegate (object sender, EventArgs e)
            {
                try
                {
                    SetAutoHide(false);
                    foreach (var h in Taskbars()) ShowWindow(h, SW_SHOWNOACTIVATE);
                }
                catch (Exception) { }
            };
            // YASB 가 한 번이라도 떴다가 사라지면(꺼짐, 강제 종료) 작업 표시줄을 되살리고 끝낸다.
            // 로그인 때 YASB 보다 먼저 떠도 되도록 처음 120초는 기다리고, 그때까지 YASB 가 안 뜨면 그대로 되살리고 끝낸다
            var started = Stopwatch.StartNew();
            var sinceCheck = Stopwatch.StartNew();
            bool sawYasb = false; int missing = 0;
            while (true)
            {
                if (sinceCheck.ElapsedMilliseconds >= 1500)
                {
                    sinceCheck.Restart();
                    bool alive = Process.GetProcessesByName("yasb").Length > 0;
                    if (alive) { sawYasb = true; missing = 0; }
                    else if (sawYasb) { if (++missing >= 2) break; }
                    else if (started.ElapsedMilliseconds > 120000) break;
                }
                var bars = Taskbars();
                if (bars.Count > 0 && !autoHideSet) { SetAutoHide(true); autoHideSet = true; }
                if (bars.Count == 0) autoHideSet = false;   // 탐색기가 다시 시작되는 중
                foreach (var h in bars)
                    if (IsWindowVisible(h)) ShowWindow(h, SW_HIDE);
                Thread.Sleep(400);
            }
        }
        return 0;   // 끝날 때 ProcessExit 가 작업 표시줄을 되살린다
    }
}

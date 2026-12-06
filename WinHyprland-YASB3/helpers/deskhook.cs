// end4 바탕화면 도우미 (YASB 가 실행한다). C# 5, .NET Framework 4 csc 로 빌드:
//   csc /nologo /target:exe /out:%APPDATA%\Astur\deskhook.exe deskhook.cs
//
// 하는 일
//  1) 바탕화면의 빈 곳을 오른쪽 클릭하면 Windows 메뉴 대신 "menu x y" 를 출력한다 (아이콘 위는 그대로 Windows 메뉴).
//     빈 곳을 왼쪽 클릭하면 "click" 을 출력한다 (열린 end4 메뉴를 닫을 때 쓴다).
//  2) 첫 인자로 받은 제목의 창을 바탕화면 아이콘 뒤(WorkerW)에 붙인다 (2초마다 확인해서 다시 만들어진 창도 붙인다).
//     그래서 배경 효과가 아이콘을 가리지 않고, 아이콘 클릭도 그대로 된다.
//  둘째 인자가 nomenu 면 오른쪽 클릭은 건드리지 않는다. YASB 가 꺼지면 같이 끝난다.
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

class DeskHook
{
    [StructLayout(LayoutKind.Sequential)] struct POINT { public int x, y; }
    [StructLayout(LayoutKind.Sequential)] struct MSLLHOOKSTRUCT { public POINT pt; public uint mouseData, flags, time; public IntPtr extra; }
    [StructLayout(LayoutKind.Sequential)] struct LVHITTESTINFO { public POINT pt; public uint flags; public int iItem, iSubItem, iGroup; }
    [StructLayout(LayoutKind.Sequential)] struct RECT { public int l, t, r, b; }
    [StructLayout(LayoutKind.Sequential)] struct MSG { public IntPtr hwnd; public uint message; public IntPtr wParam, lParam; public uint time; public POINT pt; }

    delegate IntPtr HookProc(int code, IntPtr wParam, IntPtr lParam);
    delegate bool EnumProc(IntPtr hwnd, IntPtr lParam);

    [DllImport("user32.dll")] static extern IntPtr SetWindowsHookEx(int id, HookProc fn, IntPtr mod, uint thread);
    [DllImport("user32.dll")] static extern IntPtr CallNextHookEx(IntPtr h, int code, IntPtr w, IntPtr l);
    [DllImport("user32.dll")] static extern int GetMessage(out MSG m, IntPtr h, uint a, uint b);
    [DllImport("kernel32.dll")] static extern IntPtr GetModuleHandle(string n);
    [DllImport("user32.dll")] static extern IntPtr WindowFromPoint(POINT p);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder sb, int n);
    [DllImport("user32.dll")] static extern IntPtr GetParent(IntPtr h);
    [DllImport("user32.dll")] static extern bool ScreenToClient(IntPtr h, ref POINT p);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] static extern IntPtr SendMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
    [DllImport("user32.dll")] static extern IntPtr SendMessageTimeout(IntPtr h, uint msg, IntPtr w, IntPtr l, uint flags, uint timeout, out IntPtr result);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string cls, string title);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string cls, string title);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc fn, IntPtr l);
    [DllImport("user32.dll")] static extern IntPtr SetParent(IntPtr child, IntPtr parent);
    [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i);
    [DllImport("user32.dll")] static extern int SetWindowLong(IntPtr h, int i, int v);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hh, uint f);
    [DllImport("user32.dll")] static extern bool MapWindowPoints(IntPtr from, IntPtr to, ref RECT r, int n);
    [DllImport("kernel32.dll")] static extern IntPtr OpenProcess(uint access, bool inherit, uint pid);
    [DllImport("kernel32.dll")] static extern IntPtr VirtualAllocEx(IntPtr p, IntPtr addr, UIntPtr size, uint type, uint protect);
    [DllImport("kernel32.dll")] static extern bool VirtualFreeEx(IntPtr p, IntPtr addr, UIntPtr size, uint type);
    [DllImport("kernel32.dll")] static extern bool WriteProcessMemory(IntPtr p, IntPtr addr, byte[] buf, UIntPtr size, out UIntPtr written);
    [DllImport("kernel32.dll")] static extern bool ReadProcessMemory(IntPtr p, IntPtr addr, byte[] buf, UIntPtr size, out UIntPtr read);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
    [StructLayout(LayoutKind.Sequential)] struct PBI { public IntPtr r1, peb, r2a, r2b, pid, parentPid; }
    [DllImport("ntdll.dll")] static extern int NtQueryInformationProcess(IntPtr p, int cls, ref PBI info, int size, out int len);

    // 이 도우미를 띄운 프로세스 (YASB)
    static int ParentPid()
    {
        PBI info = new PBI();
        int len;
        using (Process me = Process.GetCurrentProcess())
            if (NtQueryInformationProcess(me.Handle, 0, ref info, Marshal.SizeOf(info), out len) != 0) return 0;
        return info.parentPid.ToInt32();
    }
    static bool Alive(int pid)
    {
        if (pid <= 0) return true;
        try { using (Process p = Process.GetProcessById(pid)) return !p.HasExited; } catch (Exception) { return false; }
    }

    const int WH_MOUSE_LL = 14;
    const int WM_LBUTTONDOWN = 0x201, WM_RBUTTONDOWN = 0x204, WM_RBUTTONUP = 0x205;
    const uint LVM_HITTEST = 0x1012;

    static HookProc hookRef;
    static bool menuOn = true;
    static bool swallowUp;
    static readonly object outLock = new object();

    static void Say(string s) { lock (outLock) { Console.Out.WriteLine(s); Console.Out.Flush(); } }

    static string ClassOf(IntPtr h)
    {
        StringBuilder sb = new StringBuilder(64);
        GetClassName(h, sb, 64);
        return sb.ToString();
    }

    // 바탕화면 아이콘 목록 창이면 true
    static bool IsDesktopList(IntPtr h)
    {
        if (h == IntPtr.Zero || ClassOf(h) != "SysListView32") return false;
        IntPtr p = GetParent(h);
        return p != IntPtr.Zero && ClassOf(p) == "SHELLDLL_DefView";
    }

    // 아이콘 위인지 (다른 프로세스의 목록 창이라 그 프로세스 메모리를 빌려 LVM_HITTEST)
    static bool OnItem(IntPtr list, POINT screen)
    {
        POINT pt = screen;
        ScreenToClient(list, ref pt);
        uint pid;
        GetWindowThreadProcessId(list, out pid);
        IntPtr proc = OpenProcess(0x0008 | 0x0010 | 0x0020, false, pid); // VM_OPERATION | VM_READ | VM_WRITE
        if (proc == IntPtr.Zero) return true; // 모르면 Windows 에 맡긴다
        int size = Marshal.SizeOf(typeof(LVHITTESTINFO));
        IntPtr remote = VirtualAllocEx(proc, IntPtr.Zero, (UIntPtr)size, 0x3000, 0x04);
        bool hit = true;
        IntPtr tmp = IntPtr.Zero;
        try
        {
            if (remote == IntPtr.Zero) return true;
            LVHITTESTINFO info = new LVHITTESTINFO();
            info.pt = pt;
            info.iItem = -1;
            byte[] buf = new byte[size];
            tmp = Marshal.AllocHGlobal(size);
            Marshal.StructureToPtr(info, tmp, false);
            Marshal.Copy(tmp, buf, 0, size);
            UIntPtr n;
            WriteProcessMemory(proc, remote, buf, (UIntPtr)size, out n);
            IntPtr res;
            SendMessageTimeout(list, LVM_HITTEST, IntPtr.Zero, remote, 0x0002, 100, out res);
            ReadProcessMemory(proc, remote, buf, (UIntPtr)size, out n);
            Marshal.Copy(buf, 0, tmp, size);
            info = (LVHITTESTINFO)Marshal.PtrToStructure(tmp, typeof(LVHITTESTINFO));
            hit = info.iItem >= 0;
        }
        catch (Exception) { hit = true; }   // 모르면 Windows 에 맡긴다
        finally
        {
            if (tmp != IntPtr.Zero) Marshal.FreeHGlobal(tmp);
            if (remote != IntPtr.Zero) VirtualFreeEx(proc, remote, UIntPtr.Zero, 0x8000);
            CloseHandle(proc);
        }
        return hit;
    }

    static IntPtr Hook(int code, IntPtr wParam, IntPtr lParam)
    {
        if (code >= 0)
        {
            int msg = wParam.ToInt32();
            if (msg == WM_RBUTTONDOWN || msg == WM_RBUTTONUP || msg == WM_LBUTTONDOWN)
            {
                MSLLHOOKSTRUCT s = (MSLLHOOKSTRUCT)Marshal.PtrToStructure(lParam, typeof(MSLLHOOKSTRUCT));
                if (msg == WM_RBUTTONUP && swallowUp) { swallowUp = false; return (IntPtr)1; }
                IntPtr under = WindowFromPoint(s.pt);
                if (menuOn && IsDesktopList(under) && !OnItem(under, s.pt))
                {
                    if (msg == WM_RBUTTONDOWN)
                    {
                        swallowUp = true;
                        Say("menu " + s.pt.x + " " + s.pt.y);
                        return (IntPtr)1;
                    }
                    if (msg == WM_LBUTTONDOWN) Say("click");
                }
            }
        }
        return CallNextHookEx(IntPtr.Zero, code, wParam, lParam);
    }

    // ---------------------------------------------------------------- 아이콘 뒤에 붙이기
    static IntPtr FindWorker()
    {
        IntPtr progman = FindWindow("Progman", null);
        IntPtr r;
        // 바탕화면 뒤에 WorkerW 를 만들게 한다 (배경화면 프로그램들이 쓰는 방법)
        SendMessageTimeout(progman, 0x052C, new IntPtr(0xD), new IntPtr(0x1), 0, 1000, out r);
        SendMessageTimeout(progman, 0x052C, IntPtr.Zero, IntPtr.Zero, 0, 1000, out r);
        // Windows 11 24H2 이후: Progman 안에 WorkerW 가 있다
        IntPtr inner = FindWindowEx(progman, IntPtr.Zero, "WorkerW", null);
        if (inner != IntPtr.Zero) return inner;
        // 그 전: 아이콘(SHELLDLL_DefView)을 가진 창 다음의 WorkerW
        IntPtr found = IntPtr.Zero;
        EnumWindows(delegate (IntPtr h, IntPtr l)
        {
            IntPtr view = FindWindowEx(h, IntPtr.Zero, "SHELLDLL_DefView", null);
            if (view != IntPtr.Zero) found = FindWindowEx(IntPtr.Zero, h, "WorkerW", null);
            return true;
        }, IntPtr.Zero);
        return found;
    }

    static IntPtr attachedTo = IntPtr.Zero;
    static void TryAttach(string title)
    {
        IntPtr hwnd = FindWindow(null, title);
        if (hwnd == IntPtr.Zero) return;
        // 이미 붙어 있으면 끝 (FindWorker 는 Progman 에 메시지를 보내므로 2초마다 부르면 바탕화면이 흔들릴 수 있다)
        if (attachedTo != IntPtr.Zero && attachedTo != (IntPtr)(-1) && GetParent(hwnd) == attachedTo) return;
        IntPtr worker = FindWorker();
        if (worker == IntPtr.Zero) { if (attachedTo != (IntPtr)(-1)) Say("attach-fail noworker"); attachedTo = (IntPtr)(-1); return; }
        if (GetParent(hwnd) == worker) return;
        RECT wr;
        GetWindowRect(hwnd, out wr);
        RECT pr = wr;
        MapWindowPoints(IntPtr.Zero, worker, ref pr, 2);
        int style = GetWindowLong(hwnd, -16);
        SetWindowLong(hwnd, -16, (style & ~unchecked((int)0x80000000)) | 0x40000000); // WS_POPUP 빼고 WS_CHILD
        SetParent(hwnd, worker);
        SetWindowPos(hwnd, IntPtr.Zero, pr.l, pr.t, wr.r - wr.l, wr.b - wr.t, 0x0004 | 0x0010); // NOZORDER NOACTIVATE
        attachedTo = worker;
        Say("attached");
    }

    static void Main(string[] args)
    {
        string title = args.Length > 0 && args[0] != "" ? args[0] : null;
        menuOn = !(args.Length > 1 && args[1] == "nomenu");
        int parent = ParentPid();
        Thread watch = new Thread(delegate ()
        {
            while (true)
            {
                // 띄운 프로세스(YASB)가 끝나면 같이 끝낸다
                if (!Alive(parent)) Environment.Exit(0);
                if (title != null) { try { TryAttach(title); } catch (Exception) { } }
                Thread.Sleep(2000);
            }
        });
        watch.IsBackground = true;
        watch.Start();

        hookRef = Hook;
        using (Process p = Process.GetCurrentProcess())
        using (ProcessModule m = p.MainModule)
        {
            if (SetWindowsHookEx(WH_MOUSE_LL, hookRef, GetModuleHandle(m.ModuleName), 0) == IntPtr.Zero)
            {
                Say("hook-fail");
                if (title == null) return;   // 붙이기만 할 일도 없으면 끝낸다
            }
        }
        Say("ready");
        MSG msg;
        while (GetMessage(out msg, IntPtr.Zero, 0, 0) > 0) { }
    }
}

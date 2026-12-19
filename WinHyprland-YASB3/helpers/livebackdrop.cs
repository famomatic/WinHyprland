// end4 동적 배경 비추기 도우미 (YASB 가 실행한다). C# 5, .NET Framework 4 csc 로 빌드:
//   csc /nologo /target:winexe /out:%APPDATA%\Astur\livebackdrop.exe livebackdrop.cs
//
// 하는 일
//  바탕화면에 붙은 동적 배경화면(제목이 주어진 창, 예: Hillview)을 작게 줄여 몇 fps 로 JPEG 파일로 내보낸다.
//  유리 카드가 이 그림을 흐려서 카드 뒤에 깐다. 창이 가려져 있어도 PrintWindow 로 그 창의 그림만 가져온다.
//  사용: livebackdrop.exe <창 제목> <내보낼 폴더> <fps> <그림 너비> [x,y]   (x,y 를 주면 왼쪽 위가 그 자리인 창 하나만 live_0.jpg 로, 안 주면 전부 왼쪽부터 live_0, live_1 ...)
//  내보내는 파일: <폴더>\live_0.jpg, live_1.jpg ... (창의 왼쪽 위치 순서 = 모니터 순서)
//  창이 없으면 옛 파일을 지우고 기다린다 (그래야 쓰는 쪽이 "동적 배경이 없다"를 알 수 있다). YASB 가 꺼지면 같이 끝난다.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

class LiveBackdrop
{
    [StructLayout(LayoutKind.Sequential)] struct RECT { public int l, t, r, b; }
    delegate bool EnumProc(IntPtr hwnd, IntPtr lParam);

    [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr ctx);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc p, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr parent, EnumProc p, IntPtr l);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern bool IsWindow(IntPtr h);
    [DllImport("user32.dll")] static extern bool GetClientRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h, IntPtr dc, uint flags);
    [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr h);
    [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr h, IntPtr dc);
    [DllImport("gdi32.dll")] static extern IntPtr CreateCompatibleDC(IntPtr dc);
    [DllImport("gdi32.dll")] static extern IntPtr CreateCompatibleBitmap(IntPtr dc, int w, int h);
    [DllImport("gdi32.dll")] static extern IntPtr SelectObject(IntPtr dc, IntPtr o);
    [DllImport("gdi32.dll")] static extern bool DeleteObject(IntPtr o);
    [DllImport("gdi32.dll")] static extern bool DeleteDC(IntPtr dc);
    [DllImport("gdi32.dll")] static extern int SetStretchBltMode(IntPtr dc, int mode);
    [DllImport("gdi32.dll")] static extern bool StretchBlt(IntPtr d, int dx, int dy, int dw, int dh, IntPtr s, int sx, int sy, int sw, int sh, uint rop);

    class Cap
    {
        public IntPtr Hwnd, Dc, Mem, Bmp, Old;
        public int W, H;
        public void Free()
        {
            if (Mem != IntPtr.Zero) { SelectObject(Mem, Old); DeleteObject(Bmp); DeleteDC(Mem); ReleaseDC(Hwnd, Dc); }
            Mem = IntPtr.Zero;
        }
    }

    static string title, outDir;
    static int outW;

    static List<IntPtr> FindWindows()
    {
        var found = new List<IntPtr>();
        EnumProc scan = delegate(IntPtr h, IntPtr l)
        {
            var sb = new StringBuilder(128);
            GetWindowText(h, sb, 128);
            if (sb.ToString() == title && IsWindowVisible(h)) found.Add(h);
            return true;
        };
        // 24H2 는 Progman 의 자식, 그 전에는 WorkerW 의 자식이다. 둘 다 훑는다
        EnumWindows(delegate(IntPtr h, IntPtr l)
        {
            var sb = new StringBuilder(64);
            GetClassName(h, sb, 64);
            string c = sb.ToString();
            if (c == "Progman" || c == "WorkerW") EnumChildWindows(h, scan, IntPtr.Zero);
            return true;
        }, IntPtr.Zero);
        found.Sort(delegate(IntPtr a, IntPtr b)
        {
            RECT ra, rb; GetWindowRect(a, out ra); GetWindowRect(b, out rb);
            return ra.l != rb.l ? ra.l.CompareTo(rb.l) : ra.t.CompareTo(rb.t);
        });
        return found;
    }

    static ImageCodecInfo jpeg;
    static EncoderParameters jpegParams;

    static void Save(Bitmap bmp, string path)
    {
        string tmp = path + ".tmp";
        bmp.Save(tmp, jpeg, jpegParams);
        try
        {
            // 읽는 쪽이 중간 상태를 보지 않도록 한 번에 바꿔치기한다
            if (File.Exists(path)) File.Replace(tmp, path, null); else File.Move(tmp, path);
        }
        catch (IOException) { try { File.Delete(tmp); } catch { } }
    }

    static void Main(string[] args)
    {
        if (args.Length < 4) return;
        title = args[0]; outDir = args[1];
        int fps = Math.Max(1, Math.Min(30, int.Parse(args[2])));
        outW = Math.Max(64, Math.Min(1280, int.Parse(args[3])));
        bool haveOrigin = false; int ox = 0, oy = 0;
        if (args.Length > 4 && args[4].Contains(","))
        {
            var xy = args[4].Split(',');
            ox = int.Parse(xy[0]); oy = int.Parse(xy[1]); haveOrigin = true;
        }
        try { SetProcessDpiAwarenessContext(new IntPtr(-4)); } catch { }
        Directory.CreateDirectory(outDir);
        foreach (var c in ImageCodecInfo.GetImageEncoders()) if (c.MimeType == "image/jpeg") jpeg = c;
        jpegParams = new EncoderParameters(1);
        jpegParams.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, 82L);

        ClearFiles();
        var caps = new Dictionary<IntPtr, Cap>();
        List<IntPtr> wins = new List<IntPtr>();
        var sinceFind = new Stopwatch(); bool haveFind = false;
        var sinceAlive = Stopwatch.StartNew();
        var frame = new Stopwatch();
        int period = 1000 / fps;

        while (true)
        {
            frame.Restart();
            if (sinceAlive.ElapsedMilliseconds > 10000)
            {
                sinceAlive.Restart();
                if (Process.GetProcessesByName("yasb").Length == 0) break;
            }
            // 창 목록은 2초마다 다시 찾는다 (창이 없을 때는 5초마다)
            if (!haveFind || sinceFind.ElapsedMilliseconds > (wins.Count == 0 ? 5000 : 2000))
            {
                wins = FindWindows(); sinceFind.Restart(); haveFind = true;
                if (wins.Count == 0) ClearFiles();
            }
            for (int i = 0; i < wins.Count; i++)
            {
                IntPtr h = wins[i];
                int outIdx = i;
                if (haveOrigin)
                {
                    RECT wr; GetWindowRect(h, out wr);
                    if (wr.l != ox || wr.t != oy) continue;
                    outIdx = 0;
                }
                if (!IsWindow(h)) continue;
                RECT r; GetClientRect(h, out r);
                int W = r.r - r.l, H = r.b - r.t;
                if (W < 16 || H < 16) continue;
                Cap cp;
                if (!caps.TryGetValue(h, out cp) || cp.W != W || cp.H != H)
                {
                    if (cp != null) cp.Free();
                    cp = new Cap { Hwnd = h, W = W, H = H };
                    cp.Dc = GetDC(h); cp.Mem = CreateCompatibleDC(cp.Dc);
                    cp.Bmp = CreateCompatibleBitmap(cp.Dc, W, H); cp.Old = SelectObject(cp.Mem, cp.Bmp);
                    caps[h] = cp;
                }
                if (!PrintWindow(h, cp.Mem, 2)) continue;
                int sw = outW, sh = Math.Max(16, (int)((long)H * outW / W));
                using (var small = new Bitmap(sw, sh, PixelFormat.Format24bppRgb))
                {
                    using (var g = Graphics.FromImage(small))
                    {
                        IntPtr dc = g.GetHdc();
                        SetStretchBltMode(dc, 4); // HALFTONE
                        StretchBlt(dc, 0, 0, sw, sh, cp.Mem, 0, 0, W, H, 0x00CC0020);
                        g.ReleaseHdc(dc);
                    }
                    Save(small, Path.Combine(outDir, "live_" + outIdx + ".jpg"));
                }
            }
            int left = period - (int)frame.ElapsedMilliseconds;
            Thread.Sleep(Math.Max(20, left));
        }
        foreach (var c in caps.Values) c.Free();
        ClearFiles();
    }

    static void ClearFiles()
    {
        try { foreach (var f in Directory.GetFiles(outDir, "live_*.jpg")) File.Delete(f); } catch { }
    }
}

Add-Type -AssemblyName System.Windows.Forms,System.Drawing
Add-Type @"
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices;
public class U {
  [StructLayout(LayoutKind.Sequential,CharSet=CharSet.Ansi)] public struct DEVMODE { [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string dmDeviceName; public short a,b,dmSize,c; public int dmFields,x,y,o,f; public short d1,d2,d3,d4,d5; [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string form; public short lp; public int bpp,w,h,fl,hz,i1,i2,i3,i4,i5,i6,i7,i8; }
  [DllImport("user32.dll")] public static extern bool EnumDisplaySettings(string d,int m,ref DEVMODE dm);
  [DllImport("user32.dll")] public static extern int ChangeDisplaySettings(ref DEVMODE dm,int f);
  [DllImport("user32.dll")] public static extern bool SetProcessDpiAwarenessContext(IntPtr v);
  [DllImport("user32.dll")] public static extern int GetDpiForSystem();
  [DllImport("user32.dll")] public static extern int GetDpiForWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y);
  [DllImport("user32.dll")] public static extern void mouse_event(int f,int x,int y,int d,int e);
  [DllImport("user32.dll")] public static extern void keybd_event(byte k,byte s,int f,int e);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h,int x,int y,int w,int hh,bool r);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern int GetWindowThreadProcessId(IntPtr h,out int pid);
  public static int Pid(long h){ int p; GetWindowThreadProcessId(new IntPtr(h),out p); return p; }
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h,int m,IntPtr w,IntPtr l);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h,int c);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h,int a,out RECT r,int s);
  [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern int SystemParametersInfo(int a,int b,string c,int d);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int l,t,r,b; }
  public delegate bool EW(IntPtr h,IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EW e,IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);
  [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h,StringBuilder s,int n);
  public static List<string> Wins(){ var o=new List<string>(); EnumWindows((h,l)=>{ if(IsWindowVisible(h)){ var s=new StringBuilder(300); GetWindowText(h,s,300); var c=new StringBuilder(200); GetClassName(h,c,200); RECT r; DwmGetWindowAttribute(h,9,out r,16); if(s.Length>0) o.Add(h+"|"+s+"|"+c+"|"+r.l+","+r.t+","+(r.r-r.l)+","+(r.b-r.t)); } return true; },IntPtr.Zero); return o; }
  [StructLayout(LayoutKind.Sequential)] public struct LUID { public uint lo; public int hi; }
  [StructLayout(LayoutKind.Sequential)] public struct PATH { public LUID sa; public uint sid,smi,ss; public LUID ta; public uint tid,tmi,ot,rot,sc,rn,rd,so; public int av; public uint ts; public uint fl; }
  [DllImport("user32.dll")] public static extern int GetDisplayConfigBufferSizes(uint f,out uint p,out uint m);
  [DllImport("user32.dll")] public static extern int QueryDisplayConfig(uint f,ref uint p,[Out] PATH[] pa,ref uint m,IntPtr mi,IntPtr t);
  [StructLayout(LayoutKind.Sequential)] public struct GETDPI { public int type,size; public LUID a; public uint id; public int min,cur,max; }
  [StructLayout(LayoutKind.Sequential)] public struct SETDPI { public int type,size; public LUID a; public uint id; public int rel; }
  [DllImport("user32.dll")] public static extern int DisplayConfigGetDeviceInfo(ref GETDPI p);
  [DllImport("user32.dll")] public static extern int DisplayConfigSetDeviceInfo(ref SETDPI p);
  public static string Dpi(int rel){ uint p,m; GetDisplayConfigBufferSizes(2,out p,out m); var pa=new PATH[p]; IntPtr mi=Marshal.AllocHGlobal((int)m*64); int q=QueryDisplayConfig(2,ref p,pa,ref m,mi,IntPtr.Zero); if(q!=0||p==0) return "query "+q;
    var g=new GETDPI{type=-3,size=Marshal.SizeOf(typeof(GETDPI)),a=pa[0].sa,id=pa[0].sid}; int r=DisplayConfigGetDeviceInfo(ref g); string s="get "+r+" min "+g.min+" cur "+g.cur+" max "+g.max;
    if(rel!=-99){ var t=new SETDPI{type=-4,size=Marshal.SizeOf(typeof(SETDPI)),a=pa[0].sa,id=pa[0].sid,rel=Math.Min(rel,g.max)}; s+=" set "+DisplayConfigSetDeviceInfo(ref t);} return s; }
}
"@
[void][U]::SetProcessDpiAwarenessContext([IntPtr]::new(-4))
$O = Join-Path (Get-Location) 'wout'; New-Item -ItemType Directory -Force $O | Out-Null
function Shot($n,$x=0,$y=0,$w=0,$h=0){ $b=[System.Windows.Forms.SystemInformation]::VirtualScreen; if(!$w){$w=$b.Width;$h=$b.Height}; $i=New-Object System.Drawing.Bitmap $w,$h; $g=[System.Drawing.Graphics]::FromImage($i); $g.CopyFromScreen($x,$y,0,0,$i.Size); $i.Save("$O\$n.png"); $g.Dispose(); $i.Dispose(); "shot $n $w x $h" }
function Find-Win($t){ foreach($l in [U]::Wins()){ $p=$l.Split('|'); if($p[1] -match $t){ return ,$p } } }
function WinShot($n,$t,$pad=0){ $p=Find-Win $t; if(!$p){ "MISS $n ($t)"; [U]::Wins(); Shot "$n-miss"; return }; $r=$p[3].Split(',')|%{[int]$_}; Shot $n ($r[0]-$pad) ($r[1]-$pad) ($r[2]+2*$pad) ($r[3]+2*$pad) }
function Place($t,$x,$y,$w,$h){ $p=Find-Win $t; if($p){ $k=[IntPtr][long]$p[0]; [void][U]::ShowWindow($k,9); [void][U]::MoveWindow($k,$x,$y,$w,$h,$true); [void][U]::SetForegroundWindow($k); Start-Sleep -Milliseconds 900 } else { "no window $t" } }
function Click($x,$y,$right){ [void][U]::SetCursorPos($x,$y); Start-Sleep -Milliseconds 200; if($right){[U]::mouse_event(8,0,0,0,0);[U]::mouse_event(16,0,0,0,0)}else{[U]::mouse_event(2,0,0,0,0);[U]::mouse_event(4,0,0,0,0)}; Start-Sleep -Milliseconds 300 }
function Keys([byte[]]$k){ foreach($c in $k){[U]::keybd_event($c,0,0,0);Start-Sleep -Milliseconds 40}; [array]::Reverse($k); foreach($c in $k){[U]::keybd_event($c,0,2,0)}; Start-Sleep -Milliseconds 400 }
function Send($s){ [System.Windows.Forms.SendKeys]::SendWait($s); Start-Sleep -Milliseconds 500 }

function CloseWin($t){ foreach($l in [U]::Wins()){ $p=$l.Split('|'); if($p[1] -match $t){ [void][U]::PostMessage([IntPtr][long]$p[0],16,[IntPtr]::Zero,[IntPtr]::Zero) } }; Start-Sleep -Milliseconds 700 }
function Tidy(){ foreach($l in [U]::Wins()){ $p=$l.Split('|'); if($p[2] -match 'OOBE' -or $p[1] -match 'wsl.exe|hosted-compute|Microsoft account'){ "hide $($p[1]) [$((Get-Process -Id ([U]::Pid([long]$p[0])) -ea 0).ProcessName)]"; [void][U]::ShowWindow([IntPtr][long]$p[0],0) } } }
function NoWsl(){ Stop-Process -Name wsl -Force -ea 0; foreach($l in [U]::Wins()){ $p=$l.Split('|'); if($p[1] -match 'wsl.exe'){ [void][U]::PostMessage([IntPtr][long]$p[0],16,[IntPtr]::Zero,[IntPtr]::Zero) } } }
$Only = if(Test-Path win\only.txt){ (Get-Content win\only.txt) -split "\s+" | ?{$_} } else { @() }
function Step($n,[scriptblock]$b){ if($Only.Count -and $Only -notcontains $n){ return }; "`n=== $n"; NoWsl; try{ & $b }catch{ "ERR $_" } }
function WaitWin($t,$s=30){ for($i=0;$i -lt $s*2;$i++){ if(Find-Win $t){ Start-Sleep 1; return }; Start-Sleep -Milliseconds 500 }; "timeout $t" }

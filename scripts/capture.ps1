param(
  [Parameter(Mandatory=$true)][string]$Bat,
  [Parameter(Mandatory=$true)][string]$OutFile,
  [int]$PreWait = 3,
  [int]$PostWait = 20
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

Add-Type -TypeDefinition @"
using System;using System.Runtime.InteropServices;using System.Text;
public class Cap {
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr p);
  [DllImport("user32.dll")] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x,int y,int w,int t,bool r);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
  public delegate bool EnumProc(IntPtr h, IntPtr p);
  public static IntPtr FindConsole() {
    IntPtr f = IntPtr.Zero;
    EnumWindows(delegate(IntPtr h, IntPtr p) {
      if(!IsWindowVisible(h)) return true;
      var cn=new StringBuilder(256); GetClassName(h,cn,256);
      string cls=cn.ToString();
      if(cls=="CASCADIA_HOSTING_WINDOW_CLASS" || cls=="ConsoleWindowClass"){ f=h; return false; }
      return true;
    }, IntPtr.Zero);
    return f;
  }
}
"@

function Save-Shot([IntPtr]$h, [string]$file) {
  $r = New-Object Cap+RECT
  [void][Cap]::GetWindowRect($h, [ref]$r)
  $w = $r.R - $r.L
  $ht = $r.B - $r.T
  $bmp = New-Object System.Drawing.Bitmap $w, $ht
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $hdc = $g.GetHdc()
  [void][Cap]::PrintWindow($h, $hdc, 2)
  $g.ReleaseHdc($hdc)
  $g.Dispose()
  $dir = Split-Path $file -Parent
  if ([string]::IsNullOrWhiteSpace($dir)) { $dir = '.' }
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  return "$w x $ht"
}

# 关掉旧 cmd，避免抓到历史窗口
Get-Process cmd -ErrorAction SilentlyContinue | ForEach-Object { try { $_.Kill() } catch {} }
Start-Sleep -Milliseconds 900

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = 'cmd.exe'
$psi.Arguments = '/k "' + $Bat + '"'
$psi.UseShellExecute = $true
$psi.WindowStyle = 'Normal'
[void][System.Diagnostics.Process]::Start($psi)

$h = [IntPtr]::Zero
for ($i = 0; $i -lt 80; $i++) {
  Start-Sleep -Milliseconds 500
  $h = [Cap]::FindConsole()
  if ($h -ne [IntPtr]::Zero) { break }
}
if ($h -eq [IntPtr]::Zero) { throw "window not found" }

[void][Cap]::ShowWindow($h, 9)
[void][Cap]::MoveWindow($h, 0, 0, 1500, 950, $true)
[void][Cap]::BringWindowToTop($h)
Start-Sleep -Seconds $PreWait
Start-Sleep -Seconds $PostWait
[void][Cap]::BringWindowToTop($h)
$size = Save-Shot -h $h -file $OutFile

if (Test-Path $OutFile) {
  Write-Output ("OK  {0}  {1}KB  {2}" -f $OutFile, [math]::Round((Get-Item $OutFile).Length/1KB,1), $size)
} else {
  throw "save failed"
}

param(
  [Parameter(Mandatory=$true)][string]$OutFile,
  [Parameter(Mandatory=$true)][string]$TypeText,
  [string]$WorkDir = 'D:\projects\study',
  [int]$StartupWait = 12,
  [int]$ReplyWait = 30
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

Add-Type -TypeDefinition @"
using System;using System.Runtime.InteropServices;using System.Text;
public class IC {
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr p);
  [DllImport("user32.dll")] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint f);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x,int y,int w,int t,bool r);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
  public delegate bool EnumProc(IntPtr h, IntPtr p);
  public static IntPtr FindConsole() {
    IntPtr f = IntPtr.Zero;
    EnumWindows(delegate(IntPtr h, IntPtr p) {
      if(!IsWindowVisible(h)) return true;
      var cn=new StringBuilder(256); GetClassName(h,cn,256);
      string c=cn.ToString();
      if(c=="CASCADIA_HOSTING_WINDOW_CLASS" || c=="ConsoleWindowClass"){ f=h; return false; }
      return true;
    }, IntPtr.Zero);
    return f;
  }
}
"@

function Save-Shot([IntPtr]$h, [string]$file) {
  $r = New-Object IC+RECT
  [void][IC]::GetWindowRect($h, [ref]$r)
  $w = $r.R - $r.L; $ht = $r.B - $r.T
  $bmp = New-Object System.Drawing.Bitmap $w, $ht
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $hdc = $g.GetHdc()
  [void][IC]::PrintWindow($h, $hdc, 2)
  $g.ReleaseHdc($hdc); $g.Dispose()
  $dir = Split-Path $file -Parent
  if ([string]::IsNullOrWhiteSpace($dir)) { $dir = '.' }
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}

# 关闭旧窗口
Get-Process cmd -ErrorAction SilentlyContinue | ForEach-Object { try { $_.Kill() } catch {} }
Start-Sleep -Milliseconds 900

# 启动交互式 pi
$bat = Join-Path $env:TEMP ('piint_' + [guid]::NewGuid().ToString('N') + '.bat')
$txt = "@echo off`r`ncd /d $WorkDir`r`nset PATH=C:\Users\lenovo\.pi\agent\bin;%PATH%`r`npi --provider deepseek --model deepseek-flash`r`n"
[System.IO.File]::WriteAllText($bat, $txt, [System.Text.Encoding]::GetEncoding(936))

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = 'cmd.exe'
$psi.Arguments = '/k "' + $bat + '"'
$psi.UseShellExecute = $true
$psi.WindowStyle = 'Normal'
[void][System.Diagnostics.Process]::Start($psi)

$h = [IntPtr]::Zero
for ($i = 0; $i -lt 80; $i++) {
  Start-Sleep -Milliseconds 500
  $h = [IC]::FindConsole()
  if ($h -ne [IntPtr]::Zero) { break }
}
if ($h -eq [IntPtr]::Zero) { throw 'no console window' }

[void][IC]::ShowWindow($h, 9)
[void][IC]::MoveWindow($h, 0, 0, 1500, 950, $true)
[void][IC]::BringWindowToTop($h)
[void][IC]::SetForegroundWindow($h)
Start-Sleep -Seconds $StartupWait

# 剪贴板粘贴 + 回车
$saved = $null
try { $saved = [System.Windows.Forms.Clipboard]::GetText() } catch {}
[System.Windows.Forms.Clipboard]::SetText($TypeText)
Start-Sleep -Milliseconds 400
[void][IC]::SetForegroundWindow($h)
Start-Sleep -Milliseconds 600
[System.Windows.Forms.SendKeys]::SendWait('^v')
Start-Sleep -Milliseconds 900
[System.Windows.Forms.SendKeys]::SendWait('{ENTER}')

Start-Sleep -Seconds $ReplyWait
[void][IC]::BringWindowToTop($h)
Save-Shot -h $h -file $OutFile
if ($saved) { try { [System.Windows.Forms.Clipboard]::SetText($saved) } catch {} }

if (Test-Path $OutFile) {
  Write-Output ("OK  {0}  {1}KB" -f $OutFile, [math]::Round((Get-Item $OutFile).Length/1KB,1))
} else {
  throw 'save failed'
}

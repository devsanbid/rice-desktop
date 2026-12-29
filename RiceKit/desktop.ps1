param([string]$wall='C:\Windows\Web\Wallpaper\Windows\img3.jpg',[int]$hide=1)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Desk {
[DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern bool SystemParametersInfo(int a,int b,string s,int f);
[DllImport("user32.dll")] public static extern IntPtr FindWindow(string c,IntPtr t);
[DllImport("user32.dll")] public static extern IntPtr FindWindowEx(IntPtr p,IntPtr a,string c,IntPtr t);
[DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h,int m,int w,int l);
}
"@
$z=[intptr]::Zero
$v=[Desk]::FindWindowEx([Desk]::FindWindow('Progman',$z),$z,'SHELLDLL_DefView',$z)
$p=$z
while(!$v.ToInt64()){
$p=[Desk]::FindWindowEx($z,$p,'WorkerW',$z)
if(!$p.ToInt64()){break}
$v=[Desk]::FindWindowEx($p,$z,'SHELLDLL_DefView',$z)
}
$l=[Desk]::FindWindowEx($v,$z,'SysListView32',$z)
if($v.ToInt64() -and $l.ToInt64() -and ([Desk]::IsWindowVisible($l) -eq [bool]$hide)){[Desk]::PostMessage($v,273,0x7402,0);Start-Sleep -Milliseconds 500}
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' HideIcons $hide
[Desk]::SystemParametersInfo(20,0,$wall,3)
"Desktop list $l visible $([Desk]::IsWindowVisible($l)), taskbar visible $([Desk]::IsWindowVisible([Desk]::FindWindow('Shell_TrayWnd',$z)))"


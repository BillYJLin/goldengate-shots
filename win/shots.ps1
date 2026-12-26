. .\win\lib.ps1
Start-Transcript wout\log.txt | Out-Null
$P='C:\Users\you\source\repos\shop-api'; $sh=New-Object -ComObject Shell.Application
Tidy; [U]::Wins(); Shot desk
Step explorer { Start-Process explorer $P; Start-Sleep 5; Place 'File Explorer' 150 90 1400 780; WinShot explorer 'File Explorer'
  Click 1200 700 1; Start-Sleep 1; Shot ctx; Shot ctx2; Keys 27; Keys 27 }
Step viewmenu { Click 1000 700; Send '%v'; Start-Sleep 1; Shot viewmenu; Keys 27; Keys 27; Keys 27 }
Step altenter { $sh.NameSpace($P).ParseName('appsettings.json').InvokeVerb('properties'); Start-Sleep 3; Shot props; CloseWin 'Properties' }
Step snap { Place 'File Explorer' 150 90 1400 780; Keys 91,90; Start-Sleep 2; Shot snap; Keys 27; Keys 27 }
Step folderopts { Start-Process control 'folders'; Start-Sleep 4; WinShot folderopts 'File Explorer Options|Folder Options'; Send '^{TAB}'; Start-Sleep 1; WinShot folderopts-view 'File Explorer Options|Folder Options'; CloseWin 'File Explorer Options|Folder Options' }
Step merge { Start-Process powershell -WindowStyle Hidden -ArgumentList '-NoProfile','-Command',"(New-Object -ComObject Shell.Application).NameSpace('C:\Users\you\Desktop\B').CopyHere('C:\Users\you\Desktop\A\Photos'); Start-Sleep 25"; Start-Sleep 6; [U]::Wins() | select -First 6; Shot merge; CloseWin 'Replace|Copy' }
Step inuse { $f=[IO.File]::Open("$P\app.log",'Open','Read','None'); Start-Process powershell -WindowStyle Hidden -ArgumentList '-NoProfile','-Command',"(New-Object -ComObject Shell.Application).NameSpace('$P').ParseName('app.log').InvokeVerb('delete'); Start-Sleep 25"; Start-Sleep 5; [U]::Wins() | select -First 6; Shot inuse; Keys 13; Start-Sleep 2; [U]::Wins() | select -First 6; Shot inuse2; CloseWin 'In Use|Delete'; $f.Close() }
CloseWin 'File Explorer'
Step taskmgr { Start-Process taskmgr; Start-Sleep 8; Place 'Task Manager' 150 60 1400 860; Start-Sleep 2; WinShot taskmgr 'Task Manager'; CloseWin 'Task Manager' }
Step regedit { New-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Applets\Regedit' LastKey -Value 'Computer\HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Force -ea 0 | Out-Null; if(!(Test-Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Applets\Regedit')){ New-Item 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Applets\Regedit' -Force | Out-Null; Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Applets\Regedit' LastKey 'Computer\HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' }; Start-Process regedit; Start-Sleep 5; Place 'Registry Editor' 150 90 1400 780; WinShot regedit 'Registry Editor'; CloseWin 'Registry Editor' }
Step services { Start-Process services.msc; WaitWin '^Services'; Start-Sleep 3; Place '^Services' 150 90 1400 780; WinShot services '^Services'; CloseWin '^Services' }
Step eventvwr { Start-Process eventvwr.msc '/c:System'; WaitWin 'Event Viewer'; Start-Sleep 8; Place 'Event Viewer' 100 60 1560 860; Start-Sleep 2; WinShot eventvwr 'Event Viewer'; CloseWin 'Event Viewer' }
Step diskmgmt { Start-Process diskmgmt.msc; WaitWin 'Disk Management'; Start-Sleep 4; Place 'Disk Management' 150 90 1400 780; WinShot diskmgmt 'Disk Management'; CloseWin 'Disk Management' }
Step envvars { Start-Process rundll32 'sysdm.cpl,EditEnvironmentVariables'; Start-Sleep 4; WinShot envvars 'Environment Variables'; CloseWin 'Environment Variables' }
foreach($s in @('apps','appsfeatures'),@('mouse','mousetouchpad'),@('display','display'),@('lang','regionlanguage'),@('privacy','privacy'),@('startup','startupapps'),@('storage','storagesense')){ Step "settings $($s[0])" { Start-Process "ms-settings:$($s[1])"; Start-Sleep 6; Place '^Settings' 150 60 1400 860; Start-Sleep 1; WinShot "set-$($s[0])" '^Settings' } }
CloseWin '^Settings'
Step terminal { Start-Process powershell -ArgumentList '-NoLogo','-NoProfile','-NoExit','-Command',"cd $P; `$host.UI.RawUI.WindowTitle='PowerShell'; cls"; Start-Sleep 7; [U]::Wins() | select -First 4; Tidy; Place 'PowerShell' 150 90 1400 780; Send 'Get-ChildItem -Force{ENTER}'; Send 'Get-Service | Select-Object -First 4{ENTER}'; Start-Sleep 3; Shot terminal; Send 'cls{ENTER}'; Send 'winget search jq{ENTER}'; Start-Sleep 12; Shot winget; CloseWin 'PowerShell' }
Step notepad { Start-Process notepad; Start-Sleep 6; [U]::Wins() | select -First 4; Place 'Notepad' 150 90 1300 780; Send 'hello'; Send '^s'; Start-Sleep 4; Shot saveas; Keys 27; Start-Sleep 1; Shot notepad }
Step alttab { Start-Process explorer $P; Start-Sleep 3; Start-Process regedit; Start-Sleep 3; [U]::keybd_event(18,0,0,0); Start-Sleep -Milliseconds 200; [U]::keybd_event(9,0,0,0); [U]::keybd_event(9,0,2,0); Start-Sleep 2; Shot alttab; [U]::keybd_event(27,0,0,0); [U]::keybd_event(27,0,2,0); [U]::keybd_event(18,0,2,0); Start-Sleep 1 }
Step taskview { Keys 91,9; Start-Sleep 3; Shot taskview; Keys 27; Start-Sleep 1 }
Step search { Keys 91,83; Start-Sleep 4; Send 'event viewer'; Start-Sleep 6; Shot search; Keys 27; Keys 27 }
Step snip { Keys 91,16,83; Start-Sleep 5; Shot snip0; Keys 13; Start-Sleep 4; Shot snip; Keys 27 }
Step recycle { Set-Content "$P\old-notes.md" x; $sh.NameSpace($P).ParseName('old-notes.md').InvokeVerb('delete'); Start-Sleep 3; [U]::Wins() | select -First 3; Start-Process explorer 'shell:RecycleBinFolder'; Start-Sleep 4; Place 'Recycle Bin' 150 90 1400 780; Shot recycle }
Step smartscreen { Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer' SmartScreenEnabled 'Warn' -ea 0; New-Item -ItemType Directory -Force C:\dl | Out-Null; Add-Type -TypeDefinition 'public class T{ public static void Main(){ System.Threading.Thread.Sleep(3000);} }' -OutputAssembly C:\dl\tool.exe -OutputType WindowsApplication; Set-Content C:\dl\tool.exe -Stream Zone.Identifier -Value "[ZoneTransfer]`r`nZoneId=3`r`nHostUrl=https://example.com/tool.exe"; Start-Process explorer C:\dl\tool.exe; Start-Sleep 8; [U]::Wins() | select -First 5; Shot smartscreen }
Stop-Transcript | Out-Null

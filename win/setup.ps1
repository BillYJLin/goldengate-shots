. .\win\lib.ps1
Start-Transcript wout\setup.txt | Out-Null
$pol='HKLM:\SOFTWARE\Policies\Microsoft\Windows\OOBE'; New-Item $pol -Force | Out-Null; Set-ItemProperty $pol DisablePrivacyExperience 1 -Type DWord
foreach($l in [U]::Wins()){ $p=$l.Split('|'); "$l [$((Get-Process -Id ([U]::Pid([long]$p[0])) -ea 0).ProcessName)]" }
$oo='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\OOBE'; 'before:'; Get-ItemProperty $oo | Out-String
Remove-ItemProperty $oo LaunchUserOOBE -ea 0; foreach($n in 'SkipMachineOOBE','SkipUserOOBE','PrivacyConsentStatus'){ Set-ItemProperty $oo $n 1 -Type DWord }; Set-ItemProperty $oo DisablePrivacyExperience 1 -Type DWord
Get-Process | ?{ $_.ProcessName -match 'WWAHost|CloudExperienceHost|OOBE|SystemProperties|FirstLogonAnim|msoobe' } | %{ "kill $($_.ProcessName)"; Stop-Process -Id $_.Id -Force -ea 0 }
$m=New-Object U+DEVMODE; $m.dmSize=[Runtime.InteropServices.Marshal]::SizeOf($m); $i=0
while([U]::EnumDisplaySettings([NullString]::Value,$i,[ref]$m)){ if($m.w -eq 1920 -and $m.h -eq 1080){ $m.dmFields=0x180000; "mode $([U]::ChangeDisplaySettings([ref]$m,0))"; break }; $i++ }
Start-Sleep 3; "dpi $([U]::Dpi(2))"; Start-Sleep 3; "dpi $([U]::Dpi(-99))"
Copy-Item assets\wall.jpg C:\wall.jpg; [void][U]::SystemParametersInfo(20,0,'C:\wall.jpg',3)
$k='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
Set-ItemProperty $k LaunchTo 1; Set-ItemProperty $k HideFileExt 1; Set-ItemProperty $k Hidden 2; Set-ItemProperty $k ShowTaskViewButton 0 -ea 0
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' SearchboxTaskbarMode 1 -Type DWord -ea 0
Set-TimeZone 'Taipei Standard Time'; Set-Culture zh-TW; Set-WinUserLanguageList en-US,zh-TW -Force -ea 0; Get-ScheduledTask -ea 0 | ?{ ($_.Actions.Execute -join ' ') -match 'wsl' } | %{ "wsl task $($_.TaskName)"; Disable-ScheduledTask $_ | Out-Null }; Get-CimInstance Win32_Process -Filter "Name='wsl.exe'" | %{ $_.CommandLine; (Get-Process -Id $_.ParentProcessId -ea 0).ProcessName }
$P='C:\Users\you\source\repos\shop-api'; 'src','tests','docs','scripts' | %{ New-Item -ItemType Directory -Force "$P\$_" | Out-Null }
'{ "Logging": {} }' | Set-Content "$P\appsettings.json"; '# shop-api' | Set-Content "$P\README.md"; 'DB_HOST=localhost' | Set-Content "$P\.env"; 'bin/' | Set-Content "$P\.gitignore"
(Get-Item "$P\.env").Attributes='Hidden'; (Get-Item "$P\.gitignore").Attributes='Hidden'
Set-Content "$P\src\OrderService.cs" 'public class OrderService { }'; fsutil file createnew "$P\app.log" 40000000
foreach($d in 'A','B'){ New-Item -ItemType Directory -Force "C:\Users\you\Desktop\$d\Photos" | Out-Null }
foreach($n in 2,3){ Copy-Item assets\wall.jpg "C:\Users\you\Desktop\A\Photos\$n.jpg" }; foreach($n in 1,2){ Copy-Item assets\wall.jpg "C:\Users\you\Desktop\B\Photos\$n.jpg" }
Remove-Item "$env:PUBLIC\Desktop\*","$env:USERPROFILE\Desktop\*" -Force -Recurse -ea 0
Stop-Process -Name explorer -Force; Start-Sleep 6; if(!(Get-Process explorer -ea 0)){ Start-Process explorer }; Start-Sleep 8; Tidy; [U]::Wins(); (Get-Process | select -Expand ProcessName -Unique) -join ' '; Shot setup
Stop-Transcript | Out-Null

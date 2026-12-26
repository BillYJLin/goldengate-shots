. .\win\lib.ps1
Start-Transcript wout\setup.txt | Out-Null
# 收掉首次使用畫面和主控台視窗
Get-Process | ?{ $_.ProcessName -match 'WWAHost|CloudExperienceHost|UserOOBEBroker|OOBE|SystemPropertiesAdvanced|SystemPropertiesComputerName|SystemPropertiesPerformance' } | %{ "stop $($_.ProcessName)"; Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue }
foreach($l in [U]::Wins()){ $p=$l.Split('|'); if($p[2] -eq 'ConsoleWindowClass'){ [void][U]::ShowWindow([IntPtr][long]$p[0],0) } }
$m=New-Object U+DEVMODE; $m.dmSize=[Runtime.InteropServices.Marshal]::SizeOf($m); $i=0; $seen=@()
while([U]::EnumDisplaySettings([NullString]::Value,$i,[ref]$m)){ $seen+="$($m.w)x$($m.h)"; $i++ }; ($seen | select -Unique) -join ' '
foreach($t in '2560x1600','2560x1440','1920x1200','1920x1080','1600x1200','1600x900'){ if($seen -contains $t){ $j=[array]::IndexOf($seen,$t); [void][U]::EnumDisplaySettings([NullString]::Value,$j,[ref]$m); $m.dmFields=0x180000; "set $t -> $([U]::ChangeDisplaySettings([ref]$m,0))"; break } }
Start-Sleep 3; "dpi $([U]::Dpi(99))"; Start-Sleep 3; "dpi $([U]::Dpi(-99))"
Copy-Item assets\wall.jpg C:\wall.jpg; [void][U]::SystemParametersInfo(20,0,'C:\wall.jpg',3)
$k='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
Set-ItemProperty $k LaunchTo 1; Set-ItemProperty $k ShowTaskViewButton 0 -ea 0; Set-ItemProperty $k HideFileExt 1
$P='C:\Users\you\source\repos\shop-api'; 'src','tests','docs','scripts' | %{ New-Item -ItemType Directory -Force "$P\$_" | Out-Null }
'{ "Logging": {} }' | Set-Content "$P\appsettings.json"; '# shop-api' | Set-Content "$P\README.md"; 'DB_HOST=localhost' | Set-Content "$P\.env"
Set-Content "$P\src\OrderService.cs" 'public class OrderService { }'
'C:\demo\Downloads\Photos','C:\demo\Documents\Photos' | %{ New-Item -ItemType Directory -Force $_ | Out-Null }
Copy-Item assets\wall.jpg C:\demo\Downloads\Photos\2.jpg; Copy-Item assets\wall.jpg C:\demo\Downloads\Photos\3.jpg; Copy-Item assets\wall.jpg C:\demo\Documents\Photos\1.jpg; Copy-Item assets\wall.jpg C:\demo\Documents\Photos\2.jpg
Set-WinUILanguageOverride -Language zh-TW -ea 0
$sw=[Diagnostics.Stopwatch]::StartNew(); try{ $job=Start-Job { Install-Language zh-TW -ExcludeFeatures }; if(Wait-Job $job -Timeout 420){ Receive-Job $job } else { 'lang timeout'; Stop-Job $job } }catch{ $_ }; "lang $($sw.Elapsed)"
New-ItemProperty 'HKCU:\Control Panel\Desktop' PreferredUILanguages -PropertyType MultiString -Value @('zh-TW') -Force | Out-Null
Set-WinUserLanguageList zh-TW,en-US -Force -ea 0; Set-Culture zh-TW -ea 0
Get-InstalledLanguage | ft | Out-String
Stop-Process -Name explorer -Force; Start-Sleep 6; if(!(Get-Process explorer -ea 0)){ Start-Process explorer }; Start-Sleep 5
Stop-Transcript | Out-Null

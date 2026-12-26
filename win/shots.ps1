. .\win\lib.ps1
Start-Transcript wout\log.txt | Out-Null
Get-ComputerInfo OsName,OsVersion,OsBuildNumber,OsDisplayVersion,OsArchitecture | fl | Out-String
whoami; "session $((Get-Process -Id $PID).SessionId)"; query user
$m=New-Object U+DEVMODE; $m.dmSize=[Runtime.InteropServices.Marshal]::SizeOf($m); $i=0; $seen=@{}; while([U]::EnumDisplaySettings($null,$i,[ref]$m)){ $seen["$($m.w)x$($m.h)"]=1; $i++ }; ($seen.Keys | sort) -join ' '
"dpi $([U]::Dpi(-99))"
[U]::Wins()
Shot w0
Start-Process explorer 'C:\'; Start-Sleep 6; [U]::Wins(); Shot w1
Start-Process regedit; Start-Sleep 4; Shot w2
Get-WinUserLanguageList | select LanguageTag; Get-InstalledLanguage
Stop-Transcript | Out-Null

. .\win\lib.ps1
Start-Transcript wout\log.txt | Out-Null
"culture $((Get-UICulture).Name) dpi $([U]::Dpi(-99))"; $b=[System.Windows.Forms.SystemInformation]::VirtualScreen; "$b"
[U]::Wins(); Shot desk
$P='C:\Users\you\source\repos\shop-api'
Start-Process explorer $P; Start-Sleep 5; [U]::Wins(); Shot explorer
Start-Process taskmgr; Start-Sleep 6; [U]::Wins(); Shot taskmgr
Start-Process regedit; Start-Sleep 4; Shot regedit
Start-Process services.msc; Start-Sleep 6; Shot services
Start-Process eventvwr.msc; Start-Sleep 10; Shot eventvwr
Start-Process control 'folders'; Start-Sleep 4; Shot folderopts
Start-Process rundll32 'sysdm.cpl,EditEnvironmentVariables'; Start-Sleep 4; Shot envvars
Start-Process ms-settings:appsfeatures; Start-Sleep 8; Shot apps
[U]::Wins(); Get-Command wt,code -ea 0 | select Name,Source
Stop-Transcript | Out-Null

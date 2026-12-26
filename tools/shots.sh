#!/bin/zsh
source tools/lib.sh; exec > >(tee $O/log.txt) 2>&1
P=~/Developer/shop-api
defaults write com.apple.finder ShowPathbar -bool true; defaults write com.apple.finder ShowStatusBar -bool true; killall Finder; sleep 4

step tile-menu; fgo $P "260,120,1160,600" "list view"; se 'tell process "Finder" to click menu bar item "視窗" of menu bar 1' ; sleep 1; ui move 380 156; sleep .5; ui move 404 157; sleep 1.5; r tile-menu 0 0 1000 640; key 53; key 53; key 53
step quicklook; osascript -e "tell application \"Finder\" to select (POSIX file \"$P/README.md\" as alias)"; sleep 1; key 49; sleep 4; /tmp/win | head -5; r quicklook 200 40 1040 760; key 49; sleep 1

step merge; osascript -e 'tell application "Finder"' -e 'close every window' -e 'open (POSIX file "/Users/runner/Desktop/A" as alias)' -e 'delay 1' -e 'set bounds of front window to {160,160,660,460}' -e 'set current view of front window to icon view' -e 'make new Finder window to (POSIX file "/Users/runner/Desktop/B" as alias)' -e 'delay 1' -e 'set bounds of front window to {740,160,1240,460}' -e 'set current view of front window to icon view' -e 'end tell'; sleep 2
echo 直接拖; ui drag 384 255 1130 350; sleep 3; r merge-1 120 110 1180 560; /tmp/win | head -4; key 53; sleep 1
echo 按 Option 拖; ui drag 384 255 1130 350 opt; sleep 3; r merge-2 120 110 1180 560; /tmp/win | head -4; key 53; sleep 1; ls ~/Desktop/A/照片 ~/Desktop/B/照片

step file-menu; fgo $P/docs "260,120,1160,600" "list view"; ui click 480 205; sleep .5; ui rclick 480 205; sleep 1.5; r file-menu 240 100 1000 760; key 53; key 53
step save-dialog; echo hello > ~/Desktop/note.txt; open -a TextEdit ~/Desktop/note.txt; sleep 4; /tmp/win | head -4; menuitems TextEdit 檔案; typ s "command down, shift down"; sleep 3; r save-0 200 40 1040 760; /tmp/win | head -4; key 53; sleep 1
echo "--- 關掉視窗後 App 還在"; typ w "command down"; sleep 1.5; r textedit-nowindow 0 0 1440 900; osascript -e 'tell application "System Events" to get name of every process whose background only is false'; osascript -e 'quit app "TextEdit"'

step settings
sys "Keyboard-Settings.extension" set-keyboard; sys "Mouse-Settings.extension" set-mouse; sys "Trackpad-Settings.extension" set-trackpad
sys "settings.PrivacySecurity.extension" set-privacy; sys "LoginItems-Settings.extension" set-login; sys "SystemProfiler.AboutExtension" set-about; sys "settings.Storage" set-storage; sys "Desktop-Settings.extension" set-dock; sys "Time-Machine-Settings.extension" set-tm; sys "Displays-Settings.extension" set-display
se 'tell process "System Settings" to get name of every window'; osascript -e 'quit app "System Settings"'

step activity; open -a "Activity Monitor"; sleep 6; se 'tell process "Activity Monitor" to set position of window 1 to {240,90}'; se 'tell process "Activity Monitor" to set size of window 1 to {960,620}'; sleep 5; w activity 活動監視器; osascript -e 'quit app "Activity Monitor"'
step console; open -a Console; sleep 6; r console 0 0 1440 900; osascript -e 'quit app "Console"'
step diskutil; open -a "Disk Utility"; sleep 6; w diskutil 磁碟工具程式; osascript -e 'quit app "Disk Utility"'
step keychain; open -a Passwords; sleep 4; w passwords 密碼; osascript -e 'quit app "Passwords"'
step terminal; open -a Terminal $P; sleep 4; osascript -e 'tell application "Terminal" to set bounds of front window to {260,120,1160,620}'; typ 'ls -la'; key 36; sleep 1; w terminal 終端機
step mission; open $P; sleep 2; key 126 "control down"; sleep 2.5; r mission 0 0 1440 900; key 53; sleep 1
step apptab; r desktop 0 0 1440 900
step spotlight; killall Siri Spotlight; sleep 4; key 49 "command down"; sleep 3; r spot-0 200 60 1040 640; /tmp/win | head -4
step shot-toolbar; key 53; key 23 "command down, shift down"; sleep 3; r shot-toolbar 0 0 1440 900; key 53

#!/bin/zsh
source tools/lib.sh; exec > >(tee $O/log.txt) 2>&1
P=~/Developer/shop-api; sudo scutil --set ComputerName MacBook-Pro; sudo scutil --set LocalHostName MacBook-Pro; sudo scutil --set HostName MacBook-Pro; sudo chsh -s /bin/zsh runner
printf "PROMPT='%%n@%%m %%1~ %%# '\n" > ~/.zshrc; touch ~/.hushlogin
defaults write com.apple.finder ShowPathbar -bool true; defaults write com.apple.finder ShowStatusBar -bool true; defaults write -g NSNavPanelExpandedStateForSaveMode -bool true; killall Finder; sleep 4
(HOMEBREW_NO_AUTO_UPDATE=1 brew install --cask visual-studio-code > /tmp/code.txt 2>&1; brew install cliclick > /tmp/cc.txt 2>&1) &
closeall() { osascript -e 'tell application "Finder" to close every window' >/dev/null 2>&1 }
two() { osascript -e 'tell application "Finder"' -e 'activate' -e 'close every window' -e 'open (POSIX file "/Users/runner/Desktop/A" as alias)' -e 'delay 1' -e 'set bounds of front window to {160,160,660,460}' -e 'set current view of front window to icon view' -e 'make new Finder window to (POSIX file "/Users/runner/Desktop/B" as alias)' -e 'delay 1' -e 'set bounds of front window to {740,160,1240,460}' -e 'set current view of front window to icon view' -e 'end tell'; sleep 2 }
setwin() { se 'tell process "System Settings" to set position of window 1 to {330, 70}'; se 'tell process "System Settings" to set size of window 1 to {740, 700}'; sleep 1; }

step close; rm -rf ~/Library/Saved\ Application\ State/com.apple.TextEdit.savedState; echo '會議紀錄' > ~/Desktop/note.txt; open -a TextEdit ~/Desktop/note.txt; sleep 4; se 'tell process "TextEdit" to set position of window 1 to {420,220}'; se 'tell process "TextEdit" to set size of window 1 to {600,360}'; sleep 1; r close-1 0 0 1440 900; typ w "command down"; sleep 1.5; r close-2 0 0 1440 900
step save; typ n "command down"; sleep 1.5; se 'tell process "TextEdit" to set position of window 1 to {420,110}'; typ hello; typ s "command down"; sleep 3; r save-1 200 40 1040 760; typ g "command down, shift down"; sleep 2; typ "~/Dev"; sleep 1.5; r save-2 200 40 1040 760; key 53; sleep .6; key 53; sleep .6; pkill -9 TextEdit; rm -rf ~/Library/Saved\ Application\ State/com.apple.TextEdit.savedState

step merge; two; ui click 384 255; sleep .5; typ c "command down"; sleep .8; ui click 1100 330; sleep .8; typ v "command down"; sleep 3; r merge-paste 120 110 1180 560; /tmp/win | grep Finder; key 53; sleep 1
step column; fgo $P/src "260,120,1160,600" "column view"; w column Finder
step info; osascript -e "tell application \"Finder\" to select (POSIX file \"$P/appsettings.json\" as alias)"; typ i "command down"; sleep 2; se 'tell process "Finder" to set position of window 1 to {560,60}'; sleep 1; r info 460 30 520 820; typ w "command down"
step trash; echo x > $P/old-notes.md; osascript -e "tell application \"Finder\" to delete (POSIX file \"$P/old-notes.md\" as alias)"; closeall; osascript -e 'tell application "Finder"' -e 'activate' -e 'open trash' -e 'delay 1' -e 'set bounds of front window to {260,120,1160,600}' -e 'set current view of front window to list view' -e 'end tell'; sleep 2; ui rclick 480 205; sleep 1.5; r trash 240 100 1000 640; key 53; key 53
step tile; fgo $P "260,120,1160,600" "list view"; se 'tell process "Finder" to click menu bar item "視窗" of menu bar 1'; sleep 1; ui move 380 156; sleep .5; ui move 404 157; sleep 1.5; r tile-menu 0 0 1000 640; key 53; key 53; key 53
step pathbar; ui rclick 640 552; sleep 1.5; r pathbar-menu 240 100 1000 700; key 53; key 53
step shot-toolbar; key 23 "command down, shift down"; sleep 3; r shot-toolbar 0 0 1440 900; key 53; sleep 1

step terminal; closeall; open -a Terminal $P; sleep 4; se 'tell process "Terminal" to set position of window 1 to {300,120}'; se 'tell process "Terminal" to set size of window 1 to {760,440}'; for c in 'brew install jq' 'which jq; jq --version'; do typ "$c"; key 36; sleep 9; done; ui move 1430 890; w brew 終端機
step mission; open $P; open -a Safari; sleep 5; open -a TextEdit ~/Desktop/note.txt; sleep 3; se 'tell process "TextEdit" to set position of window 1 to {60,420}'; key 126 "control down"; sleep 2.5; r mission 0 0 1440 900; key 53; sleep 1
step cmdtab; closeall; se 'tell process "Safari" to click button 1 of window 1'; cp tools/ct.swift /tmp/ct.swift; swiftc /tmp/ct.swift -o /tmp/ct; osascript -e 'tell application "Terminal" to close every window'; /tmp/ct $O/cmdtab.png; sleep 1; osascript -e 'quit app "Safari"'; pkill -9 TextEdit
step forcequit; key 53 "command down, option down"; sleep 2; r forcequit 300 150 840 560; /tmp/win | head -4; key 53; typ w "command down"

step input; pane "Keyboard-Settings.extension" 5; setwin; ui click 976 346; sleep 2; ui click 428 627; sleep 1.5; r modkeys 200 40 1040 780; key 53; sleep 1; ui click 991 447; sleep 2.5; r input 200 40 1040 780; key 53; sleep 1
step intel; pane "SystemProfiler.AboutExtension" 5; setwin; ui click 1001 680; sleep 4; r intel 200 40 1040 780; key 53; osascript -e 'quit app "System Settings"'
step spotlight; key 49 "command down"; sleep 3; ui click 720 540; sleep 2; r spot-1 200 60 1040 640; typ "appsettings"; sleep 3; r spot-2 200 60 1040 640; key 53; sleep .5; key 53; sleep .5; key 49 "command down"; sleep 1.5; key 21 "command down"; sleep 2; r spot-3 200 60 1040 640; key 53; key 53

step gatekeeper; mkdir -p /tmp/g/小工具.app/Contents/MacOS; printf '#!/bin/sh\nsleep 60\n' > /tmp/g/小工具.app/Contents/MacOS/tool; chmod +x /tmp/g/小工具.app/Contents/MacOS/tool
printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleExecutable</key><string>tool</string><key>CFBundleIdentifier</key><string>com.example.tool</string><key>CFBundleName</key><string>小工具</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>' > /tmp/g/小工具.app/Contents/Info.plist
cp -R /tmp/g/小工具.app ~/Downloads/; xattr -w com.apple.quarantine "0081;$(printf %x $(date +%s));Safari;$(uuidgen)" ~/Downloads/小工具.app; (open ~/Downloads/小工具.app &) ; sleep 7; /tmp/win | head -6; r gate-1 300 150 840 560; key 53; sleep 2; r gate-1b 300 150 840 560; key 36; sleep 1
pane "settings.PrivacySecurity.extension" 5; setwin; ui move 860 500; for i in {1..25}; do se 'key code 121' >/dev/null; done; sleep 1; r gate-2 200 40 1040 780; key 119; sleep 1; r gate-3 200 40 1040 780; osascript -e 'quit app "System Settings"'

step tcc; printf 'import AppKit\nlet a = NSApplication.shared; a.setActivationPolicy(.regular)\nDispatchQueue.global().async { _ = try? FileManager.default.contentsOfDirectory(atPath: NSHomeDirectory() + "/Documents") }\na.run()\n' > /tmp/t.swift
mkdir -p /tmp/t/記帳小幫手.app/Contents/MacOS; swiftc /tmp/t.swift -o /tmp/t/記帳小幫手.app/Contents/MacOS/t; sed 's/<string>tool/<string>t/;s/com.example.tool/com.example.t/;s/小工具/記帳小幫手/' /tmp/g/小工具.app/Contents/Info.plist > /tmp/t/記帳小幫手.app/Contents/Info.plist; codesign -s - -f /tmp/t/記帳小幫手.app; (open /tmp/t/記帳小幫手.app &); sleep 7; /tmp/win | head -6; r tcc 300 150 840 560; key 53; pkill -x t

step vscode; tail -2 /tmp/code.txt; (open -a "Visual Studio Code" $P &); sleep 14; /tmp/win | grep -i code; se 'tell process "Code" to set position of window 1 to {200,60}'; se 'tell process "Code" to set size of window 1 to {1040,720}'; sleep 1; r code-1 180 40 1080 780; typ p "command down, shift down"; sleep 1.5; typ "split editor"; sleep 1.5; r code-2 180 40 1080 780; key 53; key 53
step drag; tail -1 /tmp/cc.txt; osascript -e 'quit app "Visual Studio Code"'; two; cliclick -w 60 -e 200 kd:alt dd:384,255 dm:420,270 dm:600,300 dm:900,330 dm:1100,340 w:900 du:1100,340 ku:alt; sleep 3; r merge-opt 120 110 1180 560; key 53; sleep 1; cliclick -w 60 -e 200 dd:384,255 dm:420,270 dm:600,300 dm:900,330 dm:1100,340 w:900 du:1100,340; sleep 3; r merge-plain 120 110 1180 560; key 53

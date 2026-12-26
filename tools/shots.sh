#!/bin/zsh
source tools/lib.sh; exec > >(tee $O/log.txt) 2>&1
P=~/Developer/shop-api; sudo scutil --set ComputerName MacBook-Pro; sudo scutil --set LocalHostName MacBook-Pro; sudo scutil --set HostName MacBook-Pro; sudo chsh -s /bin/zsh runner
printf "PROMPT='%%n@%%m %%1~ %%# '\n" > ~/.zshrc; touch ~/.hushlogin
defaults write com.apple.finder ShowPathbar -bool true; defaults write com.apple.finder ShowStatusBar -bool true; defaults write -g NSNavPanelExpandedStateForSaveMode -bool true; killall Finder; sleep 4
(HOMEBREW_NO_AUTO_UPDATE=1 brew install --cask visual-studio-code > /tmp/code.txt 2>&1; brew install cliclick > /tmp/cc.txt 2>&1) &
BG=$!
closeall() { osascript -e 'tell application "Finder" to close every window' >/dev/null 2>&1 }
two() { osascript -e 'tell application "Finder"' -e 'activate' -e 'close every window' -e 'open (POSIX file "/Users/runner/Desktop/A" as alias)' -e 'delay 1' -e 'set bounds of front window to {160,160,660,460}' -e 'set current view of front window to icon view' -e 'make new Finder window to (POSIX file "/Users/runner/Desktop/B" as alias)' -e 'delay 1' -e 'set bounds of front window to {740,160,1240,460}' -e 'set current view of front window to icon view' -e 'end tell'; sleep 2 }
setwin() { se 'tell process "System Settings" to set position of window 1 to {330, 70}'; se 'tell process "System Settings" to set size of window 1 to {740, 700}'; sleep 1; }


fill() { rm -rf ~/Desktop/A/* ~/Desktop/B/*; mkdir -p ~/Desktop/A/照片 ~/Desktop/B/照片; for i in ${=1}; do echo "A$i 新" > ~/Desktop/A/照片/$i.txt; done; for i in ${=2}; do echo "B$i 舊" > ~/Desktop/B/照片/$i.txt; touch -t 202601010000 ~/Desktop/B/照片/$i.txt; done; two }
box() { /tmp/win | awk -F'\t' '$2=="Finder" && $3!="A" && $3!="B" {split($4,q,","); if (q[4]<330 && q[3]<520) {print $4 "," $3; exit}}' }
dlg() { local b=$(box); [[ -z $b ]] && { echo "  （沒有對話框）"; return }; echo "  對話框 $b"; osascript -e 'tell application "System Events" to tell process "Finder"' -e 'set o to ""' -e 'repeat with e in (entire contents of window 1)' -e 'try' -e 'set c to class of e as text' -e 'if c is "static text" then set o to o & (value of e) & " "' -e 'if c is "button" then set o to o & "[" & (description of e) & "/" & (title of e) & "] "' -e 'end try' -e 'end repeat' -e 'return o' -e 'end tell' 2>&1 | cut -c1-400 }
press() { local b=$(box); [[ -z $b ]] && { echo "  沒有對話框可按"; return 1 }; local q=(${(s:,:)b}) dx; local two_=0; (( q[4] < 130 )) && [[ $1 != 好 ]] && two_=1; case $1 in 合併|好) dx=55;; 取代) dx=149;; 停止) dx=244;; esac; (( two_ )) && dx=$((dx-94)); ui click $((q[1]+q[3]-dx)) $((q[2]+q[4]-22)); sleep 1; echo "  按了$1" }
state() { echo "  A: $(cd ~/Desktop/A 2>/dev/null; find . -name '*.txt' | sort | xargs cat | tr '\n' ' ')｜B: $(cd ~/Desktop/B; find . -name '*.txt' | sort | xargs cat | tr '\n' ' ')" }
cc() { cliclick -w 60 -e 200 "$@" }
paste_() { ui click 384 255; sleep .5; typ c "command down"; sleep .8; ui click 1100 330; sleep .8; typ v "$1"; sleep 3 }
wait $BG; tail -1 /tmp/cc.txt

step merge
where_old() { echo "  舊的 1.txt 在哪：$(find ~/Desktop ~/.Trash /private/var/folders -type f -name 1.txt 2>/dev/null | tr '\n' ' ')（空白＝哪裡都沒有）"; }
drag_() { cc dd:384,255 dm:420,270 dm:600,300 dm:900,330 dm:1100,340 w:900 du:1100,340; sleep 3 }
echo "【2】直接拖＝搬移，按取代，再 ⌘Z"; fill "3 4" "1 2"; drag_; dlg; press 取代; sleep 2; state; where_old; typ z "command down"; sleep 3; dlg; state; where_old; key 53
echo "【6】⌘C ⌘V，按取代，再 ⌘Z"; fill "3 4" "1 2"; paste_ "command down"; press 取代; sleep 2; state; where_old; typ z "command down"; sleep 3; dlg; state; where_old; key 53
echo "【1】⌘C ⌘V，按合併，再 ⌘Z"; mkdir -p ~/Desktop/B/照片; fill "3 4" "1 2"; paste_ "command down"; press 合併; sleep 2; state; typ z "command down"; sleep 3; dlg; state; key 53
echo "【4】⌥ 拖，來源較舊"; fill "2 3" "1 2"; touch -t 202501010000 ~/Desktop/A/照片/*.txt; cc kd:alt dd:384,255 dm:420,270 dm:600,300 dm:900,330 dm:1100,340 w:900 du:1100,340 ku:alt; sleep 3; r merge-opt-older 120 110 1180 560; press 合併; sleep 2; state
echo "【5】⌘C ⌥⌘V 搬移"; sleep 5; fill "3 4" "1 2"; sleep 2; paste_ "command down, option down"; dlg; r merge-cutpaste 120 110 1180 560; press 停止; key 53; sleep 1; state
echo "【10】拖到另一顆磁碟＝拷貝"; hdiutil create -size 60m -fs APFS -volname USB /tmp/usb.dmg >/dev/null; hdiutil attach /tmp/usb.dmg >/dev/null; fill "3 4" "1 2"; cp -R ~/Desktop/B/照片 /Volumes/USB/; osascript -e 'tell application "Finder"' -e 'set target of front window to (POSIX file "/Volumes/USB" as alias)' -e 'end tell'; sleep 2; drag_; dlg; r merge-usb 120 110 1180 560; press 合併; sleep 2; ls /Volumes/USB/照片; key 53; sleep 1

step trash; closeall; echo x > $P/old-notes.md; osascript -e "tell application \"Finder\" to delete (POSIX file \"$P/old-notes.md\" as alias)"; osascript -e 'tell application "Finder"' -e 'activate' -e 'open trash' -e 'delay 1' -e 'set bounds of front window to {260,120,1160,600}' -e 'set current view of front window to list view' -e 'end tell'; sleep 2; ui click 480 253; sleep .5; ui rclick 480 253; sleep 1.5; r trash 240 100 1000 640; key 53; key 53
step vscode; xattr -dr com.apple.quarantine "/Applications/Visual Studio Code.app"; mkdir -p ~/Library/Application\ Support/Code/User; echo '{"workbench.startupEditor":"none","security.workspace.trust.enabled":false,"telemetry.telemetryLevel":"off","window.commandCenter":true,"chat.disableAIFeatures":true,"extensions.ignoreRecommendations":true,"window.newWindowDimensions":"default"}' > ~/Library/Application\ Support/Code/User/settings.json; (open -a "Visual Studio Code" $P $P/src/OrderService.cs &); sleep 20; /tmp/win | grep -i code | head -3; se 'tell process "Code" to set position of window 1 to {200,60}'; se 'tell process "Code" to set size of window 1 to {1040,720}'; sleep 2; r code-1 180 40 1080 780; typ p "command down, shift down"; sleep 2; typ "terminal"; sleep 2; r code-2 180 40 1080 780; key 53; key 53; osascript -e 'quit app "Visual Studio Code"'
step tcc; pl() { printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleExecutable</key><string>%s</string><key>CFBundleIdentifier</key><string>com.example.%s</string><key>CFBundleName</key><string>%s</string><key>CFBundlePackageType</key><string>APPL</string><key>NSContactsUsageDescription</key><string>用來帶入收款人姓名</string><key>NSCameraUsageDescription</key><string>用來掃描發票</string></dict></plist>' $1 $1 $2 }
printf 'import AppKit\nimport Contacts\nlet a = NSApplication.shared; a.setActivationPolicy(.regular)\nDispatchQueue.main.asyncAfter(deadline: .now() + 1) { a.activate(ignoringOtherApps: true); CNContactStore().requestAccess(for: .contacts) { ok, e in print(ok, e as Any); fflush(stdout) } }\na.run()\n' > /tmp/t.swift
B=~/Applications/記帳小幫手.app; mkdir -p $B/Contents/MacOS; swiftc /tmp/t.swift -o $B/Contents/MacOS/t; pl t 記帳小幫手 > $B/Contents/Info.plist; codesign -s - -f $B; (open --stdout /tmp/t.out --stderr /tmp/t.out $B &); sleep 8; cat /tmp/t.out; /tmp/win | head -6; r tcc 300 150 840 560; q=(${(s:,:)$(/tmp/win | awk -F'\t' '$2=="UserNotificationCenter"{print $4; exit}')}); ui click $((q[1]+q[3]*27/100)) $((q[2]+q[4]*87/100)); sleep 1; cat /tmp/t.out; pkill -x t
step gatekeeper; G=~/Downloads/小工具.app; mkdir -p $G/Contents/MacOS; printf '#!/bin/sh\nsleep 60\n' > $G/Contents/MacOS/tool; chmod +x $G/Contents/MacOS/tool; pl tool 小工具 > $G/Contents/Info.plist
xattr -w com.apple.quarantine "0081;$(printf %x $(date +%s));Safari;$(uuidgen)" $G; (open $G &) ; sleep 7; r gate-1 300 150 840 560; q=(${(s:,:)$(/tmp/win | awk -F'\t' '$2=="CoreServicesUIAgent"{print $4; exit}')}); echo $q; ui click $((q[1]+q[3]/2)) $((q[2]+q[4]*89/100)); sleep 2; /tmp/win | grep CoreServ
pane "settings.PrivacySecurity.extension" 5; setwin; ui scroll 860 500 -80 60; sleep 1.5; r gate-2 200 40 1040 780; osascript -e 'quit app "System Settings"'

step extra; se 'tell appearance preferences to set dark mode to false'; pkill UserNotificationCenter; closeall; fgo /Applications "260,120,1160,600" "list view"; w applications Finder
closeall; printf 'export PATH="$HOME/bin:$PATH"\nexport ASPNETCORE_ENVIRONMENT=Development\n' > ~/.zprofile; pkill Terminal; sleep 2; open -a Terminal $P; sleep 4; se 'tell process "Terminal" to set position of window 1 to {300,120}'; se 'tell process "Terminal" to set size of window 1 to {760,440}'
typ clear; key 36; typ "cat ~/.zprofile"; key 36; sleep 1; typ "echo \$PATH | tr : '\\\\n' | head -4"; key 36; sleep 1; typ "echo \$ASPNETCORE_ENVIRONMENT"; key 36; sleep 1; w env 終端機
typ clear; key 36; typ "defaults read com.apple.finder | head -12"; key 36; sleep 1; typ "defaults read com.apple.finder ShowPathbar"; key 36; sleep 1; w defaults 終端機
typ clear; key 36; typ "launchctl print gui/501/com.apple.Finder | head -9"; key 36; sleep 1; typ "launchctl list | head -6"; key 36; sleep 2; w launchctl 終端機

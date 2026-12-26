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
dlg() { osascript -e 'tell application "System Events" to tell process "Finder"' -e 'set o to ""' -e 'repeat with w in windows' -e 'try' -e 'set o to o & (name of w) & " 〔" & (value of every static text of w as text) & "〕 " & (name of every button of w as text) & linefeed' -e 'end try' -e 'end repeat' -e 'return o' -e 'end tell' 2>&1 | grep -v '^[AB] ' }
press() { osascript -e 'tell application "System Events" to tell process "Finder"' -e 'repeat with w in windows' -e "if exists button \"$1\" of w then" -e "click button \"$1\" of w" -e 'return "按了"' -e 'end if' -e 'end repeat' -e 'return "沒有這顆按鈕"' -e 'end tell' 2>&1 }
state() { echo "  A: $(cd ~/Desktop/A 2>/dev/null; find . -name '*.txt' | sort | xargs cat | tr '\n' ' ')｜B: $(cd ~/Desktop/B; find . -name '*.txt' | sort | xargs cat | tr '\n' ' ')" }
cc() { cliclick -w 60 -e 200 "$@" }
paste_() { ui click 384 255; sleep .5; typ c "command down"; sleep .8; ui click 1100 330; sleep .8; typ v "$1"; sleep 3 }
wait $BG; tail -1 /tmp/cc.txt

step merge; echo "【1】⌘C ⌘V，內容不重複"; fill "3 4" "1 2"; paste_ "command down"; dlg; r merge-copy 120 110 1180 560; press 合併; sleep 2; state
echo "【2】直接拖（同磁碟＝搬移），內容不重複"; fill "3 4" "1 2"; cc dd:384,255 dm:420,270 dm:600,300 dm:900,330 dm:1100,340 w:900 du:1100,340; sleep 3; dlg; r merge-move 120 110 1180 560; press 取代; sleep 2; state; echo "  按 ⌘Z："; typ z "command down"; sleep 3; dlg; state; ls ~/.Trash
echo "【3】直接拖，有同名檔"; fill "2 3" "1 2"; cc dd:384,255 dm:420,270 dm:600,300 dm:900,330 dm:1100,340 w:900 du:1100,340; sleep 3; dlg; r merge-move-same 120 110 1180 560; press 停止; sleep 1; state
echo "【4】⌥ 拖，有同名檔"; fill "2 3" "1 2"; cc kd:alt dd:384,255 dm:420,270 dm:600,300 dm:900,330 dm:1100,340 w:900 du:1100,340 ku:alt; sleep 3; dlg; r merge-opt-same 120 110 1180 560; press 合併; sleep 2; state
echo "【5】⌘C ⌥⌘V 搬移，內容不重複"; fill "3 4" "1 2"; paste_ "command down, option down"; dlg; press 合併 || press 停止; sleep 2; state
echo "【6】⌘C ⌘V 後按取代，再 ⌘Z"; fill "3 4" "1 2"; paste_ "command down"; press 取代; sleep 2; state; typ z "command down"; sleep 3; dlg; r merge-undo 120 110 1180 560; state; ls ~/.Trash; key 53
echo "【7】兩個檔案同名"; fill "2" "2"; mv ~/Desktop/A/照片/2.txt ~/Desktop/A/報告.txt; mv ~/Desktop/B/照片/2.txt ~/Desktop/B/報告.txt; rm -r ~/Desktop/A/照片 ~/Desktop/B/照片; two; ui click 384 255; sleep .5; typ c "command down"; sleep .8; ui click 1100 380; sleep .8; typ v "command down"; sleep 3; dlg; r conflict-file 120 110 1180 560; press 停止; fill "3 4" "1 2"

step trash; closeall; rm -rf ~/.Trash/*; echo x > $P/old-notes.md; osascript -e "tell application \"Finder\" to delete (POSIX file \"$P/old-notes.md\" as alias)"; osascript -e 'tell application "Finder"' -e 'activate' -e 'open trash' -e 'delay 1' -e 'set bounds of front window to {260,120,1160,600}' -e 'set current view of front window to list view' -e 'end tell'; sleep 2; ui rclick 480 232; sleep 1.5; r trash 240 100 1000 640; key 53; key 53
step viewopts; fgo $P "260,120,1160,600" "list view"; typ j "command down"; sleep 2; /tmp/win | grep Finder; se 'tell process "Finder" to set position of window 1 to {1000,40}'; sleep 1; r view-options 240 30 1100 840; key 53; typ j "command down"
step console; closeall; open -a Console; sleep 6; se 'tell process "Console" to set position of window 1 to {200,100}'; se 'tell process "Console" to set size of window 1 to {1040,640}'; sleep 1; menuitems Console 動作; se 'tell process "Console" to click menu item 1 of menu 1 of menu bar item "動作" of menu bar 1'; sleep 5; r console-1 180 80 1080 680; osascript -e 'quit app "Console"'

step terminal; open -a Terminal $P; sleep 4; se 'tell process "Terminal" to set position of window 1 to {300,120}'; se 'tell process "Terminal" to set size of window 1 to {760,440}'; typ "brew install tree"; key 36; sleep 14; typ "tree -L 1"; key 36; sleep 2; ui move 1430 890; w brew 終端機
typ clear; key 36; typ "log show --last 1m --style compact --predicate 'process == \\\"Finder\\\"' | tail -12"; key 36; sleep 12; w logshow 終端機
step mission; osascript -e 'tell application "Finder" to close every window'; open $P; pane "Displays-Settings.extension" 4; open -a TextEdit ~/Desktop/note.txt 2>/dev/null || { echo 會議紀錄 > ~/Desktop/note.txt; open -a TextEdit ~/Desktop/note.txt }; sleep 3; se 'tell process "TextEdit" to set position of window 1 to {60,420}'; key 126 "control down"; sleep 2.5; r mission 0 0 1440 900; key 53; sleep 1; osascript -e 'quit app "System Settings"'
step close; closeall; pkill Terminal; se 'tell process "TextEdit" to set position of window 1 to {420,260}'; se 'tell process "TextEdit" to set size of window 1 to {600,330}'; osascript -e 'tell application "TextEdit" to activate'; sleep 1; r close-1 0 0 1440 900; typ w "command down"; sleep 1.5; r close-2 0 0 1440 900
step forcequit; key 53 "command down, option down"; sleep 2.5; /tmp/win | head -8; w forcequit loginwindow; key 13 "command down"

step input; pane "Keyboard-Settings.extension" 5; setwin; ui click 991 447; sleep 2.5; r input-0 200 40 1040 780; ui click 420 325; sleep 1.5; r input 200 40 1040 780; key 53; osascript -e 'quit app "System Settings"'
step vscode; (open -a "Visual Studio Code" $P &); sleep 9; r code-gate 300 150 840 560; se 'tell process "CoreServicesUIAgent" to get name of every button of window 1'; se 'tell process "CoreServicesUIAgent" to click button "打開" of window 1' | head -1; sleep 14; /tmp/win | grep -i code | head -3; se 'tell process "Code" to set position of window 1 to {200,60}'; se 'tell process "Code" to set size of window 1 to {1040,720}'; sleep 1; r code-1 180 40 1080 780; key 36; sleep 2; r code-1b 180 40 1080 780; typ p "command down, shift down"; sleep 1.5; typ "split editor"; sleep 1.5; r code-2 180 40 1080 780; key 53; key 53; osascript -e 'quit app "Visual Studio Code"'

step tcc; printf 'import AppKit\nlet a = NSApplication.shared; a.setActivationPolicy(.regular)\nlet w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 300, height: 120), styleMask: [.titled], backing: .buffered, defer: false); w.title = "記帳小幫手"; w.center(); w.makeKeyAndOrderFront(nil)\nDispatchQueue.global().asyncAfter(deadline: .now() + 1) { do { print(try FileManager.default.contentsOfDirectory(atPath: NSHomeDirectory() + "/Documents")) } catch { print(error) }; fflush(stdout) }\na.run()\n' > /tmp/t.swift
pl() { printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleExecutable</key><string>%s</string><key>CFBundleIdentifier</key><string>com.example.%s</string><key>CFBundleName</key><string>%s</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>' $1 $1 $2 }
B=~/Applications/記帳小幫手.app; mkdir -p $B/Contents/MacOS; swiftc /tmp/t.swift -o $B/Contents/MacOS/t; pl t 記帳小幫手 > $B/Contents/Info.plist; codesign -s - -f $B; (open --stdout /tmp/t.out --stderr /tmp/t.out $B &); sleep 8; pgrep -x t; cat /tmp/t.out; /tmp/win | head -8; r tcc 300 150 840 560; key 53; pkill -x t
sqlite3 "$HOME/Library/Application Support/com.apple.TCC/TCC.db" "select service,client,auth_value from access" 2>&1 | head -20

step spotlight; key 49 "command down"; sleep 3; ui click 720 554; sleep 2; key 53; key 53; sleep 1; key 49 "command down"; sleep 1.5; typ "appsettings"; sleep 4; r spot-2 200 60 1040 640; key 53; sleep .5; key 53; sleep .5; key 49 "command down"; sleep 1.5; key 21 "command down"; sleep 2; ui click 775 439; sleep 1; key 53; key 53; sleep .5; for c in 'dotnet test --filter Category=Smoke' 'https://learn.microsoft.com/dotnet/' '會議室改到 7 樓'; do echo -n "$c" | pbcopy; sleep 1.5; done; key 49 "command down"; sleep 1.5; key 21 "command down"; sleep 2; r spot-3 200 60 1040 640; key 53; key 53

step gatekeeper; G=~/Downloads/小工具.app; mkdir -p $G/Contents/MacOS; printf '#!/bin/sh\nsleep 60\n' > $G/Contents/MacOS/tool; chmod +x $G/Contents/MacOS/tool; pl tool 小工具 > $G/Contents/Info.plist
xattr -w com.apple.quarantine "0081;$(printf %x $(date +%s));Safari;$(uuidgen)" $G; (open $G &) ; sleep 7; /tmp/win | head -6; r gate-1 300 150 840 560; se 'tell process "CoreServicesUIAgent" to get name of every button of window 1'; se 'tell process "CoreServicesUIAgent" to click button "完成" of window 1' | head -1; key 53; sleep 1
pane "settings.PrivacySecurity.extension" 5; setwin; ui scroll 860 500 -80 60; sleep 1.5; r gate-2 200 40 1040 780; osascript -e 'quit app "System Settings"'

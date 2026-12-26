#!/bin/zsh
source tools/lib.sh; exec > >(tee $O/log.txt) 2>&1
P=~/Developer/shop-api; sudo scutil --set ComputerName MacBook-Pro; sudo scutil --set LocalHostName MacBook-Pro; sudo scutil --set HostName MacBook-Pro; sudo chsh -s /bin/zsh runner
printf "PROMPT='%%n@%%m %%1~ %%# '\n" > ~/.zshrc; touch ~/.hushlogin
defaults write com.apple.finder ShowPathbar -bool true; defaults write com.apple.finder ShowStatusBar -bool true; defaults write -g NSNavPanelExpandedStateForSaveMode -bool true; killall Finder; sleep 4
(brew install cliclick > /tmp/cc.txt 2>&1) &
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


te() { pkill -9 TextEdit; rm -rf ~/Library/Saved*State/com.apple.TextEdit*; printf "$1" > /tmp/k.txt; open -a TextEdit /tmp/k.txt; sleep 4; se 'tell process "TextEdit" to set frontmost to true'; sleep .8 }
val() { se 'tell process "TextEdit" to get value of text area 1 of scroll area 1 of window 1' }
step pagekeys; te "$(for i in {1..200}; do echo -n "L$i\\\\n"; done)"; key 126 "command down"; key 121; sleep .5; typ "A"; val | grep -n A | head -2; te "$(for i in {1..200}; do echo -n "L$i\\\\n"; done)"; key 126 "command down"; key 121 "option down"; sleep .5; typ "B"; echo "加 ⌥ 之後打字落在："; val | tr '\r' '\n' | grep -n B | head -2
step cmdbackspace; te 'one two three'; key 124 "command down"; key 51 "option down"; echo "⌥⌫: $(val)"; key 51 "command down"; echo "⌘⌫: [$(val)]"; typ 'x y'; key 123 "command down"; key 117; echo "fn⌫: $(val)"
step pasteplain; echo '<b>粗體</b>' | textutil -stdin -format html -convert rtf -stdout -inputencoding UTF-8 | pbcopy; te ''; typ v "command down, option down, shift down"; sleep 1; echo "⌥⇧⌘V: $(val)"
step minimized; te 'hello'; typ m "command down"; sleep 1.5; open -a Finder; sleep 1; /tmp/ct2 2>/dev/null; se 'key down command'; se 'key code 48'; sleep .5; se 'key up command'; sleep 1.5; echo "縮小之後用 ⌘Tab 切回，視窗還是縮小的嗎：$(se 'tell process "TextEdit" to get value of attribute "AXMinimized" of window 1')，最前面是 $(se 'get name of first process whose frontmost is true')"
key 123 "command down"; pkill -9 TextEdit
step copypath; fgo $P "260,120,1160,600" "list view"; osascript -e "tell application \"Finder\" to select (POSIX file \"$P/appsettings.json\" as alias)"; sleep .5; typ c "command down, option down"; sleep 1; echo "⌥⌘C：$(pbpaste)"
step undo-steps; mkdir -p ~/Desktop/U/x; for i in 1 2 3; do echo $i > ~/Desktop/U/$i.txt; done; fgo ~/Desktop/U "260,120,1160,600" "list view"; for i in 1 2 3; do osascript -e "tell application \"Finder\" to select (POSIX file \"/Users/runner/Desktop/U/$i.txt\" as alias)"; sleep .5; key 51 "command down"; sleep 1.2; done; ls ~/Desktop/U; for i in 1 2 3; do typ z "command down"; sleep 1.5; echo "第 $i 次 ⌘Z：$(ls ~/Desktop/U | tr '\n' ' ')"; done
step delete-now; osascript -e 'tell application "Finder" to select (POSIX file "/Users/runner/Desktop/U/1.txt" as alias)'; sleep .5; key 51 "command down, option down"; sleep 2; r delete-now 200 60 1040 640; key 53
step cutfile; osascript -e 'tell application "Finder" to select (POSIX file "/Users/runner/Desktop/U/2.txt" as alias)'; sleep .5; echo "檔案選取時，編輯 > 剪下 可用嗎：$(se 'tell process "Finder" to get enabled of menu item "剪下" of menu 1 of menu bar item "編輯" of menu bar 1')"; menuitems Finder 編輯
step package; fgo /Applications "260,120,1160,600" "list view"; osascript -e 'tell application "Finder" to select (POSIX file "/Applications/Safari.app" as alias)'; sleep 1; se 'tell process "Finder" to click menu bar item "檔案" of menu bar 1'; sleep 1; menuitems Finder 檔案; key 53; key 53; B=$(ls -d /Applications/Xcode*.app | head -1); mkdir -p ~/Desktop/pk; cp -R /System/Applications/Calculator.app ~/Desktop/pk/ 2>/dev/null; fgo ~/Desktop/pk "260,120,1160,600" "list view"; ui rclick 480 205; sleep 1.5; r package 240 100 1000 640; key 53; key 53
step saveslash; te 'hi'; typ n "command down"; sleep 1; se 'tell process "TextEdit" to set position of window 1 to {420,110}'; typ s "command down"; sleep 3; typ "/"; sleep 1.5; r save-slash 200 40 1040 760; key 53; key 53; pkill -9 TextEdit
step dragsave; te 'hi'; typ n "command down"; sleep 1; se 'tell process "TextEdit" to set position of window 1 to {700,110}'; typ s "command down"; sleep 3; osascript -e 'tell application "Finder"' -e 'close every window' -e 'open (POSIX file "/Users/runner/Developer" as alias)' -e 'delay 1' -e 'set bounds of front window to {40,500,640,800}' -e 'set current view of front window to icon view' -e 'end tell'; sleep 1; r dragsave-0 0 0 1440 900; cc dd:264,595 dm:300,580 dm:600,450 dm:900,380 dm:960,360 w:900 du:960,360; sleep 2; r dragsave-1 0 0 1440 900; key 53; pkill -9 TextEdit
step zipname; mkdir -p ~/Desktop/Z/報告; echo 1 > ~/Desktop/Z/報告/測試檔.txt; cd ~/Desktop/Z; ditto -c -k --sequesterRsrc --keepParent 報告 f.zip; python3 -c "
import zipfile
for i in zipfile.ZipFile('f.zip').infolist(): print('UTF-8 旗標' if i.flag_bits&0x800 else '沒有 UTF-8 旗標', repr(i.orig_filename))"; cd - >/dev/null
step sidebar; fgo $P "260,120,1160,600" "list view"; echo "⌘1–4 切檢視："; for k in 18 19 20 21; do key $k "command down"; sleep 1; osascript -e 'tell application "Finder" to get current view of front window'; done
step tiling; key 19 "command down"; sleep .5; key 123 "control down, function down"; sleep 1.5; osascript -e 'tell application "Finder" to get bounds of front window'; key 3 "control down, function down"; sleep 1.5; osascript -e 'tell application "Finder" to get bounds of front window'; key 15 "control down, function down"; sleep 1.5; osascript -e 'tell application "Finder" to get bounds of front window'

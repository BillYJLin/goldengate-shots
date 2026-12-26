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
staswiftc tools/k.swift -o /tmp/k
te() { echo "  A: $(cd ~/Desktop/A 2>/dev/null; find . -name '*.txt' | sort | xargs cat | tr '\n' ' ')｜B: $(cd ~/Desktop/B; find . -name '*.txt' | sort | xargs cat | tr '\n' ' ')" }
cc() { cliclick -w 60 -e 200 "$@" }
paste_() { ui click 384 255; sleep .5; typ c "command down"; sleep .8; ui click 1100 330; sleep .8; typ v "$1"; sleep 3 }
wait $BG; tail -1 /tmp/cc.txt


swiftc tools/k.swift -o /tmp/k
te() { pkill -9 TextEdit;  printf "$1" > /tmp/k.txt; open -a TextEdit /tmp/k.txt; sleep 4; se 'tell process "TextEdit" to set frontmost to true'; sleep .8 }
val() { se 'tell process "TextEdit" to get value of text area 1 of scroll area 1 of window 1' }

lines() { te "$(for i in {1..300}; do echo -n "L$i\\\\n"; done)"; /tmp/k 126 cmd; sleep .4 }
where_() { val | tr '\r' '\n' | grep -n "$1" | head -1 }
step pagekeys; lines; /tmp/k 121 fn; sleep .6; typ Q; echo "fn↓ 之後打字在：$(where_ Q)"; lines; /tmp/k 121 opt fn; sleep .6; typ Q; echo "⌥fn↓ 之後打字在：$(where_ Q)"; lines; /tmp/k 125 opt; typ Q; echo "⌥↓：$(where_ Q)"; lines; /tmp/k 119 fn; sleep .5; typ Q; echo "fn→ (End)：$(where_ Q)"; lines; /tmp/k 125 cmd; sleep .4; typ Q; echo "⌘↓：$(where_ Q)"
step pasteplain; osascript -e 'set the clipboard to {«class RTF »:(do shell script "echo \"<b>BOLD</b>\" | textutil -stdin -format html -convert rtf -stdout"), string:"BOLD"}' ; osascript -e 'clipboard info'; te ''; /tmp/k 9 cmd opt shift; sleep 1; echo "⌥⇧⌘V：$(val)"
step tiling; pkill -9 TextEdit; fgo $P "260,120,1160,600" "list view"; b() { osascript -e 'tell application "Finder" to get bounds of front window' }; echo "原本 $(b)"; /tmp/k 123 ctrl fn; sleep 1.5; echo "⌃fn← $(b)"; /tmp/k 124 ctrl fn; sleep 1.5; echo "⌃fn→ $(b)"; /tmp/k 126 ctrl fn; sleep 1.5; echo "⌃fn↑ $(b)"; /tmp/k 3 ctrl fn; sleep 1.5; echo "⌃fnF $(b)"; /tmp/k 8 ctrl fn; sleep 1.5; echo "⌃fnC $(b)"; /tmp/k 15 ctrl fn; sleep 1.5; echo "⌃fnR $(b)"
step sameapp; osascript -e 'tell application "Finder" to make new Finder window to desktop'; sleep 1; fw() { osascript -e 'tell application "Finder" to get name of front window' }; echo "最前面 $(fw)"; /tmp/k 50 cmd; sleep 1; echo "⌘\` 之後 $(fw)"
step misc; /tmp/k 47 cmd shift; sleep 1; echo "⇧⌘. AppleShowAllFiles=$(defaults read com.apple.finder AppleShowAllFiles 2>&1 | tail -1)"; /tmp/k 47 cmd shift; /tmp/k 35 cmd opt; sleep 1; echo "⌥⌘P ShowPathbar=$(defaults read com.apple.finder ShowPathbar)"; /tmp/k 35 cmd opt; sleep 1; echo "再按 ShowPathbar=$(defaults read com.apple.finder ShowPathbar)"; /tmp/k 5 cmd shift; sleep 1.5; typ "~/Developer/shop-api/src"; sleep 1; key 36; sleep 1.5; echo "⇧⌘G 之後 $(fw)"; /tmp/k 126 cmd; sleep 1; echo "⌘↑ 之後 $(fw)"; /tmp/k 33 cmd; sleep 1; echo "⌘[ 之後 $(fw)"; /tmp/k 45 cmd shift; sleep 1.5; key 53; ls ~/Developer/shop-api/src; key 36
step rename; osascript -e "tell application \"Finder\" to select (POSIX file \"$P/README.md\" as alias)"; sleep .5; key 36; sleep .6; typ "NEW"; key 36; sleep 1; ls $P
step word; te 'alpha beta gamma'; /tmp/k 124 cmd fn; /tmp/k 123 opt; typ Q; echo "行尾 ⌥←：$(val)"; /tmp/k 51 cmd; echo "⌘⌫：$(val)"

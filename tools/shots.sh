#!/bin/zsh
source tools/lib.sh; exec > >(tee $O/log.txt) 2>&1
sw_vers -productVersion
P=~/Developer/shop-api

step finder-list; defaults write com.apple.finder ShowPathbar -bool true; defaults write com.apple.finder ShowStatusBar -bool true; killall Finder; sleep 4
fgo $P "260,120,1160,600" "list view"; calm; w finder-list Finder
step hidden; typ . "command down, shift down"; sleep 1.5; w finder-hidden Finder; typ . "command down, shift down"; sleep 1
step view-options; key 38 "command down"; sleep 1.5; /tmp/win | head -12; r view-options 240 60 1180 640; key 38 "command down"; sleep 1
step blank-menu; ui rclick 900 520; sleep 1.5; r blank-menu 240 100 1000 700; key 53
step pathbar-menu; se 'tell process "Finder" to get {position, size} of window 1'; ui rclick 640 562; sleep 1.5; r pathbar-menu 240 100 1000 700; key 53
step file-menu; osascript -e "tell application \"Finder\" to select (POSIX file \"$P/docs/cover.jpg\" as alias)"; sleep 1; fbounds "260,120,1160,600"; calm
step tile-menu; se 'tell process "Finder" to click menu bar item "視窗" of menu bar 1'; sleep 1; se 'tell process "Finder" to get name of every menu item of menu 1 of menu bar item "視窗" of menu bar 1'; se 'tell process "Finder" to click menu item "移動與調整大小" of menu 1 of menu bar item "視窗" of menu bar 1'; sleep 1.5; r tile-menu 0 0 1000 640; key 53; key 53
step finder-settings; osascript -e 'tell application "Finder" to activate'; key 43 "command down"; sleep 2; /tmp/win | head; se 'tell process "Finder" to get name of every button of toolbar 1 of window 1'; se 'tell process "Finder" to click button "進階" of toolbar 1 of window 1'; sleep 1.5; w finder-settings Finder "進階|設定"; typ w "command down"
step quicklook; fgo $P "260,120,1160,600" "list view"; osascript -e "tell application \"Finder\" to select (POSIX file \"$P/README.md\" as alias)"; sleep 1; key 49; sleep 3; /tmp/win | head; r quicklook 200 40 1040 760; key 49; sleep 1

step merge; osascript -e 'tell application "Finder"' -e 'close every window' -e 'open (POSIX file "/Users/runner/Desktop/A" as alias)' -e 'delay 1' -e 'set bounds of front window to {160,160,660,460}' -e 'set current view of front window to icon view' -e 'set aw to id of front window' -e 'make new Finder window to (POSIX file "/Users/runner/Desktop/B" as alias)' -e 'delay 1' -e 'set bounds of front window to {740,160,1240,460}' -e 'set current view of front window to icon view' -e 'end tell'; sleep 2; r merge-0 120 110 1180 560
se 'tell process "Finder" to get {position, size} of every image of every UI element of UI element 1 of every window'

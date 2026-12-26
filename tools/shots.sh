#!/bin/zsh
source tools/lib.sh; exec > >(tee $O/log.txt) 2>&1
P=~/Developer/shop-api; sudo scutil --set ComputerName MacBook-Pro; sudo scutil --set LocalHostName MacBook-Pro; sudo scutil --set HostName MacBook-Pro; sudo chsh -s /bin/zsh runner
printf "PROMPT='%%n@%%m %%1~ %%# '\n" > ~/.zshrc; touch ~/.hushlogin
defaults write com.apple.finder ShowPathbar -bool true; defaults write com.apple.finder ShowStatusBar -bool true; killall Finder; sleep 4

step merge; osascript -e 'tell application "Finder"' -e 'close every window' -e 'open (POSIX file "/Users/runner/Desktop/A" as alias)' -e 'delay 1' -e 'set bounds of front window to {160,160,660,460}' -e 'set current view of front window to icon view' -e 'make new Finder window to (POSIX file "/Users/runner/Desktop/B" as alias)' -e 'delay 1' -e 'set bounds of front window to {740,160,1240,460}' -e 'set current view of front window to icon view' -e 'end tell'; sleep 2
ui click 560 175; sleep .5; ui drag 384 255 1130 350; sleep 3; r merge-1 120 110 1180 560; key 53; sleep 1
ui click 560 175; sleep .5; ui drag 384 255 1130 350 opt; sleep 3; r merge-2 120 110 1180 560; key 53; sleep 1
echo "貼上的版本"; ui click 384 255; typ c "command down"; sleep .5; ui click 1130 420; sleep .5; typ v "command down"; sleep 3; r merge-3 120 110 1180 560; /tmp/win | grep Finder; key 53; sleep 1

step save; echo '會議紀錄' > ~/Desktop/note.txt; defaults write com.apple.TextEdit NSNavPanelExpandedStateForSaveMode -bool true; open -a TextEdit ~/Desktop/note.txt; sleep 4; se 'tell process "TextEdit" to set position of window 1 to {380,90}'; typ d "command down, shift down"; sleep .5; typ s "command down, shift down"; sleep 3; r save-1 200 40 1040 760; typ g "command down, shift down"; sleep 2; r save-2 200 40 1040 760; key 53; sleep .6; key 53; sleep .6; pkill -9 TextEdit; rm -rf ~/Library/Saved\ Application\ State/com.apple.TextEdit.savedState
step closequit; osascript -e 'tell application "Finder" to close every window'; open -a TextEdit ~/Desktop/note.txt; sleep 4; r close-1 0 0 1440 900; typ w "command down"; sleep 1.5; r close-2 0 0 1440 900; pkill TextEdit

step terminal; open -a Terminal $P; sleep 4; se 'tell process "Terminal" to set position of window 1 to {300,120}'; se 'tell process "Terminal" to set size of window 1 to {760,440}'; for c in 'ls -la' 'defaults read com.apple.finder ShowPathbar' 'launchctl list | head -6'; do typ "$c"; key 36; sleep 1; done; ui move 1430 890; w terminal 終端機; r terminal-r 260 90 860 520
step inuse; typ 'clear'; key 36; typ 'cat /dev/zero | head -c 40000000 > app.log; tail -f app.log > /dev/null &'; key 36; sleep 1.5; typ 'rm app.log; ls app.log'; key 36; sleep 1; typ 'lsof +L1 | grep app.log'; key 36; sleep 2; w inuse 終端機; pkill tail

step apptab; open $P; sleep 2; open -a Safari; sleep 5; open -a "System Settings"; sleep 4; open $P; sleep 2
cat > /tmp/ct.swift <<'S'
import CoreGraphics
import Foundation
let s = CGEventSource(stateID: .hidSystemState)
func k(_ c: CGKeyCode, _ d: Bool, _ f: CGEventFlags) { let e = CGEvent(keyboardEventSource: s, virtualKey: c, keyDown: d)!; e.flags = f; e.post(tap: .cghidEventTap); usleep(120000) }
k(55, true, .maskCommand); k(48, true, .maskCommand); k(48, false, .maskCommand); sleep(1)
let p = Process(); p.launchPath = "/usr/sbin/screencapture"; p.arguments = ["-x", CommandLine.arguments[1]]; p.launch(); p.waitUntilExit()
k(53, true, .maskCommand); k(53, false, .maskCommand); k(55, false, [])
S
swiftc /tmp/ct.swift -o /tmp/ct; /tmp/ct $O/cmdtab.png; sleep 1
osascript -e 'quit app "Safari"' -e 'quit app "System Settings"'

step input; pane "Keyboard-Settings.extension" 5; se 'tell process "System Settings" to set position of window 1 to {330, 70}'; se 'tell process "System Settings" to set size of window 1 to {740, 700}'; sleep 1; ui click 1040 440; sleep 2; r input-1 200 40 1040 780; key 53; sleep 1; ui click 1025 340; sleep 2; r keys-1 200 40 1040 780; key 53; osascript -e 'quit app "System Settings"'

step gatekeeper; mkdir -p /tmp/g/小工具.app/Contents/MacOS; printf '#!/bin/sh\nsleep 60\n' > /tmp/g/小工具.app/Contents/MacOS/tool; chmod +x /tmp/g/小工具.app/Contents/MacOS/tool
printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleExecutable</key><string>tool</string><key>CFBundleIdentifier</key><string>com.example.tool</string><key>CFBundleName</key><string>小工具</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>' > /tmp/g/小工具.app/Contents/Info.plist
cp -R /tmp/g/小工具.app ~/Downloads/; xattr -w com.apple.quarantine "0081;$(printf %x $(date +%s));Safari;$(uuidgen)" ~/Downloads/小工具.app; spctl --status; open ~/Downloads/小工具.app; sleep 5; /tmp/win | head -8; r gate-1 300 150 840 560; key 53; sleep 1; key 36; sleep 1
pane "settings.PrivacySecurity.extension" 5; se 'tell process "System Settings" to set position of window 1 to {330, 70}'; se 'tell process "System Settings" to set size of window 1 to {740, 700}'; ui move 860 500; for i in {1..25}; do se 'key code 121' >/dev/null; done; sleep 1; r gate-2 200 40 1040 780; osascript -e 'quit app "System Settings"'

step tcc; cat > /tmp/t.swift <<'S'
import AppKit
let a = NSApplication.shared; a.setActivationPolicy(.regular)
DispatchQueue.global().async { _ = try? FileManager.default.contentsOfDirectory(atPath: NSHomeDirectory() + "/Documents") }
a.run()
S
mkdir -p /tmp/t/記帳小幫手.app/Contents/MacOS; swiftc /tmp/t.swift -o /tmp/t/記帳小幫手.app/Contents/MacOS/t; sed 's/<string>tool/<string>t/;s/com.example.tool/com.example.t/;s/小工具/記帳小幫手/' /tmp/g/小工具.app/Contents/Info.plist > /tmp/t/記帳小幫手.app/Contents/Info.plist; codesign -s - -f /tmp/t/記帳小幫手.app; open /tmp/t/記帳小幫手.app; sleep 5; /tmp/win | head -6; r tcc-1 300 150 840 560; key 53; pkill -x t

step spotlight; ps -axo comm | grep -iE "siri|spotl" ; key 49 "command down"; sleep 3; ui click 720 556; sleep 2; typ "appsettings"; sleep 3; r spot-1 200 60 1040 640; key 53; key 53; key 49 "command down"; sleep 1; key 21 "command down"; sleep 2; r spot-2 200 60 1040 640; key 53; key 53
step apps; open /Applications; sleep 3; w applications Finder
step activity; open -a "Activity Monitor"; sleep 8; se 'tell process "Activity Monitor" to get name of every window'; w activity 活動監視器

#!/bin/zsh
# 探路：這台機器能不能拍、能不能切語言、能不能用輔助使用
mkdir -p out; exec > >(tee out/probe.txt) 2>&1
sw_vers; uname -m; id -un
system_profiler SPDisplaysDataType | sed -n 1,30p
swiftc -O tools/win.swift -o /tmp/win && echo swift ok
screencapture -x out/p0-desktop.png; ls -la out
/tmp/win
echo "--- accessibility"; osascript -e 'tell application "System Events" to get name of every process whose visible is true'
echo "--- finder"; osascript -e 'tell application "Finder" to get name of startup disk'
defaults write -g AppleLanguages -array zh-Hant-TW en-US
defaults write -g AppleLocale zh_TW
defaults write -g NSQuitAlwaysKeepsWindows -bool false
killall Finder Dock SystemUIServer ControlCenter; sleep 6
open ~; sleep 4; screencapture -x out/p1-finder.png; /tmp/win
osascript -e 'tell application "System Events" to tell process "Finder" to get name of every menu bar item of menu bar 1'
open 'x-apple.systempreferences:com.apple.Desktop-Settings.extension'; sleep 8; screencapture -x out/p2-settings.png; /tmp/win
osascript -e 'tell application "System Events" to key code 49 using command down'; sleep 3; screencapture -x out/p3-spotlight.png; /tmp/win
osascript -e 'tell application "System Events" to key code 53'
open -a 'Activity Monitor'; sleep 6; screencapture -x out/p4-am.png; /tmp/win

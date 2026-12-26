#!/bin/zsh
mkdir -p out; exec > >(tee out/probe.txt) 2>&1
swiftc -O tools/win.swift -o /tmp/win
clang -fobjc-arc -framework Foundation -framework CoreGraphics tools/vdisplay.m -o /tmp/vd && echo built
(/tmp/vd 1440 900 > out/vd.txt 2>&1 &) ; sleep 9; cat out/vd.txt | head -60
defaults write -g AppleLanguages -array zh-Hant-TW en-US
defaults write -g AppleLocale zh_TW
defaults write -g AppleShowScrollBars -string WhenScrolling
killall Finder Dock SystemUIServer ControlCenter Spotlight; sleep 6
open ~; sleep 4; screencapture -x out/p1.png; sips -g pixelWidth -g pixelHeight -g dpiWidth out/p1.png; /tmp/win
ID=$(/tmp/win | awk -F'\t' '$2=="Finder"{print $1; exit}'); screencapture -x -o -l$ID out/p1w.png; sips -g pixelWidth out/p1w.png
osascript -e 'tell application "System Events" to key code 49 using command down'; sleep 3; screencapture -x out/p3.png
osascript -e 'tell application "System Events" to key code 53'
osascript -e 'tell application "System Events" to key code 53 using {command down, option down}'; sleep 2; /tmp/win; screencapture -x out/p4.png
which code brew; ls /Applications | head -60
ls /System/Library/Desktop\ Pictures 2>/dev/null | head -40

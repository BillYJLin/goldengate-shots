#!/bin/zsh
# 準備畫面：Retina 虛擬螢幕、繁體中文、台灣時區、中性桌布、範例檔案
swiftc -O tools/win.swift -o /tmp/win; swiftc -O tools/ui.swift -o /tmp/ui
clang -fobjc-arc -framework Foundation -framework CoreGraphics tools/vdisplay.m -o /tmp/vd
(nohup /tmp/vd 1440 900 > /tmp/vd.txt 2>&1 &); sleep 8; tail -2 /tmp/vd.txt
sudo systemsetup -settimezone Asia/Taipei >/dev/null 2>&1
defaults write -g AppleLanguages -array zh-Hant-TW en-US; defaults write -g AppleLocale zh_TW
sudo defaults write /Library/Preferences/.GlobalPreferences AppleLanguages -array zh-Hant-TW en-US; sudo languagesetup -langspec zh_TW 2>&1 | tail -1
defaults write -g AppleShowScrollBars -string WhenScrolling; defaults write -g NSQuitAlwaysKeepsWindows -bool false
defaults write com.apple.menuextra.clock Show24Hour -bool true
defaults write com.apple.dock persistent-apps -array; defaults write com.apple.dock show-recents -bool false; defaults write com.apple.dock tilesize -int 52
for a in "/System/Applications/Apps.app" "/Applications/Safari.app" "/System/Applications/TextEdit.app" "/System/Applications/Utilities/Terminal.app" "/System/Applications/System Settings.app"; do
  defaults write com.apple.dock persistent-apps -array-add "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>$a</string><key>_CFURLStringType</key><integer>0</integer></dict></dict></dict>"; done
cp assets/wall.jpg /tmp/wall.jpg
osascript -e 'tell application "System Events" to tell every desktop to set picture to "/tmp/wall.jpg"'
P=~/Developer/shop-api; mkdir -p $P/{src,tests,docs,scripts}
echo '{ "Logging": { "LogLevel": { "Default": "Information" } } }' > $P/appsettings.json; echo 'DB_HOST=localhost' > $P/.env; printf 'bin/\nobj/\n.DS_Store\n' > $P/.gitignore
printf '# shop-api\n\n訂單服務的範例專案。\n\n- `dotnet run` 啟動\n- `dotnet test` 測試\n' > $P/README.md
printf 'namespace Shop;\n\npublic class OrderService\n{\n    public Task<Order> GetAsync(int id) => throw new NotImplementedException();\n}\n' > $P/src/OrderService.cs
head -c 48000000 /dev/zero > $P/docs/demo.mov; head -c 2300000 /dev/zero > $P/docs/spec.pages; cp assets/wall.jpg $P/docs/cover.jpg
mkdir -p ~/Desktop/A/照片 ~/Desktop/B/照片; for i in 3 4; do sips -z 400 600 assets/wall.jpg --out ~/Desktop/A/照片/$i.jpg >/dev/null; done; for i in 1 2; do sips -z 400 600 assets/wall.jpg --out ~/Desktop/B/照片/$i.jpg >/dev/null; done
swiftc tools/tis.swift -o /tmp/tis && /tmp/tis
killall Finder Dock SystemUIServer ControlCenter Spotlight Siri CoreServicesUIAgent UserNotificationCenter cfprefsd 2>/dev/null; sleep 6

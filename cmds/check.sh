#!/bin/zsh
# 唯讀自我檢查。只讀取系統狀態，不改設定、不需要 sudo。
# 把輸出貼給協助你的人，就知道哪些指令在你的版本有變。
t() {   # t 名稱 指令
  if eval "$2" >/dev/null 2>&1; then echo "OK    $1"; else echo "FAIL  $1"; fi
}
echo "macOS $(sw_vers -productVersion 2>/dev/null) ($(sw_vers -buildVersion 2>/dev/null)) $(uname -m)"
echo "zsh $ZSH_VERSION / $(/bin/bash --version | head -1)"
t 'defaults domains'            'defaults domains | grep -q com.apple'
t 'defaults read finder'        'defaults read com.apple.finder'
t 'plutil -p finder.plist'      'plutil -p ~/Library/Preferences/com.apple.finder.plist'
t 'launchctl print gui'         'launchctl print gui/$(id -u)'
t 'launchctl print system'      'launchctl print system'
t 'launchctl bootstrap 語法'    'launchctl help 2>&1 | grep -q bootstrap'
t 'tccutil list（受管理裝置）'  'tccutil list'
t 'log show --last 1m'          '/usr/bin/log show --last 1m --style compact'
t 'scutil --dns'                'scutil --dns | grep -q nameserver'
t 'networksetup'                'networksetup -listallnetworkservices'
t 'system_profiler'             'system_profiler SPHardwareDataType'
t 'diskutil list'               'diskutil list'
t 'fdesetup status'             'fdesetup status'
t 'lsof LISTEN'                 'lsof -nP -iTCP -sTCP:LISTEN'
t 'pkgutil --pkgs'              'pkgutil --pkgs'
t 'trash 指令存在'              'command -v trash'
t 'caffeinate 存在'             'command -v caffeinate'
t 'xattr 存在'                  'command -v xattr'
t 'scutil --proxy'              'scutil --proxy'
t 'dscl 列出帳號'               'dscl . list /Users'
t 'mdfind -name'                'mdfind -name appsettings.json'
t 'security 查鑰匙圈語法'       'security help 2>&1 | grep -q find-internet-password'
t 'iconv 認得 CP950'            'printf "\xa4\xa4" | iconv -f CP950 -t UTF-8'
t 'rsync 支援 --delete'         'rsync --help 2>&1 | grep -q -- --delete'
t 'sort -rh'                    'echo 1K | sort -rh'
t 'pgrep -fl'                   'pgrep -fl Finder'
t 'zmv 批次改名'                'autoload -Uz +X zmv'
t 'chflags 存在'                'command -v chflags'
t 'traceroute 存在'             'command -v traceroute'
t 'fs_usage 存在'               'command -v fs_usage'
t 'rsync --ignore-existing'     'rsync --help 2>&1 | grep -q -- --ignore-existing'
t 'cp -c 分身'                  'man cp | col -b | grep -q clonefile'
t 'dot_clean 存在'              'command -v dot_clean'
t 'tar --no-mac-metadata'       'man tar | col -b | grep -q no-mac-metadata'
t 'sips 存在'                   'command -v sips'
t 'lsof +L1'                    'lsof +L1'
t 'mdfind -onlyin'              'mdfind -onlyin ~ -name appsettings'
t 'sudo_local 範本存在'         'test -f /etc/pam.d/sudo_local.template'
t 'ssh-add 支援鑰匙圈參數'      'grep -aq apple-use-keychain /usr/bin/ssh-add'
echo "開機磁碟格式：$(diskutil info / 2>/dev/null | sed -n 's/.*File System Personality: *//p')"
echo "5000 埠：$(lsof -nP -iTCP:5000 -sTCP:LISTEN 2>/dev/null | awk 'NR==2{print $1}')"
echo "FXDefaultSearchScope=$(defaults read com.apple.finder FXDefaultSearchScope 2>/dev/null) FXPreferredViewStyle=$(defaults read com.apple.finder FXPreferredViewStyle 2>/dev/null)"
echo "ShowPathbar=$(defaults read com.apple.finder ShowPathbar 2>/dev/null) AppleShowAllExtensions=$(defaults read -g AppleShowAllExtensions 2>/dev/null)"

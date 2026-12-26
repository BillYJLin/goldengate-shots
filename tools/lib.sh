# 共用函式
O=$PWD/out; mkdir -p $O
win() { /tmp/win | awk -F'\t' -v a="$1" -v t="$2" '$2==a && (t=="" || $3~t) && $5<1000 {print $1; exit}' }
w() { local id=$(win "$2" "$3"); [[ -n $id ]] && screencapture -x -o -l$id $O/$1.png && echo "shot $1" || { echo "MISS $1 ($2/$3)"; /tmp/win; screencapture -x $O/$1-miss.png } }
r() { screencapture -x -R$2,$3,$4,$5 $O/$1.png && echo "shot $1" }
se() { osascript -e "tell application \"System Events\"" -e "$1" -e "end tell" 2>&1 }
key() { local u=""; [[ -n $2 ]] && u="using {$2}"; se "key code $1 $u" }
typ() { local u=""; [[ -n $2 ]] && u="using {$2}"; se "keystroke \"$1\" $u" }
fbounds() { osascript -e "tell application \"Finder\" to set bounds of front window to {$1}" 2>&1 }
fgo() { osascript -e "tell application \"Finder\"" -e "activate" -e "close every window" -e "open (POSIX file \"$1\" as alias)" -e "delay 1" -e "set bounds of front window to {$2}" -e "set current view of front window to $3" -e "end tell" 2>&1; sleep 1.5 }
pane() { open "x-apple.systempreferences:com.apple.$1"; sleep ${2:-5} }
ui() { /tmp/ui "$@" }
calm() { ui move 1430 890; key 53 >/dev/null; sleep .4 }
step() { echo; echo "=== $1" }
sys() { pane "$1" 5; se 'tell process "System Settings" to set position of window 1 to {330, 70}' >/dev/null; se 'tell process "System Settings" to set size of window 1 to {740, 700}' >/dev/null; sleep 1; ui move 1430 890; w $2 系統設定 || w $2 "System Settings" }
menuitems() { se "tell process \"$1\" to get name of every menu item of menu 1 of menu bar item \"$2\" of menu bar 1" }

# 逐段執行網站上標「未實測」的 macOS 指令，並檢查效果。只在 GitHub 的臨時機器上跑。
import json, os, re, subprocess, sys, tempfile, time
site = json.load(open('cmds/site.json')); H = os.path.expanduser('~'); R = {}; os.makedirs('mout', exist_ok=True)
os.environ.update(HOMEBREW_NO_AUTO_UPDATE='1', HOMEBREW_NO_ENV_HINTS='1', LANG='en_US.UTF-8')
WALL = os.path.abspath('assets/wall.jpg')
def sh(c, cwd=None, t=60, inp=None):
    p = subprocess.Popen(['/bin/zsh', '-c', c], cwd=cwd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, start_new_session=True)
    try: o, _ = p.communicate((inp or '').encode(), timeout=t); return p.returncode, o.decode('utf8', 'replace')
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, 9); o = b''
        try: o, _ = p.communicate(timeout=5)
        except Exception: pass
        return 'timeout', o.decode('utf8', 'replace')
def osa(*l): return sh('osascript ' + ' '.join("-e " + "'" + x.replace("'", "'\\''") + "'" for x in l), t=30)[1].strip()
def T(k, pre='', check='', sub=(), t=60, ok=(0,), inp=None, undo=True, note=''):
    d = tempfile.mkdtemp(prefix='t-'); c = site[k]['cmd']
    for a, b in sub: assert a in c, (k, a); c = c.replace(a, b)
    if pre: sh(pre, d, 180)
    t0 = time.time(); rc, out = sh(c, d, t, inp); crc, cout = sh(check, d, 60) if check else (0, '')
    good = rc in ok and crc == 0; u = ''
    if undo and site[k]['undo']: u = str(sh(site[k]['undo'], d, 60)[0])
    R[k] = dict(ok=good, rc=rc, sec=round(time.time() - t0, 1), out=out[-600:], check=cout[-400:], undo=u, note=note)
    print('PASS' if good else 'FAIL', k, 'rc', rc, 'check', crc, 'undo', u, '|', (cout or out).strip().replace('\n', ' ⏎ ')[-170:], flush=True)
F = "osascript -e 'tell application \"Finder\" to "
def group(f):
    try: f()
    except Exception as e: print('ERR', f.__name__, repr(e), flush=True)
@group
def text_keys():
    def typed():
        sh('pkill -9 TextEdit; rm -rf ~/Library/Saved*State/com.apple.TextEdit*; echo -n > /tmp/k.txt'); time.sleep(1); sh('open -a TextEdit /tmp/k.txt'); time.sleep(5)
        print('最前面的 App', osa('tell application "System Events" to get name of first process whose frontmost is true'))
        osa('tell application "System Events" to tell process "TextEdit" to set frontmost to true'); time.sleep(1)
        for k in ('keystroke "abc def"', 'key code 115', 'keystroke "X"', 'key code 119', 'keystroke "Z"', 'key code 115 using shift down', 'keystroke "x" using command down'): osa('tell application "System Events" to ' + k); time.sleep(.6)
        r = osa('tell application "System Events" to tell process "TextEdit" to get value of text area 1 of scroll area 1 of window 1'); return r + ' | 剪下的：' + sh('pbpaste')[1]
    sh('rm -f ~/Library/KeyBindings/DefaultKeyBinding.dict; printf "" | pbcopy'); a = typed(); T('home-end#0', undo=False); b = typed(); R['home-end#0'].update(before=a, after=b, ok='XabcdefZ' in b.replace(' ', '')); print('Home/End 改前', a, '改後', b); sh(site['home-end#0']['undo']); sh('pkill -9 TextEdit')
@group
def finder():
    T('open-dot#1', pre='echo hi > notes.txt', check="sleep 5; osascript -e 'tell application \"System Events\" to get name of every window of process \"TextEdit\"' | tee /dev/stderr | grep notes")
    for k, c in (('full-path#0', '[[ $(defaults read com.apple.finder ShowPathbar) == 1 ]]'), ('hidden-files#0', '[[ $(defaults read com.apple.finder AppleShowAllFiles) == 1 ]]'), ('extensions#0', '[[ $(defaults read -g AppleShowAllExtensions) == 1 && $(defaults read com.apple.finder _FXSortFoldersFirst) == 1 ]]')):
        time.sleep(6); T(k, check=c + ' && sleep 6'); time.sleep(6)
@group
def system():
    os.environ['TERM'] = 'xterm-256color'
    print('互動式 zsh 的 log：', sh('zsh -ic "whence -v log; log show --last 5s --style compact | head -2"')[1], '非互動：', sh('whence -v log')[1], sh('grep -n "log" /etc/zshrc')[1])
    T('eventvwr#0', sub=[('log show --last 1h', '/usr/bin/log show --last 3m')], t=150); T('eventvwr#1', sub=[('log stream', '/usr/bin/log stream')], t=8, ok=('timeout', 0), pre='killall Finder'); T('taskmgr#1', sub=[('top', 'script -q /dev/null top')], t=6, ok=('timeout', 0))
    T('sysinternals#2', pre='(node -e "setInterval(()=>require(\'fs\').readFileSync(\'/etc/hosts\'),200)" >/dev/null 2>&1 &) ; sleep 1', sub=[('fs_usage -w', 'fs_usage -t 5 -w')], t=20); sh('pkill node')
    sh('hdiutil create -size 60m -fs ExFAT -volname USB /tmp/usb.dmg; hdiutil attach /tmp/usb.dmg'); print('ExFAT 碟：', sh('diskutil list external; diskutil info /Volumes/USB | grep -E "File System|Partition Type"')[1]); print('tccutil', sh('tccutil --info; tccutil list; tccutil --help; man tccutil | col -b | head -40')[1])
@group
def certs():
    T('corp-ca#0', pre='openssl req -x509 -newkey rsa:2048 -nodes -keyout k.pem -out c.pem -days 30 -subj "/CN=Corp Root Test" -addext basicConstraints=critical,CA:TRUE; openssl x509 -in c.pem -outform der -out corp-root.cer', t=25, check='security verify-cert -c corp-root.cer', undo=True)
    print(sh('dotnet --version; ls /opt/homebrew/bin/node; file -b /opt/homebrew/bin/node')); T('dev-certs#0', t=40); T('intel-apps#0'); T('rosetta#0', t=90, inp='A\n')
    T('ssh#2', pre="rm -f ~/.ssh/id_ecdsa*; ssh-keygen -q -t ecdsa -N 'pass1234' -f ~/.ssh/id_ecdsa; printf '#!/bin/sh\\necho pass1234\\n' > /tmp/ask; chmod +x /tmp/ask", sub=[('ssh-add', 'SSH_ASKPASS_REQUIRE=force SSH_ASKPASS=/tmp/ask ssh-add')], check='ssh-add -l')
@group
def brew():
    T('winget#1', sub=[('brew upgrade\n', 'brew upgrade ripgrep\n')], t=200, check='rg --version | head -1'); T('disk-space#1', t=120)
    T('services#3', pre='brew install postgresql@17', t=90, check='sleep 3; brew services list | grep postgresql')
    T('odbc#0', t=300, check='odbcinst -q -d; sqlcmd -? | head -3')
    sh('brew install --cask visual-studio-code', t=240); T('term-here#2', check='sleep 6; pgrep -f "Visual Studio Code" | head -1'); T('ssms#0', t=120, check='code --list-extensions | grep ms-mssql'); T('winmerge#0', pre='echo 1 > a.json; echo 2 > b.json')
    sh('pkill -f "Visual Studio Code"'); T('uninstall#0', sub=[('<名稱>', 'visual-studio-code')], t=120, check='[[ ! -d "/Applications/Visual Studio Code.app" ]]')
@group
def selfcheck(): print(sh('zsh cmds/check.sh', t=200)[1])
json.dump(R, open('mout/result.json', 'w'), ensure_ascii=False, indent=1); print(sum(r['ok'] for r in R.values()), '/', len(R))

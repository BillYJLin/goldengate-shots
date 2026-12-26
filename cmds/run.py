# 逐段執行網站上標「未實測」的 macOS 指令，並檢查效果。只在 GitHub 的臨時機器上跑。
import json, os, re, subprocess, sys, tempfile, time
site = json.load(open('cmds/site.json')); H = os.path.expanduser('~'); R = {}; os.makedirs('mout', exist_ok=True)
os.environ.update(HOMEBREW_NO_AUTO_UPDATE='1', HOMEBREW_NO_ENV_HINTS='1', LANG='en_US.UTF-8')
WALL = os.path.abspath('assets/wall.jpg')
def sh(c, cwd=None, t=60, inp=None):
    p = subprocess.Popen(['/bin/zsh', '-c', c], cwd=cwd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, start_new_session=True)
    try: o, _ = p.communicate((inp or '').encode(), timeout=t); return p.returncode, o.decode('utf8', 'replace')
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, 9); o, _ = p.communicate(); return 'timeout', o.decode('utf8', 'replace')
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
        osa('quit app "TextEdit"'); time.sleep(1); osa('tell application "TextEdit" to activate', 'tell application "TextEdit" to make new document'); time.sleep(2)
        osa('tell application "System Events" to keystroke "abc def"', 'tell application "System Events" to key code 115', 'tell application "System Events" to keystroke "X"', 'tell application "System Events" to key code 119', 'tell application "System Events" to keystroke "Z"'); time.sleep(1)
        r = osa('tell application "TextEdit" to get text of document 1'); osa('tell application "TextEdit" to close every document saving no'); return r
    a = typed(); T('home-end#0', undo=False); b = typed(); R['home-end#0'].update(before=a, after=b, ok=b == 'Xabc defZ'); print('Home/End 改前', a, '改後', b); sh(site['home-end#0']['undo'])
@group
def shots():
    T('screenshot#0', undo=False); sh('killall SystemUIServer'); time.sleep(2); osa('tell application "System Events" to key code 20 using {command down, shift down}'); time.sleep(9)
    n = os.listdir(H + '/Screenshots'); R['screenshot#0'].update(files=n, ok=bool(n)); print('截圖檔', n); sh(site['screenshot#0']['undo'])
@group
def finder():
    T('key-repeat#0', check='[[ $(defaults read -g ApplePressAndHoldEnabled) == 0 ]]'); T('key-repeat#1', check='[[ $(defaults read com.microsoft.VSCode ApplePressAndHoldEnabled) == 0 ]]')
    T('open-dot#0', check='sleep 3; ' + F + "get POSIX path of (target of front window as alias)' | tee /dev/stderr | grep -q t-")
    T('open-dot#1', pre='echo hi > notes.txt', check="sleep 3; osascript -e 'tell application \"TextEdit\" to get name of every document' | tee /dev/stderr | grep notes.txt")
    T('term-here#0', check='sleep 2; ' + F + "get POSIX path of (target of front window as alias)' | grep t-")
    T('term-here#1', pre='echo {} > appsettings.json', check='sleep 3; ' + F + "get name of (item 1 of (get selection))' | tee /dev/stderr | grep appsettings")
    T('new-file#0', check="sleep 3; test -f notes.md"); T('new-file#1', pre='echo 剪貼簿 | pbcopy', check='grep 剪貼簿 notes.md')
    T('finder-views#0', check='sleep 4; ' + F + "close every window'; open ~/Movies; sleep 2; " + F + "get current view of front window' | tee /dev/stderr | grep 'list view'")
    T('finder-search#0', check='[[ $(defaults read com.apple.finder FXDefaultSearchScope) == SCcf ]]')
    T('full-path#0', check='[[ $(defaults read com.apple.finder ShowPathbar) == 1 ]]')
    T('hidden-files#0', check='[[ $(defaults read com.apple.finder AppleShowAllFiles) == 1 ]]')
    T('extensions#0', pre='rm -rf ~/Movies/v; mkdir -p ~/Movies/v; echo x > ~/Movies/v/q.txt', check='sleep 4; ' + F + "get displayed name of item \"q.txt\" of (POSIX file \"'$HOME'/Movies/v\" as alias)' | tee /dev/stderr | grep txt")
    T('smb#0', check='[[ $(defaults read com.apple.desktopservices DSDontWriteNetworkStores) == 1 ]]')
@group
def files():
    T('clip#0', pre="mkdir -p ~/.ssh; rm -f ~/.ssh/id_ecdsa*; ssh-keygen -q -t ecdsa -N '' -f ~/.ssh/id_ecdsa", check='pbpaste | grep ecdsa-sha2')
    T('clip#1', pre='printf "{\\"a\\":1}" | pbcopy'); T('whatif#2', pre='mkdir build-1; echo > build-2', check='ls ~/.Trash | grep build-1 && [[ -z $(ls) ]]')
    T('clone-copy#0', pre='head -c 900000000 /dev/urandom > big.vmdk; sync; df -k . | tail -1 | awk "{print \\$4}" > ../f1', check='sync; a=$(cat ../f1); b=$(df -k . | tail -1 | awk "{print \\$4}"); echo "多用了 $((a-b)) KB"; (( a-b < 200000 )) && cmp big.vmdk big-backup.vmdk')
    T('clone-copy#1', pre='mkdir my-app; echo 1 > my-app/a', check='cat my-app-test/a')
    sh('hdiutil create -size 60m -fs ExFAT -volname USB /tmp/usb.dmg; hdiutil attach /tmp/usb.dmg')
    T('mac-litter#2', pre='echo a > /Volumes/USB/a.txt; xattr -w com.example.t 1 /Volumes/USB/a.txt; ls -A /Volumes/USB | grep "^\\._"', check='ls -A /Volumes/USB; ! ls -A /Volumes/USB | grep "^\\._a"')
    T('mac-litter#3', pre='mkdir folder; echo a > folder/a.txt; xattr -w com.example.t 1 folder/a.txt; tar -czf with.tgz folder', check='python3 -c "import tarfile;a=tarfile.open(\'with.tgz\').getnames();b=tarfile.open(\'out.tgz\').getnames();print(a,b);assert any(\'._\' in x for x in a) and not any(\'._\' in x for x in b)"')
    T('ntfs#0'); T('eject#1', check='sleep 1; [[ ! -d /Volumes/USB ]]'); T('bundle#0')
    T('file-lock#0', pre='echo 1 > contract.pdf', check='rm -f contract.pdf 2>&1; test -f contract.pdf', undo=False); sh('chflags -R nouchg /private/var/folders/*/*/T/t-* 2>/dev/null')
    T('quick-actions#0', pre=f'sips -s format heic {WALL} --out a.heic; sips -s format heic {WALL} --out b.heic', check='file a.jpg b.jpg | tee /dev/stderr | grep -c JPEG; test -f a.heic')
    T('smartscreen#0', pre='echo > tool; xattr -w com.apple.quarantine "0081;0;Safari;" tool', check='! xattr tool | grep quarantine')
@group
def spotlight():
    print(sh('mdutil -s /')[1]); sh('mkdir -p ~/Developer/shop-api; echo {} > ~/Developer/shop-api/appsettings.json; sudo mdutil -i on /; mdimport ~/Developer'); time.sleep(25)
    T('finder-search#1', check=site['finder-search#1']['cmd'] + ' | grep appsettings.json'); T('everything#0', check=site['everything#0']['cmd'] + ' | grep appsettings.json')
@group
def agents():
    sh('mkdir -p ~/bin; printf "#!/bin/zsh\\necho ran\\n" > ~/bin/daily-report.sh; chmod +x ~/bin/daily-report.sh'); sh(site['launchd-job#0']['cmd'])
    T('launchd-job#1', check='sleep 4; cat /tmp/daily-report.log')
    sh('sed "s/local.daily-report/com.example.agent/" > ~/Library/LaunchAgents/com.example.agent.plist <<X\n' + site['launchd-job#0']['cmd'].split("EOF\n", 1)[1].rsplit("\nEOF", 1)[0].replace('$HOME', H) + '\nX\nlaunchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.example.agent.plist')
    T('services#2'); sh('launchctl bootout gui/$(id -u)/com.example.agent; rm ~/Library/LaunchAgents/com.example.agent.plist'); T('services#0'); T('services#1')
    T('env-var#2', check='[[ $(launchctl getenv MY_VAR) == value ]] && open -a Calculator && sleep 3 && ps eww $(pgrep -x Calculator) | grep -o MY_VAR=value')
@group
def system():
    for k in ['regedit#0', 'regedit#1', 'regedit#2', 'regedit#3', 'override#0', 'devmgmt#0', 'devmgmt#1', 'diskmgmt#0', 'ipconfig#0', 'ipconfig#1', 'ipconfig#2', 'bitlocker#0', 'winver#0', 'proxy#1', 'users#0', 'flushdns#0']: T(k)
    T('eventvwr#0', sub=[('--last 1h', '--last 3m')], t=150); T('eventvwr#1', t=8, ok=('timeout', 0), pre='killall Finder'); T('taskmgr#1', sub=[('top', 'script -q /dev/null top')], t=6, ok=('timeout', 0))
    T('uac#0', sub=[('com.example.app', 'com.apple.TextEdit')]); T('winupdate#0', t=180); T('repair#0', t=240)
    T('cred-manager#0', pre='security add-internet-password -a me -s github.com -w x'); T('sleep#0', pre='pmset -g assertions > /tmp/p', sub=[('dotnet test', 'zsh -c "pmset -g assertions"')])
    T('sleep#1', sub=[('caffeinate -d -t 7200', '(caffeinate -d -t 7200 &) ; sleep 1; pmset -g assertions | grep caffeinate')]); sh('pkill caffeinate')
    T('run-as-admin#0', check='grep -v "^#" /etc/pam.d/sudo_local', undo=True); T('sysinternals#2', pre='(node -e "setInterval(()=>require(\'fs\').readFileSync(\'/etc/hosts\'),200)" &) ; sleep 1', t=8, ok=('timeout', 0)); sh('sudo pkill fs_usage; pkill node')
@group
def certs():
    T('corp-ca#0', pre='openssl req -x509 -newkey rsa:2048 -nodes -keyout k.pem -out c.pem -days 30 -subj "/CN=Corp Root Test" -addext basicConstraints=critical,CA:TRUE; openssl x509 -in c.pem -outform der -out corp-root.cer', t=25, check='security verify-cert -c corp-root.cer', undo=True)
    T('dev-certs#0', t=40); T('intel-apps#0'); T('rosetta#0', t=90, inp='A\n')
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

# 把在 Linux 測過的指令拿到真的 macOS 再跑一次（BSD 工具的參數不一樣）。只在臨時機器上跑。
import json, os, re, subprocess, tempfile
M = json.load(open('cmds/more.json')); os.makedirs('mout', exist_ok=True)
os.environ.update(HOMEBREW_NO_AUTO_UPDATE='1', HOMEBREW_NO_ENV_HINTS='1', LANG='en_US.UTF-8', TERM='xterm-256color', COLUMNS='120')
FIX = r'''mkdir -p src/sub dst dirA dirB build build-1 a/b USB my 來源 目的 folder bin; echo old > a.txt; echo old > b; echo x > a; cp a.txt file.txt; printf 'echo hi\r\n' > script.sh; printf '#!/bin/sh\nsleep 1\n' > long.sh; chmod +x long.sh
echo log > app.log; echo '{"name":"n"}' > a.json; touch 1.jpeg x.tmp y.log src/T.cs src/z.dll utils.ts 'bad .' '._z' .DS_Store; echo 'TODO x' > src/T.cs; echo 1 > 來源/1; echo 1 > dirA/q; echo 2 > dirB/q; zip -qr a.zip src; printf '\xa4\xa4' > big5.txt
git init -q . 2>/dev/null; git config user.email a@b.c; git config user.name t; git add utils.ts a.txt; git commit -qm x'''
SUB = [('/path/to/source', '$PWD/a.txt'), ('檔案路徑', 'app.log'), ('$url', 'https://formulae.brew.sh/api/formula/jq.json'), ('-vz host 443', '-vz github.com 443'), ('ping host', 'ping -c 1 127.0.0.1'), ('traceroute host', 'traceroute -m 1 1.1.1.1'), ('tail -n 50 -f', 'tail -n 50'), ('CP950 -t UTF-8 a.txt', 'CP950 -t UTF-8 big5.txt'), ('gui/$(id -u)/X', 'gui/$(id -u)/com.apple.Finder'), ('cmd1 ', 'echo 1 '), ('cmd2', 'echo 2'), ('gh auth login', 'gh --version'), ('lsof -p 1234', 'lsof -p $$'), ('kill -9 1234', '(sleep 9 & kill -9 $!)'), ('smb://srv/share', '/tmp'), ('/Volumes/USB', '$PWD/USB'), ('find ~ ', 'find ~/Desktop '), ('du -sh ~/* ~/.[^.]*', 'du -sh ~/Desktop ~/.zsh*'), ('sleep 5', 'sleep 1')]
SKIP = r'shutdown|ssh user@|ipconfig set|^"?\$1"?$|ssh-keygen|colima|gh auth|^history|^source|^clear'
def sh(c, d, t=60):
    p = subprocess.Popen(['/bin/zsh', '-ic' if c.startswith('autoload') else '-c', c], cwd=d, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, start_new_session=True)
    try: o, _ = p.communicate(timeout=t); return p.returncode, o.decode('utf8', 'replace')
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, 9)
        try: o, _ = p.communicate(timeout=5)
        except Exception: o = b''
        return 'timeout', o.decode('utf8', 'replace')
R = {}
def go(k, c):
    if re.search(SKIP, c): print('SKIP', k, '|', c[:80]); return
    c0 = c
    for a, b in SUB: c = c.replace(a, b)
    if 'brew install --cask' in c: c = c.replace('brew install --cask', 'brew install --dry-run --cask')
    elif 'brew install' in c: c = re.sub(r'(brew install)(?! --)', r'\1 --dry-run', c); c = re.sub(r'\nbrew services[^\n]*', '', c)
    d = tempfile.mkdtemp(prefix='m-'); sh(FIX, d)
    if 'dotnet publish' in c or 'dotnet build' in c: sh('dotnet new ' + ('winforms' if 'Windows' in c else 'console') + ' -o app', d, 120); d += '/app'
    rc, o = sh(c, d, 150); R[k] = dict(rc=rc, cmd=c, out=o[-500:]); print(rc if rc else 'ok', k, '|', c.replace('\n', ' ⏎ ')[:110], '|', o.strip().replace('\n', ' ⏎ ')[-200:], flush=True)
for k, lv, c in M['term'] + M['entry']:
    try: go(k, c)
    except Exception as e: print('ERR', k, repr(e))
d = tempfile.mkdtemp()
print('ODBC', sh('brew tap microsoft/mssql-release https://github.com/Microsoft/homebrew-mssql-release; brew trust microsoft/mssql-release; brew update; HOMEBREW_ACCEPT_EULA=Y brew install msodbcsql18 mssql-tools18', d, 400)[1][-400:], sh('odbcinst -q -d; which sqlcmd; brew uninstall msodbcsql18 mssql-tools18', d)[1][-400:])
json.dump(R, open('mout/more.json', 'w'), ensure_ascii=False, indent=1)

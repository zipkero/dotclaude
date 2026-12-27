#!/bin/sh
# usage: sh block-secret-config.test.sh [<hook 경로>]
# 도구 호출마다 hook의 종료 코드(2=차단, 0=통과)를 기대값과 비교하고, 하나라도 다르면 exit 1.
set -u
hook=${1:-$(dirname "$0")/block-secret-config.sh}
total=0; failed=0

# t <기대 종료 코드> <도구> <명령이나 경로>
t() {
  case $2 in Bash|PowerShell) key=command ;; Grep) key=path ;; *) key=file_path ;; esac
  jq -n --arg t "$2" --arg k "$key" --arg v "$3" '{tool_name: $t, tool_input: {($k): $v}}' | sh "$hook" >/dev/null 2>&1
  got=$?
  total=$((total + 1))
  [ "$got" = "$1" ] && return
  failed=$((failed + 1))
  echo "FAIL: 기대 $1, 실제 $got — [$2] $3"
}

# 비밀 파일 이름
t 2 Bash 'cat .env'
t 2 Bash 'cat .env.local'
t 2 Bash 'cat .env.production'
t 2 Bash 'cat .env.staging'
t 2 Bash 'cat .env.*'
t 2 Bash 'cat .env.$STAGE'
t 2 Bash 'cat .env.example.local'
t 2 Bash 'cat .env.example .env'
t 2 Bash 'cat ~/.config/claude/review-token'
t 2 Bash 'cd ~/.config/claude && cat review-token'
t 2 Bash 'git show HEAD:src/appsettings.json'
t 2 Bash 'cat server.pem'
t 2 Read /a/.env.production
t 2 Read /home/u/.config/claude/review-token
t 2 Grep /a/web.Release.config
t 0 Read /a/.env.example
t 0 Read /a/package.json
t 0 Bash 'cat .env.example'
t 0 Bash 'cat .env.production.sample'
t 0 Bash 'grep -n process.env.PORT src/a.js'

# 나열하지 않은 명령으로 읽기
t 2 Bash 'nl .env'
t 2 Bash 'bat .env'
t 2 Bash 'cp .env /tmp/x'
t 2 Bash 'source .env; echo $X'
t 2 Bash 'f=.env; paste $f'
t 2 Bash 'ruby -e "puts File.read(%q(.env))"'
t 2 Bash 'echo "$(<.env)"'
t 2 Bash 'echo `paste .env`'
t 2 Bash 'ls .env | xargs paste'
t 2 Bash 'ls .env && paste .env'
t 2 Bash 'find . -name .env -exec paste {} +'
t 2 Bash 'git add -p .env'
t 2 PowerShell 'Get-Content .env'
t 2 PowerShell 'echo (paste .env)'

# 내용을 출력하지 않는 명령
t 0 Bash 'ls -la .env'
t 0 Bash 'cd app && ls .env.production'
t 0 Bash 'if [ -f .env ]; then echo yes; fi'
t 0 Bash 'find . -name .env'
t 0 Bash 'echo ".env" >> .gitignore'
t 0 Bash 'git check-ignore .env'
t 0 Bash 'git -C app rm --cached .env'
t 0 Bash 'npm test && git add appsettings.json'
t 0 Bash 'git commit -m "hook이 .env.*를 차단; 토큰 포함

.env.example은 통과한다"'
t 0 PowerShell 'Test-Path .env'
t 0 Bash 'sh ~/.claude/hooks/config-keys.sh appsettings.json'
t 2 Bash 'sh ~/.claude/hooks/config-keys.sh appsettings.json; paste .env'

# 묶어서 출력
t 2 Bash 'jq . *.json'
t 2 Bash 'nl *.json'
t 2 Bash 'cat src/*.{json,yml}'
t 2 Bash 'cat src/*.{yml,json}'
t 2 Bash 'cat *.{cs{,proj},json}'
t 2 Bash 'cat *.{yml,{json,xml}}'
t 2 Bash 'cat *.@(json|config)'
t 2 Bash 'cat *.+(json|config)'
t 2 Bash 'git ls-files | grep -E "\.(json|config)$" | xargs cat'
t 2 Bash 'git ls-files | grep -E "\.(cs(proj)?|json|config)$" | xargs cat'
t 2 Bash 'git ls-files | grep -E "[.](json|config)$" | xargs cat'
t 2 Bash 'git ls-files | grep -E "(json|config)$" | xargs cat'
t 0 Bash 'python -c "import re,json,sys"'
t 0 Bash 'python -c "load(config)"'
t 0 Bash 'jq "{config,name}" package.json'
t 0 Bash 'cat *.jsonl'
t 0 Bash 'ls *.json'

# 폴더째 검색
t 2 Bash 'grep -r TOKEN .'
t 2 Bash 'cd app && grep -n -R -C3 TOKEN src | head'
t 2 Bash 'x=$(grep --recursive TOKEN .)'
t 2 Bash 'rg TOKEN src'
t 2 Bash "grep -r --include='*.go' TOKEN . && grep -r TOKEN ."
t 2 Bash "rg -g '*.go' TOKEN ; rg TOKEN ."
t 2 Bash "grep -r --include='*.go' TOKEN . | grep -r TOKEN ."
t 2 Bash 'ls -l && grep -r TOKEN .'
t 2 Bash 'ls -l & grep -r TOKEN .'
t 2 Bash 'ls -l || rg TOKEN .'
t 2 Bash 'grep -r TOKEN . | grep -c x'
t 2 Bash 'echo "$(grep -r TOKEN .)" | grep -c x'
t 2 Bash 'ls -l $(grep -r TOKEN .)'
t 0 Bash "grep -rn --include='*.go' TOKEN ."
t 0 Bash "grep -r 'a|b;c&d' --include='*.go' ."
t 0 Bash "grep -r TOKEN . 2>&1 --include='*.go' | head"
t 0 Bash 'npm test |& rg FAIL'
t 0 Bash 'grep -rln TOKEN .'
t 0 Bash "rg -g '*.go' TOKEN"
t 0 Bash 'git grep -n TOKEN'
t 0 Bash 'npm test | rg FAIL'
t 0 Bash 'ps aux | grep -i server'

# heredoc으로 넘긴 커밋 메시지
q="'"
body='Python import와 "(json|config)$" 예시, cat .env
$(cat .env)'
t 0 Bash "git commit -F - <<${q}E${q}
$body
E"
t 0 Bash "cd ~/x && git add a.md && git commit -q -F - <<${q}E${q}
$body
E
git log -1 --stat && git push"
t 0 Bash "git -C \"C:/a b\" commit -F - <<${q}EOF${q} && git push
$body
EOF"
t 2 Bash "git commit -F - <<E
$body
E"
t 2 Bash "git commit -F - <<\"E\"
$body
E"
t 2 Bash "git commit -m \"\$(cat .env)\""
t 2 Bash "sh <<${q}E${q}
$body
E"
t 2 Bash "python - <<${q}E${q}
$body
E"
t 2 Bash "git commit -F - <<${q}E${q}
제목
E
cat .env"
t 2 Bash "cat .env && git commit -F - <<${q}E${q}
제목
E"
t 2 Bash "git commit -F - <<${q}E${q} && cat .env
제목
E"
t 2 Bash "git commit -F - <<${q}E${q} && sh <<${q}F${q}
제목
E
cat .env
F"
t 2 Bash "git commit -F - <<${q}E${q}
제목
cat .env"
t 2 Bash "git commit -F - <<${q}E${q}
제목
 E
cat .env"
t 2 Bash "echo \"
git commit -F - <<${q}E${q}
\$(cat .env)
E
\""
t 2 Bash "# git commit -F - <<${q}E${q}
cat .env
E"
t 2 Bash "echo git commit -F - <<${q}E${q}
$body
E"

# 읽을 수 없는 입력
total=$((total + 1))
printf 'x' | sh "$hook" >/dev/null 2>&1
[ $? = 2 ] || { failed=$((failed + 1)); echo "FAIL: JSON이 아닌 입력을 차단하지 않음"; }

echo "$total개 중 $failed개 실패"
[ "$failed" = 0 ]

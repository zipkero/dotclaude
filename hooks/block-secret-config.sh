#!/bin/sh
# 비밀값이 든 설정 파일의 내용을 출력하는 명령을 막는다.
# permissions.deny는 경로로 판단해 git show나 변수로 넘긴 파일명을 잡지 못하므로 명령 문자열을 본다.
set -u

unreadable() {
  echo "차단: hook 입력을 읽지 못해 비밀값이 든 설정 파일을 다루는지 판단할 수 없다. $1" >&2
  exit 2
}

command -v jq >/dev/null 2>&1 || unreadable "jq가 없다. 우회하지 말고 사용자에게 jq 설치를 요청한다."

# 파이프 뒤에 tr을 바로 붙이면 jq의 실패가 가려지므로 나눠서 실행한다.
input=$(cat)
tool=$(printf '%s' "$input" | jq -er '.tool_name' 2>/dev/null) || unreadable "jq가 tool_name을 읽지 못했다."
text=$(printf '%s' "$input" | jq -r '.tool_input | [.command, .path, .glob, .file_path] | map(select(. != null)) | join("\n")' 2>/dev/null) || unreadable "jq가 tool_input을 읽지 못했다."
tool=$(printf '%s' "$tool" | tr -d '\r')
text=$(printf '%s' "$text" | tr -d '\r')
[ -n "$text" ] || exit 0

block() {
  {
    echo "차단: $1"
    echo "키 구조만 필요하면 단독 명령으로 실행한다: sh ~/.claude/hooks/config-keys.sh <파일>  또는  sh ~/.claude/hooks/config-keys.sh <저장소> <ref>:<경로>"
    echo "값이 필요하면 우회하지 말고 사용자에게 묻는다."
  } >&2
  exit 2
}

has() { printf '%s\n' "$text" | grep -Eiq -e "$1"; }

secret='(appsettings[^/[:space:]]*\.json|worker\.config[^/[:space:]]*|serviceexchange[^/[:space:]]*\.json|(^|[^[:alnum:]_-])web(\.[[:alnum:]_*-]+)*\.config|(^|[^])[:alnum:]_.-])\.env(\.\*|(\.[[:alnum:]_*-]+)?\.local)?([^[:alnum:]_.-]|$)|\.pem([^[:alnum:]_]|$))'
broad='(\*[^/[:space:]]*\.(json|config)([^[:alnum:]_]|$)|[(|{,](json|config)[]|)},])'
reader='(^|[^[:alnum:]_.-])(cat|head|tail|sed|awk|grep|egrep|rg|less|more|jq|cut|sort|uniq|tr|diff|xxd|od|strings|base64|tee|python[0-9.]*|node|perl|type|gc|get-content|select-string|sls|readall[a-z]*|convertfrom-json|import-csv)([^[:alnum:]_-]|$)|git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+(show|diff|grep|blame|log|cat-file)'

if [ "$tool" != Bash ] && [ "$tool" != PowerShell ]; then
  has "$secret" && block "비밀값이 든 설정 파일을 읽으려 했다."
  exit 0
fi

# 다른 명령을 이어 붙이지 못하도록 명령 전체가 한 줄짜리 스크립트 호출일 때만 허용한다.
if [ "$(printf '%s\n' "$text" | wc -l | tr -d ' ')" = 1 ] &&
  printf '%s\n' "$text" | grep -Eq '^sh "?(~|\$HOME|/c/Users/[^/ ]+|C:/Users/[^/ ]+)/\.claude/hooks/config-keys\.sh"?( [^;|&<>`$()]+)+$'; then
  exit 0
fi

if has "$reader"; then
  has "$secret" && block "비밀값이 든 설정 파일의 내용을 출력할 수 있는 명령이다."
  has "$broad" && block "*.json·*.config를 묶어서 출력하면 비밀값이 든 설정 파일이 섞일 수 있다. 파일을 하나씩 지정한다."
fi
exit 0

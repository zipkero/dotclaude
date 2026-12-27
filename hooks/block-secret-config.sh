#!/bin/sh
# 비밀값이 든 설정 파일의 내용을 출력할 수 있는 명령을 막는다.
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
    echo "JSON·.config 파일의 키 구조만 필요하면 단독 명령으로 실행한다: sh ~/.claude/hooks/config-keys.sh <파일>  또는  sh ~/.claude/hooks/config-keys.sh <저장소> <ref>:<경로>"
    echo "값이 필요하면 우회하지 말고 사용자에게 묻는다."
  } >&2
  exit 2
}

# 따옴표로 감싼 heredoc으로 넘긴 커밋 메시지는 셸이 실행하거나 치환하지 않으므로 검사에서 뺀다.
# 바깥 따옴표나 주석 안이면 heredoc이 아니어서 본문이 실행될 수 있으므로, 앞뒤 모양을 확실히 알 수 없으면 전체를 그대로 검사한다.
if [ "$tool" = Bash ]; then
  text=$(printf '%s\n' "$text" | LC_ALL=C awk -v sq="'" '
    function plain(s) {
      if (index(s, sq) && index(s, "\"")) return 0
      gsub(/"[^"$`\\]*"/, "Q", s)
      gsub(sq "[^" sq "]*" sq, "Q", s)
      return s !~ /["`\\(<#]/ && !index(s, sq)
    }
    { line[NR] = $0 }
    END {
      mark = "<<" sq "[A-Za-z_][A-Za-z0-9_]*" sq
      for (i = 1; i <= NR && !index(line[i], "<<"); i++) ;
      ok = i <= NR && match(line[i], mark)
      if (ok) {
        tag = substr(line[i], RSTART + 3, RLENGTH - 4)
        before = substr(line[i], 1, RSTART - 1)
        after = substr(line[i], RSTART + RLENGTH)
        for (j = 1; j < i; j++) if (!plain(line[j])) ok = 0
        if (!plain(before) || !plain(after) || after !~ /^[ \t]*($|&&|;)/) ok = 0
        if (before !~ /(^|&&|;)[ \t]*git([ \t]+-C[ \t]+("[^"]*"|[^ \t"]+))?[ \t]+commit([ \t]+-[^ \t]+)*[ \t]+-F[ \t]+-[ \t]*$/) ok = 0
        for (end = i + 1; end <= NR && line[end] != tag; end++) ;
        if (end > NR) ok = 0
      }
      for (j = 1; j <= NR; j++) if (!ok || j <= i || j >= end) print line[j]
    }') || unreadable "awk가 명령을 나누지 못했다."
fi

# 비밀값이 없는 예시 파일(.env.example 등)은 이름을 바꿔 두어 아래 패턴에 걸리지 않게 한다.
text=$(printf '%s\n' "$text" | sed -e 's/$/ /' \
  -e 's/\.env\(\.[[:alnum:]_-]\{1,\}\)*\.example\([^[:alnum:]_.-]\)/env-example\2/g' \
  -e 's/\.env\(\.[[:alnum:]_-]\{1,\}\)*\.sample\([^[:alnum:]_.-]\)/env-example\2/g' \
  -e 's/\.env\(\.[[:alnum:]_-]\{1,\}\)*\.template\([^[:alnum:]_.-]\)/env-example\2/g' \
  -e 's/\.env\(\.[[:alnum:]_-]\{1,\}\)*\.dist\([^[:alnum:]_.-]\)/env-example\2/g' \
  -e 's/ $//')

has() { printf '%s\n' "$text" | grep -Eiq -e "$1"; }

secret='(appsettings[^/[:space:]]*\.json|worker\.config[^/[:space:]]*|serviceexchange[^/[:space:]]*\.json|(^|[^[:alnum:]_-])web(\.[[:alnum:]_*-]+)*\.config|(^|[^])[:alnum:]_.-])\.env([^[:alnum:]_-]|$)|(^|[^[:alnum:]_.-])review-token([^[:alnum:]_-]|$)|\.pem([^[:alnum:]_]|$))'
broad='(\*[^/[:space:]]*\.(json|config)([^[:alnum:]_]|$)|\.[]@?*+!]?[({]([^[:space:]]*[({|,])?(json|config)[]|)},]|[(|](json|config)\||\|(json|config)\))'
reader='(^|[^[:alnum:]_.-])(cat|tac|nl|bat|head|tail|sed|awk|grep|egrep|rg|less|more|jq|cut|sort|uniq|tr|diff|xxd|od|strings|base64|tee|python[0-9.]*|node|perl|type|gc|get-content|select-string|sls|readall[a-z]*|convertfrom-json|import-csv)([^[:alnum:]_-]|$)|git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+(show|diff|grep|blame|log|cat-file)'

if [ "$tool" != Bash ] && [ "$tool" != PowerShell ]; then
  has "$secret" && block "비밀값이 든 설정 파일을 읽으려 했다."
  exit 0
fi

# 다른 명령을 이어 붙이지 못하도록 명령 전체가 한 줄짜리 스크립트 호출일 때만 허용한다.
if [ "$(printf '%s\n' "$text" | wc -l | tr -d ' ')" = 1 ] &&
  printf '%s\n' "$text" | grep -Eq '^sh "?(~|\$HOME|/c/Users/[^/ ]+|C:/Users/[^/ ]+)/\.claude/hooks/config-keys\.sh"?( [^;|&<>`$()]+)+$'; then
  exit 0
fi

# 파일을 읽는 명령은 다 나열할 수 없으므로, 비밀 파일 이름이 든 명령은 아래의 내용을 출력하지 않는 명령일 때만 통과시킨다.
# 따옴표 밖의 줄바꿈·;·&&·||로 명령을 나누고, 다른 명령에 넘기거나 치환하는 문자가 있으면 통과시키지 않는다.
names_only() {
  printf '%s\n' "$text" | LC_ALL=C SECRET=$secret awk -v sq="'" '
    function check(  low) {
      low = tolower(seg)
      if (low ~ ENVIRON["SECRET"]) {
        sub(/^[ \t]+/, "", low)
        while (sub(/^(if|elif|then|else|do|!)[ \t]+/, "", low)) ;
        if (unsafe || low !~ safe) bad = 1
        if (low ~ /^git / && low ~ /[ \t](-[a-z]*[pvei][a-z]*|--patch|--verbose|--edit|--interactive)([ \t]|$)/) bad = 1
        if (low ~ /^find / && low ~ /[ \t]-(exec|ok)/) bad = 1
      }
      seg = ""; unsafe = 0
    }
    BEGIN {
      safe = "^(ls|dir|stat|test|\\[|touch|rm|mkdir|chmod|cd|echo|printf|find|test-path|get-childitem|gci|remove-item|new-item|" \
             "git([ \t]+-[^ \t]+([ \t]+[^- \t][^ \t]*)?)*[ \t]+(add|status|check-ignore|ls-files|rm|commit|restore|checkout))([ \t]|$)"
    }
    { all = all $0 "\n" }
    END {
      n = length(all)
      for (i = 1; i <= n; i++) {
        c = substr(all, i, 1); two = substr(all, i, 2)
        if (quote == "") {
          if (c == "\n" || c == ";") { check(); continue }
          if (two == "&&" || two == "||") { check(); i++; continue }
          if (c ~ /[|&<(`]/) unsafe = 1
          if (c == "\\") { seg = seg two; i++; continue }
          if (c == sq || c == "\"") quote = c
        } else {
          if (quote == "\"" && (c == "`" || two == "$(")) unsafe = 1
          if (quote == "\"" && c == "\\") { seg = seg two; i++; continue }
          if (c == quote) quote = ""
        }
        seg = seg c
      }
      check()
      exit bad
    }'
}

if has "$secret"; then
  has "$reader" && block "비밀값이 든 설정 파일의 내용을 출력할 수 있는 명령이다."
  names_only || block "비밀값이 든 설정 파일을 ls·git add처럼 내용을 출력하지 않는 명령이 아닌 것으로 다루려 했다."
fi
if has "$reader"; then
  has "$broad" && block "*.json·*.config를 묶어서 출력하면 비밀값이 든 설정 파일이 섞일 수 있다. 파일을 하나씩 지정한다."
fi

# 폴더째 검색하면 비밀 파일 이름이 명령에 드러나지 않으므로, 확장자로 좁히거나 이름·개수만 낼 때만 통과시킨다.
sweep='(^|[;|&(])[[:space:]]*[ef]?grep([[:space:]]+-[^[:space:]]+)*[[:space:]]+(-[[:alnum:]]*[rR][[:alnum:]]*|--recursive)([[:space:]]|$)|(^|[;&(])[[:space:]]*rg[[:space:]]'
narrow='(--include[= ]|--glob[= ]|-g ?)["'"'"']?\*\.[[:alnum:]{]|[[:space:]](-[[:alnum:]]*[lLcq][[:alnum:]]*|--files[a-z-]*|--count|--quiet)([[:space:]]|$)'
# 옆 명령의 옵션을 좁힌 것으로 잘못 보지 않도록 따옴표 밖의 구분자에서 나눠 명령마다 본다.
# 파이프로 입력을 받는 rg는 폴더를 읽지 않으므로 앞의 |를 남겨 구별한다.
if [ "$tool" = Bash ]; then
  parts=$(printf '%s\n' "$text" | LC_ALL=C awk -v sq="'" '
    { all = all $0 "\n" }
    END {
      n = length(all)
      for (i = 1; i <= n; i++) {
        c = substr(all, i, 1); two = substr(all, i, 2)
        if (c == "\\" && quote != sq) { out = out two; i++; continue }
        if (quote != "") {
          if (c == quote) quote = ""
        } else if (c == sq || c == "\"") {
          quote = c
        } else if (two == "&&" || two == "||") {
          out = out "\n"; i++; continue
        } else if (c == "|") {
          out = out "\n|"
          if (two == "|&") i++
          continue
        } else if (c ~ /[;()]/ || (c == "&" && two != "&>" && substr(all, i - 1, 1) !~ /[<>]/)) {
          out = out "\n"; continue
        }
        out = out c
      }
      printf "%s", out
    }') || unreadable "awk가 명령을 나누지 못했다."
fi
if [ "$tool" = Bash ] && printf '%s\n' "$parts" | grep -E -e "$sweep" | grep -Evq -e "$narrow"; then
  block "폴더째 검색하면 비밀값이 든 설정 파일의 내용이 섞여 나올 수 있다. 확장자로 좁히거나(grep -r --include='*.go', rg -g '*.go') 파일 이름만 내거나(-l) git grep을 쓴다."
fi
exit 0

#!/bin/sh
# usage: sh diff-suspects.test.sh [<diff-suspects.sh 경로>]
# 임시 저장소에 파일을 더해 나온 "<종류> <파일>:<줄>" 목록을 기대값과 비교하고, 하나라도 다르면 exit 1.
set -eu
script=${1:-$(dirname "$0")/diff-suspects.sh}
script=$(cd "$(dirname "$script")" && pwd)/$(basename "$script")
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
cd "$dir"
git init -q .
git config user.name test; git config user.email test@example.invalid
git config commit.gpgsign false; git config core.autocrlf false
printf 'try {\n  a();\n} catch (e) {\n  log(e);\n}\n' > base.js
printf 'assert(a)\nkeep\n' > base.test.js
git add .; git commit -qm base
total=0; failed=0

# t <이름> <파일> <내용(printf 형식)> <기대 목록, 여러 개면 줄바꿈으로 나눈다>
t() {
  mkdir -p "$(dirname "$2")"
  printf "$3" > "$2"
  if out=$(sh "$script" 2>/dev/null); then rc=0; else rc=$?; fi
  got=$(printf '%s\n' "$out" | awk -F '\t' 'NF { print $1 " " $2 }')
  total=$((total + 1))
  if [ "$rc" != 0 ] || [ "$got" != "$4" ]; then
    failed=$((failed + 1))
    printf 'FAIL: %s (exit %s)\n  기대: %s\n  실제: %s\n' "$1" "$rc" "$4" "$got"
  fi
  git reset -q --hard; git clean -qfd
}

# 한 줄
t 'JS 한 줄 catch' a.js 'try { a(); } catch (e) {}\n' 'swallow a.js:1'
t 'Python 한 줄 except' a.py 'except ValueError: pass\n' 'swallow a.py:1'
t 'Go 에러 버리기' a.go '\t_ = err\n' 'swallow a.go:1'

# 여러 줄
t 'JS 여러 줄 catch' a.js 'try {\n  a();\n} catch (e) {\n}\n' 'swallow a.js:3'
t '빈 줄·주석만 있는 catch' a.js 'try {\n} catch {\n\n  // ignore\n}\n' 'swallow a.js:2'
t 'finally가 붙은 빈 catch' a.js 'try {\n} catch (e) {\n} finally {\n  b();\n}\n' 'swallow a.js:2'
t '이어진 빈 catch 두 개' A.java '} catch (A e) {\n} catch (B e) {\n}\n' 'swallow A.java:1
swallow A.java:2'
t 'C# 중괄호가 다음 줄' A.cs 'catch (Exception e) when (F(e))\r\n{\r\n}\r\n' 'swallow A.cs:1'
t 'Go 빈 if err' a.go 'if err := f(); err != nil {\n}\n' 'swallow a.go:1'
t 'Python 다음 줄 pass' a.py 'try:\n    f()\nexcept (A, B) as e:\n    pass\n' 'swallow a.py:3'

# 처리가 있으면 내지 않는다
t '처리하는 catch' a.js 'try {\n} catch (e) {\n  log(e);\n}\n' ''
t '처리하는 except' a.py 'except A:\n    passthrough()\n' ''
t '처리하는 if err' a.go 'if err != nil {\n\treturn err\n}\n' ''
t 'Promise catch 인자' a.js 'p.catch(handle)\n{\n}\n' ''
t '떨어진 hunk는 잇지 않음' base.js 'try {\n  a();\n} catch (err) {\n  log(e);\n}\n}\n' ''
t '테스트 파일의 빈 catch' a.test.js 'try {\n} catch (e) {\n}\n' ''

# 다른 종류
t 'lint 억제' a.go 'x() //nolint\n' 'suppress a.go:1'
t '지운 assertion' base.test.js 'keep\n' 'assert-del base.test.js:1'
t '테스트 skip' a.test.js 'it.skip("x")\n' 'skip a.test.js:1'
t '테스트 설정 변경' package.json '{}\n' 'check-config package.json:1'

total=$((total + 1))
if sh "$script" no-such-commit >/dev/null 2>&1; then rc=0; else rc=$?; fi
[ "$rc" = 2 ] || { failed=$((failed + 1)); echo "FAIL: 없는 커밋인데 exit $rc"; }

# 커밋이 없던 저장소의 시작점
total=$((total + 1))
if sh "$script" "$(git hash-object -t tree -w /dev/null)" >/dev/null 2>&1; then rc=0; else rc=$?; fi
[ "$rc" = 0 ] || { failed=$((failed + 1)); echo "FAIL: 빈 트리인데 exit $rc"; }

echo "$total개 중 $failed개 실패"
[ "$failed" = 0 ]

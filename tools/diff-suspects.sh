#!/bin/sh
# usage: sh diff-suspects.sh [<base>]
# <base>(없으면 HEAD)부터 작업 트리까지와 추적 안 된 파일의 diff에서,
# 실패를 가리거나 테스트 입력에서만 다르게 동작하는 변경일 수 있는 줄을 한 줄에 하나씩 낸다.
# 출력: <종류>\t<파일>:<줄>\t<줄 내용>  (찾은 게 없으면 stderr로 알림, <base>가 커밋이나 트리가 아니거나 diff를 끝까지 읽지 못하면 exit 2)
#   suppress      운영 파일에 더한 lint·타입·커버리지 억제
#   test-env      운영 파일에 더한 테스트 환경 판별
#   swallow       운영 파일에 더한 빈 에러 처리(주석만 있는 것 포함, 여러 줄이면 시작 줄)
#   skip          테스트 파일에 더한 skip·only·build 태그
#   timing        테스트 파일에 더한 대기, 아무 파일에 더한 숫자가 있는 retry·timeout
#   assert-del    테스트 파일에서 지운 assertion 줄(줄 번호는 바꾸기 전 파일 기준)
#   fixture       테스트 데이터·snapshot·golden 파일의 변경(파일마다 첫 변경 줄 하나)
#   check-config  lint·타입·테스트·빌드·CI 설정 파일의 변경(파일마다 첫 변경 줄 하나)
#   literal       운영 파일에 더한 리터럴이 같은 diff의 테스트 파일에도 있음
set -eu
base=${1:-HEAD}
git rev-parse -q --verify "$base^{tree}" >/dev/null || { echo "diff-suspects: bad base '$base'" >&2; exit 2; }
cd "$(git rev-parse --show-toplevel)"

{
  git -c core.quotePath=false diff -U0 --no-color --no-ext-diff "$base" --
  git -c core.quotePath=false ls-files --others --exclude-standard | while IFS= read -r f; do
    git -c core.quotePath=false diff --no-index -U0 --no-color --no-ext-diff /dev/null "$f" || [ $? -eq 1 ]
  done
  echo diff-suspects-end
} | awk -v q="'" '
function is_test(f) {
  return f ~ /(_test\.go|\.(test|spec)\.[cm]?[jt]sx?|_test\.py|_spec\.rb|Tests?\.cs)$/ ||
         f ~ /(^|\/)test_[^\/]*\.py$/ ||
         f ~ /(^|\/)(tests?|__tests__|spec)\// ||
         f ~ /\.Tests?\// ||
         is_fixture(f)
}
function is_fixture(f) {
  return f ~ /(^|\/)(testdata|__snapshots__|fixtures?|golden)\// ||
         f ~ /\.(snap|golden)$/
}
function is_config(f) {
  return f ~ /(^|\/)(\.eslintrc[^\/]*|eslint\.config\.[cm]?[jt]s|tsconfig[^\/]*\.json|\.golangci\.ya?ml|pyproject\.toml|setup\.cfg|\.flake8|tox\.ini|pytest\.ini|(jest|vitest|playwright)\.config\.[cm]?[jt]s|\.mocharc[^\/]*|\.editorconfig|\.globalconfig|Directory\.Build\.props|[^\/]*\.ruleset|package\.json|Makefile|[^\/]*\.csproj|[^\/]*\.runsettings|Cargo\.toml)$/ ||
         f ~ /(^|\/)\.github\/workflows\//
}
function strip(s) {
  gsub(/\/\*.*\*\//, "", s)
  sub(/(^|[ \t])(\/\/|#).*$/, "", s)
  gsub(/^[ \t]+|[ \t]+$/, "", s)
  return s
}
# formatter는 빈 처리 블록을 여러 줄로 나누므로, 이어서 더한 줄을 붙여 가며 블록이 비어 닫히는지 본다.
function swallow(  s, joined) {
  s = strip(text)
  if (pend != "" && ln == pendnext) {
    if (s == "") { pendnext = ln + 1; return }
    joined = pend " " s
    if (joined ~ empty) {
      found = 1
      printf "swallow\t%s:%d\t%s\n", file, pendln, pendtext
    } else if (joined ~ opener) { pend = joined; pendnext = ln + 1; return }
  }
  pend = ""
  if (text ~ /catch *(\([^)]*\))? *\{ *\}|except[^:]*: *pass|_ *= *err *$/ || s ~ empty || s ~ /_ *= *err$/) emit("swallow", ln)
  else if (s ~ opener) { pend = s; pendln = ln; pendtext = text; pendnext = ln + 1 }
}
function emit(kind, n) { found = 1; printf "%s\t%s:%d\t%s\n", kind, file, n, text }
BEGIN {
  litre = "\"[^\"][^\"][^\"][^\"]*\"|" q "[^" q "][^" q "][^" q "][^" q "]*" q "|[0-9][0-9][0-9][0-9]*"
  np = 0
  head = "catch *(\\(.*\\))?( *when *\\(.*\\))?"
  goerr = "if .*[Ee]rr[A-Za-z0-9_]* *!= *nil"
  opener = "(^|[^A-Za-z0-9_.])" head " *\\{?$|" goerr " *\\{$|^except([ (].*)?:$"
  empty = "(^|[^A-Za-z0-9_.])" head " *\\{ *\\}|" goerr " *\\{ *\\}|^except([ (].*)?: *(pass|\\.\\.\\.)$"
}
/^diff-suspects-end$/ { complete = 1; next }
/^diff / { inh = 0; next }
!inh && /^--- / {
  ofile = substr($0, 5); sub(/^a\//, "", ofile)
  next
}
!inh && /^\+\+\+ / {
  file = substr($0, 5); sub(/^b\//, "", file)
  if (file == "/dev/null") file = ofile
  test = is_test(file)
  config = is_config(file)
  fixture = is_fixture(file)
  pend = ""
  next
}
/^@@ / {
  inh = 1
  h = $0; sub(/^@@ -/, "", h); o = h; sub(/[, ].*$/, "", o)
  sub(/^[^+]*\+/, "", h); sub(/[, ].*$/, "", h)
  oln = o + 0; ln = h + 0
  next
}
/^[-+]/ {
  text = substr($0, 2)
  sub(/\r$/, "", text)
  n = (substr($0, 1, 1) == "+") ? ln : oln
  if (config && !(file in configseen)) { configseen[file] = 1; emit("check-config", n) }
  if (fixture && !(file in fixtureseen)) { fixtureseen[file] = 1; emit("fixture", n) }
}
/^-/ {
  if (test && text ~ /[Aa]ssert|expect\(|Equal|[Ss]hould|require\.|t\.(Error|Fatal)|\.to(Be|Equal)|Verify\(/) emit("assert-del", oln)
  oln++
  next
}
/^\+/ {
  if (test) {
    if (text ~ /\.(skip|only|todo)\(|(^|[^A-Za-z_])(xit|xdescribe|fit|fdescribe)\(|t\.Skip|#\[ignore\]|@Disabled|pytest\.mark\.(skip|xfail)|\[Ignore|Skip *=|^\/\/ *(go:build|\+build) /) emit("skip", ln)
    if (text ~ /[Ss]leep\(|waitForTimeout|setTimeout\(|Task\.Delay|time\.After/) emit("timing", ln)
  } else {
    if (text ~ /eslint-disable|@ts-ignore|@ts-expect-error|nolint|# *noqa|# *type: *ignore|#!?\[allow\(|@SuppressWarnings|SuppressMessage|pragma warning disable|<NoWarn>|istanbul ignore|c8 ignore/) emit("suppress", ln)
    if (text ~ /NODE_ENV|testing\.Testing\(\)|IS_TEST|isTest|JEST_WORKER_ID|PYTEST_CURRENT_TEST/) emit("test-env", ln)
    swallow()
  }
  if (text ~ /([Rr]etr(y|ies)|[Tt]imeout).*[0-9]/ && !(test && text ~ /[Ss]leep\(|waitForTimeout|setTimeout\(|Task\.Delay|time\.After/)) emit("timing", ln)
  s = text
  while (match(s, litre)) {
    lit = substr(s, RSTART, RLENGTH)
    if (test) tlit[lit] = 1
    else { np++; plit[np] = lit; ploc[np] = file ":" ln; ptext[np] = text }
    s = substr(s, RSTART + RLENGTH)
  }
  ln++
}
END {
  for (i = 1; i <= np; i++)
    if (plit[i] in tlit && !((ploc[i]) in seen)) {
      seen[ploc[i]] = 1
      found = 1
      printf "literal\t%s\t%s\n", ploc[i], ptext[i]
    }
  if (!complete) {
    print "diff-suspects: diff를 끝까지 읽지 못해 결과가 불완전하다" | "cat 1>&2"
    exit 2
  }
  if (!found) print "diff-suspects: 의심 줄 없음" | "cat 1>&2"
}
'

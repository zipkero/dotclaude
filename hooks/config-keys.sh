#!/bin/sh
# 사용법: config-keys.sh <파일>  또는  config-keys.sh <저장소> <ref>:<경로>
# 키 경로와 값의 종류만 출력한다. 연결 문자열처럼 키 이름으로는 비밀값인지 알 수 없는 것이 있어 문자열·숫자 값은 모두 가린다.
set -u

case $# in
  1) name=$1; src=$(cat -- "$1" 2>/dev/null) || { echo "읽을 수 없음: $1" >&2; exit 1; } ;;
  2) name=$2; src=$(git -C "$1" show "$2" 2>/dev/null) || { echo "읽을 수 없음: $1 $2" >&2; exit 1; } ;;
  *) echo "사용법: config-keys.sh <파일> | <저장소> <ref>:<경로>" >&2; exit 1 ;;
esac

case $name in
  *.[Jj][Ss][Oo][Nn])
    # 파서 오류 문구에 원문이 섞일 수 있어 stderr를 버린다.
    printf '%s\n' "$src" | tr -d '\r' | LC_ALL=C sed -e '1s/^\xEF\xBB\xBF//' -e '/^[[:space:]]*\/\//d' \
      | jq -r 'paths(type != "object" and type != "array") as $p
          | getpath($p) as $v
          | ($p | map(tostring) | join(":")) + " = "
            + (if ($v | type) == "boolean" or $v == null then ($v | tostring)
               elif $v == "" then "(빈 값)"
               else "<" + ($v | type) + ">" end)' 2>/dev/null \
      || { echo "JSON으로 읽지 못함: $name" >&2; exit 1; }
    ;;
  *.[Cc][Oo][Nn][Ff][Ii][Gg])
    printf '%s\n' "$src" | tr -d '\r' | sed -n \
      -e 's/.*<add[[:space:]][^>]*key="\([^"]*\)".*/appSettings:\1 = <masked>/p' \
      -e 's/.*<add[[:space:]][^>]*name="\([^"]*\)".*/name:\1 = <masked>/p'
    ;;
  *) echo "지원하지 않는 형식: $name" >&2; exit 1 ;;
esac

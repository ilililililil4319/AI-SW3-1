#!/usr/bin/env bash
# [서버 안] 요구사항 4: 키가 파일이나 셸 기록에 남았는지 확인하고, 셸 기록에 있으면 그 줄을 지운다.
source "$(dirname "$0")/../lib.sh"
[ -n "${AI_API_KEY:-}" ] || stop "키를 비교해야 하므로 unset 하기 전에 실행하세요."
start_log 04_key_cleanup "남은 키 값 확인과 제거"
# 키는 파이프로만 넘긴다. 명령 뒤에 적으면 ps 화면에 보일 수 있다.
hits() { grep -rlF -f <(printf '%s\n' "$AI_API_KEY") "$HOME" 2>/dev/null; }
section "홈 폴더 전체에서 키 값이 든 파일"
found="$(hits)"
say "검사한 폴더: $HOME, 키가 든 파일: $(printf '%s' "$found" | grep -c .)개"
[ -z "$found" ] || say "$found"
H="$HOME/.bash_history"
if [ -f "$H" ] && grep -qF -f <(printf '%s\n' "$AI_API_KEY") "$H"; then
  tmp="$(mktemp)"; grep -vF -f <(printf '%s\n' "$AI_API_KEY") "$H" > "$tmp"; cat "$tmp" > "$H"; rm -f "$tmp"
  say "셸 기록에서 키가 든 줄을 지웠습니다."
fi
section "다시 확인"
found="$(hits)"
[ -z "$found" ] || stop "아직 키가 든 파일이 있습니다: $found"
say "✅ 키가 든 파일 0개"
finish
say "마지막으로 unset AI_API_KEY 를 직접 입력하세요. (스크립트는 내 터미널의 환경변수를 지울 수 없습니다)"

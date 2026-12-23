#!/usr/bin/env bash
# [서버 안] 보너스: 끄기 전(before)과 다시 켠 뒤(after)를 비교하는 표
source "$(dirname "$0")/../lib.sh"
MODE="${1:-}"; SAVE="$HOME/.sw3-before"
[[ "$MODE" == before || "$MODE" == after ]] || stop "뒤에 before 또는 after를 적으세요."
meta() { local t; t="$(curl -fsS -m 5 -X PUT "$META/api/token" -H 'X-aws-ec2-metadata-token-ttl-seconds: 60')" && curl -fsS -m 5 -H "X-aws-ec2-metadata-token: $t" "$META/meta-data/$1"; }
META="${META:-http://169.254.169.254/latest}"
have() { if [ -f "$1" ]; then echo 있음; else echo 없음; fi; }
snapshot() {
  echo "인스턴스 ID|$(meta instance-id)"
  echo "공인 IPv4 주소|$(meta public-ipv4)"
  echo "사설 IPv4 주소|$(meta local-ipv4)"
  echo "디스크 파일(~/keep.txt)|$(have "$HOME/keep.txt")"
  echo "메모리 파일(/dev/shm/memo.txt)|$(have /dev/shm/memo.txt)"
  echo "설치한 Nginx|$(systemctl is-active nginx)"
  echo "부팅 번호|$(cut -c1-8 /proc/sys/kernel/random/boot_id)"
  echo "터미널의 AI_API_KEY|$([ -n "${AI_API_KEY:-}" ] && echo 있음 || echo 없음)"
}
start_log "05_stop_start_$MODE" "껐다 켜기 비교 ($MODE)"
if [ "$MODE" = before ]; then
  echo "디스크에 쓴 메모" > "$HOME/keep.txt"; echo "메모리에 쓴 메모" > /dev/shm/memo.txt
  snapshot > "$SAVE"; section "끄기 전 상태"; say '```text'; say "$(cat "$SAVE")"; say '```'
else
  [ -f "$SAVE" ] || stop "before를 먼저 실행하세요."
  now="$(snapshot)"
  [ "$(grep '^부팅 번호' "$SAVE")" != "$(grep '^부팅 번호' <<<"$now")" ] || stop "부팅 번호가 같습니다. 아직 껐다 켜지 않았습니다."
  section "껐다 켠 뒤 비교"
  say "| 항목 | 끄기 전 | 다시 켠 뒤 | 결과 |"; say "| --- | --- | --- | --- |"
  while IFS='|' read -r name old; do
    new="$(grep -F "$name|" <<<"$now" | cut -d'|' -f2)"
    if [ "$old" = "$new" ]; then r=그대로; else r="사라지거나 바뀜"; fi
    say "| $name | $old | $new | $r |"
  done < "$SAVE"
fi
finish

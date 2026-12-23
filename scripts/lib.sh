#!/usr/bin/env bash
# 모든 스크립트가 함께 쓰는 도구: 명령과 출력을 "$ 명령" + 결과 모양으로 보여 주고 파일에도 남긴다.
set -uo pipefail
export LC_ALL=C.UTF-8 AWS_PAGER="" TZ=UTC
SW3_NAME="${SW3_NAME:-sw3-server}"
SW3_KEY="${SW3_KEY:-sw3-key}"
SW3_SG="${SW3_SG:-sw3-sg}"
SW3_REGION="ap-northeast-2"
SW3_STATE="${SW3_STATE:-$HOME/.sw3-ids}"
LOG_DIR="${LOG_DIR:-$HOME/sw3-logs}"
LOG_FILE=/dev/null

# 가리기: API 키 전체, 계정 번호 가운데 4자리, SSH 허용 IP와 접속해 온 IP의 뒤 두 칸
mask() {
  local text; text="$(cat)"
  if [ -n "${AI_API_KEY:-}" ]; then text="${text//"$AI_API_KEY"/[API 키 가림]}"; fi
  printf '%s\n' "$text" | sed -E \
    -e 's/(arn:aws:(iam|sts)::[0-9]{4})[0-9]{4}([0-9]{4})/\1****\3/g' \
    -e 's/("Account": "[0-9]{4})[0-9]{4}([0-9]{4}")/\1****\2/g' \
    -e 's#([0-9]{1,3}\.[0-9]{1,3})\.[0-9]{1,3}\.[0-9]{1,3}/32#\1.xxx.xxx/32#g' \
    -e 's/(Last login: .* from [0-9]{1,3}\.[0-9]{1,3})\.[0-9]{1,3}\.[0-9]{1,3}/\1.xxx.xxx/'
}
say() { printf '%s\n' "$*" | tee -a "$LOG_FILE"; }
start_log() {
  mkdir -p "$LOG_DIR"; LOG_FILE="$LOG_DIR/$1.md"; : > "$LOG_FILE"
  say "# $2"; say ""; say "실행 시각: $(date -u '+%Y-%m-%d %H:%M:%S UTC') (한국 시간은 +9시간)"
}
section() { say ""; say "## $*"; say ""; }
# run '명령': 화면에 보이는 명령과 실제로 실행하는 명령이 언제나 같다.
run() {
  local out code
  out="$(bash -o pipefail -c "$1" 2>&1)"; code=$?
  say '```text'; say "\$ $1"
  [ -z "$out" ] || printf '%s\n' "$out" | mask | tee -a "$LOG_FILE"
  [ "$code" -eq 0 ] || say "[종료 코드 $code]"
  say '```'
  return "$code"
}
stop() { say ""; say "[중단] $*"; exit 1; }
finish() { say ""; say "완료! 이 화면을 복사해서 전달하세요. (저장 위치: $LOG_FILE)"; }

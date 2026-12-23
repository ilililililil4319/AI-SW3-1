#!/usr/bin/env bash
# [서버 안] 요구사항 4: 환경변수의 키로 AI API 1번 호출
source "$(dirname "$0")/../lib.sh"
[ -n "${AI_API_KEY:-}" ] || stop "AI_API_KEY가 없습니다. read -rsp 'API 키: ' AI_API_KEY 다음에 export AI_API_KEY 를 실행하세요."
APP="$(cd "$(dirname "$0")/../../app" && pwd)/call_once.py"
start_log 03_ai "AI API 호출"
section "환경변수 설정 확인 (값은 출력하지 않고 개수만)"
run 'printenv | grep -c ^AI_API_KEY='
section "호출"
run "python3 $APP" || stop "호출 실패입니다. 위 상태 코드와 본문을 그대로 전달하세요."
finish

#!/usr/bin/env bash
# [CloudShell] 요구사항 5: 누가 언제 만들고 종료했는지 CloudTrail에서 찾기
source "$(dirname "$0")/../lib.sh"
[ -f "$SW3_STATE" ] || stop "02_resources.sh를 먼저 실행한 기록이 없습니다."
source "$SW3_STATE"
start_log 04_cloudtrail "CloudTrail 이벤트 기록"
section "인스턴스 $IID 의 생성과 종료"
q="aws cloudtrail lookup-events --region $SW3_REGION --lookup-attributes AttributeKey=ResourceName,AttributeValue=$IID --query 'Events[?EventName==\`RunInstances\` || EventName==\`TerminateInstances\`].[EventTime,EventName,Username]' --output text"
run "$q" || stop "이벤트를 조회하지 못했습니다."
found="$(eval "$q")"
for e in RunInstances TerminateInstances; do
  grep -qw "$e" <<<"$found" || stop "$e 이벤트가 아직 없습니다. 5~15분 뒤 다시 실행하세요."
  say "✅ $e 확인 ($IID)"
done
finish

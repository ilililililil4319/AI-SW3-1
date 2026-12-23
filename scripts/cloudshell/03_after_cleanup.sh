#!/usr/bin/env bash
# [CloudShell] 요구사항 5: 지운 뒤 다시 조회. 이 스크립트는 읽기만 하고 아무것도 지우지 않는다.
source "$(dirname "$0")/../lib.sh"
[ -f "$SW3_STATE" ] || stop "02_resources.sh를 먼저 실행한 기록이 없습니다."
source "$SW3_STATE"
start_log 03_after_cleanup "정리 후 다시 조회"
R="--region $SW3_REGION"; left=0
check() { # check 설명 기대값 실제값
  if [ "$2" = "$3" ]; then say "✅ $1: $3"; else say "❌ $1: ${3:-조회 실패} (기대: $2)"; left=1; fi
}
section "EC2 인스턴스 상태"
state_q="aws ec2 describe-instances $R --filters Name=instance-id,Values=$IID --query 'Reservations[].Instances[].State.Name' --output text"
run "$state_q"; s="$(eval "$state_q")" && [ -z "$s" ] && s=terminated
check "인스턴스" terminated "$s"
count() { section "$1"; run "$2"; check "$1 개수" 0 "$(eval "$2")"; }
count "꺼지지 않은 인스턴스 (리전 전체)" "aws ec2 describe-instances $R --filters Name=instance-state-name,Values=pending,running,stopping,stopped --query 'length(Reservations[].Instances[])'"
count "EBS 볼륨" "aws ec2 describe-volumes $R --query 'length(Volumes)'"
count "키페어" "aws ec2 describe-key-pairs $R --query 'length(KeyPairs)'"
count "탄력적 IP" "aws ec2 describe-addresses $R --query 'length(Addresses)'"
count "스냅샷" "aws ec2 describe-snapshots $R --owner-ids self --query 'length(Snapshots)'"
section "보안 그룹 (default만 남아야 정상)"
run "aws ec2 describe-security-groups $R --query 'SecurityGroups[].[GroupId,GroupName]' --output text"
check "지운 보안 그룹 $SID 남은 수" 0 "$(aws ec2 describe-security-groups $R --query "length(SecurityGroups[?GroupId=='$SID'])")"
[ "$left" -eq 0 ] || stop "아직 남은 것이 있습니다. ❌ 줄을 확인하고, 지운 뒤 다시 실행하세요."
finish

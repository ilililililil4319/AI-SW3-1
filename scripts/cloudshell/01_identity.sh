#!/usr/bin/env bash
# [CloudShell] 요구사항 1: 지금 누구로 접속했는지 확인
source "$(dirname "$0")/../lib.sh"
start_log 01_identity "실습용 IAM 사용자 확인"
section "계정 번호와 사용자 ARN"
run 'aws sts get-caller-identity' || stop "로그인 정보를 확인하지 못했습니다."
arn="$(aws sts get-caller-identity --query Arn --output text)"
case "$arn" in
  *:root) stop "루트 계정입니다. 로그아웃하고 IAM 사용자로 다시 로그인하세요." ;;
  *:user/*) say "✅ 루트가 아닌 IAM 사용자입니다." ;;
  *) stop "IAM 사용자가 아닙니다: 가입 방식이나 로그인 방법을 확인하세요." ;;
esac
section "리전"
run 'echo "$AWS_REGION"'
[ "${AWS_REGION:-}" = "$SW3_REGION" ] || stop "서울 리전이 아닙니다. 콘솔 오른쪽 위에서 아시아 태평양(서울)을 고르고 CloudShell을 새로 여세요."
say "✅ 서울 리전입니다."
finish

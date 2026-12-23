#!/usr/bin/env bash
# [내 노트북 WSL] 요구사항 2: 키 파일 권한 확인 후 SSH 접속.  사용법: bash scripts/local/01_key_and_ssh.sh <공인 IP>
source "$(dirname "$0")/../lib.sh"
IP="${1:-}"; [[ "$IP" =~ ^[0-9]+(\.[0-9]+){3}$ ]] || stop "공인 IP를 뒤에 적으세요. 예: bash scripts/local/01_key_and_ssh.sh 203.0.113.10"
start_log 01_key_and_ssh "키 파일 권한과 SSH 접속"
KEY="$HOME/.ssh/$SW3_KEY.pem"
[ -f "$KEY" ] || stop "키 파일이 없습니다: ~/.ssh/$SW3_KEY.pem"
section "키 파일 권한 (나만 읽기 = 400)"
run "stat -c '%a %A %n' ~/.ssh/$SW3_KEY.pem"
[ "$(stat -c %a "$KEY")" = 400 ] || stop "권한이 400이 아닙니다. chmod 400 ~/.ssh/$SW3_KEY.pem 을 먼저 실행하세요."
section "서버에 접속해 명령 실행"
run "ssh -i ~/.ssh/$SW3_KEY.pem -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new ubuntu@$IP 'hostname; whoami; uptime -p'" || stop "접속하지 못했습니다. 위 오류 문장을 그대로 전달하세요."
finish

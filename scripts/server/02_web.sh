#!/usr/bin/env bash
# [서버 안] 요구사항 3: Nginx 설치 → 내 페이지 → HTTP 200 확인
source "$(dirname "$0")/../lib.sh"
PAGE="$(cd "$(dirname "$0")/../../app" && pwd)/index.html"
start_log 02_web "웹 서버 실행과 응답 확인"
section "설치"
run 'sudo apt-get -o DPkg::Lock::Timeout=300 -qq update' || stop "패키지 목록을 받지 못했습니다."
run 'sudo DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 -qq -y install nginx > /dev/null && nginx -v' || stop "Nginx 설치 실패"
section "내 페이지 놓기"
run "sudo install -m 644 $PAGE /var/www/html/index.html" || stop "페이지를 놓지 못했습니다."
section "실행"
run 'sudo systemctl enable --now nginx' || stop "Nginx 실행 실패"
run 'systemctl is-active nginx'
section "응답 확인"
run 'curl -sSI http://localhost' || stop "웹 서버가 응답하지 않습니다."
run "curl -sS http://localhost | grep '<h1>'"
[ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost)" = 200 ] || stop "200이 아닙니다."
say "✅ HTTP 200"
finish

#!/usr/bin/env bash
# [서버 안] 요구사항 2: 정말 인스턴스 안인지 확인
source "$(dirname "$0")/../lib.sh"
start_log 01_inside "인스턴스 안에서 확인"
section "컴퓨터 이름과 사용자"
run 'hostname' && run 'whoami'
section "운영체제와 Python"
run 'grep PRETTY_NAME /etc/os-release' && run 'python3 --version'
section "인스턴스 식별자 (서버 안에서만 열리는 주소)"
run 'T=$(curl -fsS -m 5 -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60") && curl -fsS -m 5 -H "X-aws-ec2-metadata-token: $T" http://169.254.169.254/latest/meta-data/instance-id' || stop "여기는 EC2 인스턴스 안이 아닌 것 같습니다."
finish

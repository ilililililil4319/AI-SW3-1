# 실습 안내서 (순서대로 따라 하기)

일하는 곳이 세 군데입니다. 명령을 넣기 전에 지금 어디인지 먼저 봅니다.

| 장소 | 여는 법 | 하는 일 |
| --- | --- | --- |
| AWS 콘솔, CloudShell | 브라우저 | 서버 만들기, 조회, 삭제 |
| 내 노트북 (WSL) | VSCode 터미널에서 `wsl` | 키 보관, SSH 접속 |
| 서버 안 | SSH로 접속한 뒤 | 웹 서버, AI 호출 |

서버 안에서는 프롬프트가 `ubuntu@ip-172-...`로 시작합니다.

3~7단계는 같은 와이파이에서 이어서 합니다. 와이파이가 바뀌면 내 IP도 바뀌어 SSH가 막힙니다.

## 1. 계정 준비 (루트 사용자로 하는 마지막 일)

1. 새로 가입한다면 Sign up for AWS (advanced)를 고릅니다. (new) 방식은 리전을 고를 수 없고 IAM 사용자로 콘솔에 로그인할 수 없어 이 미션을 할 수 없습니다.
2. 콘솔 오른쪽 위에 리전 선택기가 있는지 보고 아시아 태평양(서울) `ap-northeast-2`를 고릅니다.
3. 오른쪽 위 계정 이름 → 보안 자격 증명 → MFA 디바이스 할당에서 인증 앱을 등록합니다.
4. Billing and Cost Management에서 무료 플랜인지 유료 플랜인지 확인합니다. 유료이면 Budgets에서 예산 알림을 만듭니다.

## 2. 실습용 IAM 사용자

1. IAM → 사용자 → 사용자 생성, 이름은 `sw3-user`
2. AWS Management Console 액세스 권한 제공을 체크하고 비밀번호를 정합니다.
3. 직접 정책 연결에서 세 개만 고릅니다.
   - `AmazonEC2FullAccess`
   - `AWSCloudShellFullAccess`
   - `AWSCloudTrail_ReadOnlyAccess`
4. 콘솔 로그인 URL을 적어 두고 루트에서 로그아웃합니다.
5. 그 URL에서 `sw3-user`로 로그인하고 서울 리전을 고릅니다.
6. 화면 아래 CloudShell을 열고 한 줄씩 넣습니다.

```bash
git clone https://github.com/ilililililil4319/AI-SW3-1.git
```

```bash
cd AI-SW3-1
```

```bash
bash scripts/cloudshell/01_identity.sh
```

## 3. 키페어와 서버

EC2 → 인스턴스 → 인스턴스 시작에서 아래처럼 고릅니다. 이름이 다르면 스크립트가 찾지 못합니다.

| 칸 | 값 |
| --- | --- |
| 이름 | `sw3-server` |
| 운영체제 | Ubuntu Server 24.04 LTS, 64비트(x86) |
| 인스턴스 유형 | `t3.micro` |
| 키 페어 | 새로 생성: `sw3-key`, RSA, `.pem` |
| 퍼블릭 IP 자동 할당 | 활성화 |
| 보안 그룹 | 새로 생성: `sw3-sg` |
| SSH 허용 | 내 IP |
| HTTP, HTTPS 허용 | 체크하지 않음 |
| 스토리지 | 8 GiB, gp3 |
| 고급 세부 정보 → 크레딧 사양 | 표준 |

내 IP를 골랐을 때 `2406:...`처럼 콜론(`:`)이 든 IPv6 주소가 들어가면, 사용자 지정으로 바꾸고 IPv4 주소를 직접 적습니다. 서버의 공인 IP가 IPv4라서 IPv6 규칙으로는 접속할 수 없습니다. 내 IPv4는 https://checkip.amazonaws.com 에서 보고, 뒤에 `/32`를 붙입니다.

만든 뒤 CloudShell에서 목록을 남깁니다.

```bash
bash scripts/cloudshell/02_resources.sh
```

## 4. 키 보관과 SSH 접속 (내 노트북 WSL)

`<윈도우이름>`과 `<공인IP>`는 내 값으로 바꿉니다.

```bash
mkdir -p ~/codyssey/본과정
```

```bash
cd ~/codyssey/본과정
```

```bash
git clone https://github.com/ilililililil4319/AI-SW3-1.git
```

```bash
cd AI-SW3-1
```

```bash
mkdir -p ~/.ssh
```

```bash
mv /mnt/c/Users/<윈도우이름>/Downloads/sw3-key.pem ~/.ssh/
```

```bash
chmod 400 ~/.ssh/sw3-key.pem
```

```bash
bash scripts/local/01_key_and_ssh.sh <공인IP>
```

```bash
ssh -i ~/.ssh/sw3-key.pem ubuntu@<공인IP>
```

## 5. 서버 안: 확인과 웹 서버

```bash
git clone https://github.com/ilililililil4319/AI-SW3-1.git
```

```bash
cd AI-SW3-1
```

```bash
bash scripts/server/01_inside.sh
```

```bash
bash scripts/server/02_web.sh
```

## 6. 서버 안: AI API

키는 Google AI Studio(https://aistudio.google.com/apikey)에서 결제 수단 없이 만듭니다. 무료 등급에 보낸 내용은 구글의 제품 개선에 쓰일 수 있고 사람이 읽을 수도 있으므로 개인정보를 보내지 않습니다.

첫 줄은 키를 물어보는 명령입니다. 꼭 이 줄만 먼저 넣고, 키를 붙여 넣은 뒤 Enter를 누릅니다. 글자가 안 보이는 것이 정상입니다.

```bash
read -rsp 'API 키: ' AI_API_KEY
```

```bash
export AI_API_KEY
```

```bash
bash scripts/server/03_ai.sh
```

모델 이름 오류(404)가 나면 쓸 수 있는 이름을 봅니다.

```bash
python3 app/call_once.py --models
```

그중 하나로 바꾸어 `03_ai.sh`를 다시 실행합니다.

```bash
export AI_MODEL=<모델이름>
```

## 7. 보너스: 껐다 켜기 (꼭 정리하기 전에)

```bash
bash scripts/server/05_stop_start.sh before
```

셸 기록을 파일로 내려놓고, 남은 키를 검사한 뒤 지웁니다.

```bash
history -a
```

```bash
bash scripts/server/04_key_cleanup.sh
```

```bash
unset AI_API_KEY
```

```bash
printenv | grep -c AI_API_KEY
```

`0`이 나오면 `exit`로 나옵니다. 콘솔에서 인스턴스 중지 → 중지됨 확인 → 인스턴스 시작 → 새 공인 IP 확인 순서로 진행합니다. 재부팅은 IP가 바뀌지 않으므로 쓰지 않습니다.

새 IP로 SSH 접속한 뒤 비교표를 만듭니다.

```bash
cd ~/AI-SW3-1
```

```bash
bash scripts/server/05_stop_start.sh after
```

CloudShell에서 바뀐 IP를 다시 기록합니다.

```bash
bash scripts/cloudshell/02_resources.sh 02_resources_after_restart
```

## 8. 정리

서버 기록을 모두 옮겼는지 먼저 확인합니다. 종료한 서버는 되살릴 수 없습니다.

1. EC2 → 인스턴스 → `sw3-server` → 인스턴스 종료(삭제), 종료됨이 될 때까지 기다리기
2. EC2 → 키 페어 → `sw3-key` 삭제
3. EC2 → 보안 그룹 → `sw3-sg` 삭제 (`default`는 그대로 둡니다)
4. CloudShell에서 다시 조회

```bash
bash scripts/cloudshell/03_after_cleanup.sh
```

```bash
bash scripts/cloudshell/04_cloudtrail.sh
```

5. 노트북에서 키 파일 삭제

```bash
rm -f ~/.ssh/sw3-key.pem
```

```bash
ls ~/.ssh/sw3-key.pem
```

`No such file or directory`가 나오면 정상입니다.

6. Google AI Studio에서 실습용 API 키 삭제

## 막혔을 때

| 화면에 보이는 말 | 뜻 | 할 일 |
| --- | --- | --- |
| `Connection timed out` | 내 IP가 바뀌었거나<br>공인 IP를 잘못 적음 | 보안 그룹의 SSH 출처를<br>내 IP로 다시 저장 |
| `UNPROTECTED PRIVATE KEY FILE` | 키 파일을 남도<br>읽을 수 있음 | `chmod 400` |
| `Permission denied (publickey)` | 사용자 이름이나<br>키가 다름 | `ubuntu`와 `sw3-key.pem` 확인 |
| `UnauthorizedOperation`<br>`AccessDenied` | IAM 권한이 부족함 | 정책 3개 확인 |

오류가 나면 바로 고치지 말고 화면의 글자를 먼저 복사해 둡니다. 제출 문서에 필요합니다.

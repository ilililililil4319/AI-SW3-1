# 클라우드 인스턴스 및 AI API 실행 기록

명령 출력의 시각은 UTC이고 한국 시간은 9시간을 더한 값입니다. 계정 번호 가운데 4자리와 SSH 허용 IP의 뒤 두 칸은 공개 저장소라서 가렸습니다.

## 1. 실습용 IAM 사용자

루트 사용자는 계정의 모든 일을 할 수 있어서, 비밀번호가 새면 피해를 막기 어렵다. 그래서 루트에는 MFA를 걸어 두고, 필요한 정책만 붙인 `sw3-user`로 바꾸어 실습했다. 붙인 정책은 `AmazonEC2FullAccess`, `AWSCloudShellFullAccess`, `AWSCloudTrail_ReadOnlyAccess`이고, 비밀번호 변경용 `IAMUserChangePassword`는 자동으로 붙었다.

### 1-1. 콘솔 화면에 보인 글자

루트 사용자에는 MFA를 등록했다. (가상 디바이스 `my-phone`, 2026-12-23) 그 뒤 실습용 사용자로 다시 로그인했다.

```text
계정 메뉴
 haha-study (4149-****-4825)
 sw3-user
리전 선택
 아시아 태평양(서울)
```

### 1-2. 계정 번호와 사용자 ARN

`scripts/cloudshell/01_identity.sh`, 2026-12-23 08:13:24 UTC (한국 시간 17:13:24)

```text
$ aws sts get-caller-identity
{
    "UserId": "AIDAWBG5EIZU4FRZY6OSF",
    "Account": "4149****4825",
    "Arn": "arn:aws:iam::4149****4825:user/sw3-user"
}
$ echo "$AWS_REGION"
ap-northeast-2
```

루트가 아닌 IAM 사용자이고, 서울 리전이다.

## 2. 인스턴스와 SSH 접속

### 2-1. 인스턴스 식별자와 생성 시각

`scripts/cloudshell/02_resources.sh`, 2026-12-24 14:04:03 UTC (한국 시간 23:04:03)

```text
$ aws ec2 describe-instances --region ap-northeast-2 --instance-ids i-0ee9dc9c786c4bbde --query 'Reservations[].Instances[].{Id:InstanceId,Type:InstanceType,State:State.Name,Launch:LaunchTime,PublicIp:PublicIpAddress,PrivateIp:PrivateIpAddress,Key:KeyName}' --output table
--------------------------------------------
|             DescribeInstances            |
+------------+-----------------------------+
|  Id        |  i-0ee9dc9c786c4bbde        |
|  Key       |  sw3-key                    |
|  Launch    |  2026-12-24T13:44:06+00:00  |
|  PrivateIp |  172.31.34.20               |
|  PublicIp  |  13.209.6.92                |
|  State     |  running                    |
|  Type      |  t3.micro                   |
+------------+-----------------------------+
```

CPU 크레딧 방식:

```text
$ aws ec2 describe-instance-credit-specifications --region ap-northeast-2 --instance-ids i-0ee9dc9c786c4bbde --query 'InstanceCreditSpecifications[].CpuCredits' --output text
standard
```

디스크(EBS 볼륨):

```text
$ aws ec2 describe-volumes --region ap-northeast-2 --filters Name=attachment.instance-id,Values=i-0ee9dc9c786c4bbde --query 'Volumes[].{Id:VolumeId,GiB:Size,Type:VolumeType,State:State,Created:CreateTime,DeleteWithInstance:Attachments[0].DeleteOnTermination}' --output table
------------------------------------------------------------
|                      DescribeVolumes                     |
+---------------------+------------------------------------+
|  Created            |  2026-12-24T13:44:07.563000+00:00  |
|  DeleteWithInstance |  True                              |
|  GiB                |  8                                 |
|  Id                 |  vol-0184eff6703d03240             |
|  State              |  in-use                            |
|  Type               |  gp3                               |
+---------------------+------------------------------------+
```

### 2-2. 키페어

| 항목 | 값 |
| --- | --- |
| 이름 | `sw3-key` |
| 보관 위치 | 내 노트북 WSL의 `~/.ssh/sw3-key.pem` |
| 생성 시각 | 2026-12-24 13:40:26 UTC<br>(한국 시간 22:40:26) |

```text
$ aws ec2 describe-key-pairs --region ap-northeast-2 --key-names sw3-key --query 'KeyPairs[].{Name:KeyName,Id:KeyPairId,Created:CreateTime}' --output table
--------------------------------------------------------------------------
|                            DescribeKeyPairs                            |
+-----------------------------------+-------------------------+----------+
|              Created              |           Id            |  Name    |
+-----------------------------------+-------------------------+----------+
|  2026-12-24T13:40:26.865000+00:00 |  key-04a239bc1fbce4d75  |  sw3-key |
+-----------------------------------+-------------------------+----------+
```

#### 키 파일을 잃어버리면

프라이빗 키는 만들 때 한 번만 받을 수 있고 AWS도 보관하지 않는다. 그래서 잃어버리면 다시 내려받을 수 없다.

| 구분 | 영향 |
| --- | --- |
| SSH 접속 | 이 키로는 더 이상 서버에 들어갈 수 없음 |
| 서버와 웹 서버 | 계속 동작하고 요금도 계속 나감 |
| 할 수 없는 일 | 서버 안의 설정 수정, 파일 가져오기, 오류 확인 |
| 되찾는 방법 | 디스크를 다른 서버에 연결해 새 공개 키를 넣거나,<br>새 키로 서버를 다시 만들기 |
| 남에게 새어 나가면 | 서버에 등록된 공개 키를 지우고 새 키로 바꾸기.<br>AWS에서 키페어만 지우면 서버 안의 공개 키는 남음 |

그래서 키 파일은 노트북의 `~/.ssh` 한 곳에만 두고 권한을 400으로 잠갔다. 이번에는 서버를 종료했으므로 키도 지웠다.

### 2-3. 접속 전 키 파일 권한과 접속 결과

`scripts/local/01_key_and_ssh.sh`, 2026-12-24 14:08:26 UTC (한국 시간 23:08:26)

```text
$ stat -c '%a %A %n' ~/.ssh/sw3-key.pem
400 -r-------- /home/nt/.ssh/sw3-key.pem
```

```text
$ ssh -i ~/.ssh/sw3-key.pem -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new ubuntu@13.209.6.92 'hostname; whoami; uptime -p'
Warning: Permanently added '13.209.6.92' (ED25519) to the list of known hosts.
ip-172-31-34-20
ubuntu
up 24 minutes
```

### 2-4. SSH 22/tcp 허용 출처

```text
$ aws ec2 describe-security-groups --region ap-northeast-2 --group-ids sg-080552ea9875f54c3 --query 'SecurityGroups[].{Id:GroupId,Name:GroupName}' --output table
------------------------------------
|      DescribeSecurityGroups      |
+-----------------------+----------+
|          Id           |  Name    |
+-----------------------+----------+
|  sg-080552ea9875f54c3 |  sw3-sg  |
+-----------------------+----------+
$ aws ec2 describe-security-group-rules --region ap-northeast-2 --filters Name=group-id,Values=sg-080552ea9875f54c3 --query 'SecurityGroupRules[?IsEgress==`false`].{Protocol:IpProtocol,From:FromPort,To:ToPort,SourceV4:CidrIpv4,SourceV6:CidrIpv6}' --output table
------------------------------------------------------------
|                DescribeSecurityGroupRules                |
+------+-----------+--------------------+-----------+------+
| From | Protocol  |     SourceV4       | SourceV6  | To   |
+------+-----------+--------------------+-----------+------+
|  22  |  tcp      |  49.169.xxx.xxx/32  |  None     |  22  |
+------+-----------+--------------------+-----------+------+
```
✅ 들어오는 길은 22번, 주소 1개(/32)뿐입니다.

따로 잡아 둔 탄력적 IP:

```text
$ aws ec2 describe-addresses --region ap-northeast-2 --query 'length(Addresses)'
0
```

### 2-5. 인스턴스 안에서 확인

`scripts/server/01_inside.sh`, 2026-12-24 14:10:45 UTC (한국 시간 23:10:45)

```text
$ hostname
ip-172-31-34-20
$ whoami
ubuntu
$ grep PRETTY_NAME /etc/os-release
PRETTY_NAME="Ubuntu 26.04.1 LTS"
$ python3 --version
Python 3.14.4
$ T=$(curl -fsS -m 5 -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60") && curl -fsS -m 5 -H "X-aws-ec2-metadata-token: $T" http://169.254.169.254/latest/meta-data/instance-id
i-0ee9dc9c786c4bbde
```

## 3. 웹 서버 응답

서버 안에서 서버 자신(`localhost`)에게 요청한 결과다. 보안 그룹에서 80번을 열지 않았으므로 인터넷에서는 접속할 수 없다.

`scripts/server/02_web.sh`, 2026-12-24 14:10:54 UTC (한국 시간 23:10:54)

### 3-1. 설치와 실행

```text
$ sudo apt-get -o DPkg::Lock::Timeout=300 -qq update
$ sudo DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 -qq -y install nginx > /dev/null && nginx -v
nginx version: nginx/1.28.3 (Ubuntu)
$ sudo install -m 644 /home/ubuntu/AI-SW3-1/app/index.html /var/www/html/index.html
$ sudo systemctl enable --now nginx
Synchronizing state of nginx.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable nginx
$ systemctl is-active nginx
active
```

### 3-2. 응답

```text
$ curl -sSI http://localhost
HTTP/1.1 200 OK
Server: nginx/1.28.3 (Ubuntu)
Date: Thu, 24 Dec 2026 14:11:15 GMT
Content-Type: text/html
Content-Length: 317
Last-Modified: Thu, 24 Dec 2026 14:11:14 GMT
Connection: keep-alive
ETag: "6b2d2802-13d"
Accept-Ranges: bytes

$ curl -sS http://localhost | grep '<h1>'
  <h1>Haha의 첫 클라우드 서버입니다</h1>
```

### 3-3. 200 응답으로 알 수 있는 것과 알 수 없는 것

| 구분 | 내용 |
| --- | --- |
| 확인됨 | Nginx가 켜져 있고 80번 포트에서 요청을 받음 |
| 확인됨 | 서버가 요청한 페이지를 찾아 정상으로 돌려줌 |
| 확인되지 않음 | 인터넷에서 접속되는지.<br>`localhost` 요청은 보안 그룹을 지나지 않음 |
| 확인되지 않음 | 페이지 내용이 맞는지.<br>빈 페이지나 다른 페이지도 200일 수 있음 |
| 확인되지 않음 | HTTPS가 되는지.<br>HTTP로만 요청함 |
| 확인되지 않음 | 요청이 몰려도 버티는지, 계속 켜져 있는지.<br>한 순간에 한 번 확인한 결과임 |

페이지 내용은 상태 코드와 따로 확인했다. `curl`로 본문의 제목이 내가 만든 `Haha의 첫 클라우드 서버입니다`인지 보았다. 인터넷 접속과 HTTPS는 이번 과제 범위가 아니라서 다음 과제에서 확인한다.

AI API의 200도 같다. 요청이 처리되었다는 뜻이고, 답의 내용이 사실이라는 뜻은 아니다.

## 4. AI API 호출과 키 관리

### 4-1. 고른 서비스와 데이터 사용 정책

| 항목 | 내용 |
| --- | --- |
| 서비스 | Google Gemini API, 무료 등급 |
| 모델 | `gemini-3.1-flash-lite` |
| 고른 이유 | 결제 수단을 등록하지 않아도 됨 |
| 데이터 사용 정책 | 무료 등급에 보낸 내용과 받은 답은<br>구글의 제품 개선에 쓰일 수 있음 |
| 그래서 지킨 것 | 개인정보 없이<br>자기소개 요청 한 문장만 보냄 |

출처: [Gemini API 추가 서비스 약관](https://ai.google.dev/gemini-api/terms)

### 4-2. 환경변수 설정

키를 명령에 적지 않고 물어보는 칸에 붙여 넣었다. 그래서 화면과 셸 기록에 남지 않는다.

```text
$ read -rsp 'API 키: ' AI_API_KEY
$ export AI_API_KEY
$ printenv | grep -c ^AI_API_KEY=
1
```

환경변수를 고른 이유: 개인정보 보안과 안전을 위해서다.

키가 남을 수 있는 곳과 이번에 한 일:

| 남을 수 있는 곳 | 이번에 한 일 |
| --- | --- |
| 셸 기록<br>`~/.bash_history` | `read -s`로 입력해<br>기록에 남기지 않음 |
| 설정 파일<br>`~/.bashrc`, `.env` | 파일에 적지 않음 |
| 터미널의 메모리 | 끝난 뒤 `unset` |
| 코드와 Git 기록 | 코드는 환경변수 이름만 앎 |
| 오류 화면, 응답 | 프로그램이 키를 가리고 출력 |

### 4-3. 요청과 응답 원문

`scripts/server/03_ai.sh`, 2026-12-24 14:23:28 UTC (한국 시간 23:23:28)

```text
$ python3 /home/ubuntu/AI-SW3-1/app/call_once.py
[모델] gemini-3.1-flash-lite
[요청] 한 문장으로 자기소개를 써 주세요
[상태 코드] 200
[응답 본문 원문]
{
  "candidates": [
    {
      "content": {
        "parts": [
          {
            "text": "사용자의 질문에 명쾌하고 정확한 답변을 드리기 위해 끊임없이 학습하고 성장하는 인공지능 어시스턴트입니다.",
            "thoughtSignature": "ErcBCrQBAVjVB3uPEnb15ddnldSd4C9b0FwQ42l0bo6uo/o5OZkJKsVpWjPATl/gTk20yD+yJ1Wuib87MMOxD4liv8n955kO4PtRDkYu/SfcrIDu/yQrfZxBiwfmBo1jkm8AgeUshE3gICIDnSDguT3nu1qq0BkxqgnWFn0Bh8zObUoAKtiDfg1nV1aKz0qLuXV4+kA6YnCPRrKIoXFV8j8gK0dLQMCASdxivKW24iNow3ZlkKZJNGFn"
          }
        ],
        "role": "model"
      },
      "finishReason": "STOP",
      "index": 0
    }
  ],
  "usageMetadata": {
    "promptTokenCount": 9,
    "candidatesTokenCount": 32,
    "totalTokenCount": 41,
    "promptTokensDetails": [
      {
        "modality": "TEXT",
        "tokenCount": 9
      }
    ],
    "serviceTier": "standard"
  },
  "modelVersion": "gemini-3.1-flash-lite",
  "responseId": "4Sota5i3AdqZvr0P7O6KiQ8"
}
[응답] 사용자의 질문에 명쾌하고 정확한 답변을 드리기 위해 끊임없이 학습하고 성장하는 인공지능 어시스턴트입니다.
```

### 4-4. 남은 키 확인과 제거

`scripts/server/04_key_cleanup.sh`, 2026-12-24 14:27:41 UTC (한국 시간 23:27:41)

셸 기록을 파일로 내려놓은 뒤 홈 폴더 전체를 검사하고, 마지막에 환경변수를 지웠다.

```text
$ history -a
$ bash scripts/server/04_key_cleanup.sh
검사한 폴더: /home/ubuntu, 키가 든 파일: 0개
✅ 키가 든 파일 0개
$ unset AI_API_KEY
$ printenv | grep -c AI_API_KEY
0
```

## 5. 보너스: 껐다 켜기

콘솔에서 인스턴스를 중지했다가 다시 시작하고, `scripts/server/05_stop_start.sh`로 전후를 비교했다.

- 끄기 전: 2026-12-24 14:25:06 UTC (한국 시간 23:25:06)
- 다시 켠 뒤: 2026-12-24 14:39:20 UTC (한국 시간 23:39:20)

| 항목 | 끄기 전 | 다시 켠 뒤 | 결과 |
| --- | --- | --- | --- |
| 인스턴스 ID | `i-0ee9dc9c786c4bbde` | `i-0ee9dc9c786c4bbde` | 남음 |
| 사설 IPv4 주소 | `172.31.34.20` | `172.31.34.20` | 남음 |
| 디스크 파일<br>`~/keep.txt` | 있음 | 있음 | 남음 |
| 설치한 Nginx | active | active | 남음<br>(자동 실행) |
| 공인 IPv4 주소 | `13.209.6.92` | `43.200.164.27` | 바뀜 |
| 메모리 파일<br>`/dev/shm/memo.txt` | 있음 | 없음 | 사라짐 |
| 부팅 번호 | `a94a724a` | `32701175` | 바뀜 |
| 터미널의<br>`AI_API_KEY` | 있음 | 없음 | 사라짐 |

`AI_API_KEY`는 끄기 전에 `unset`으로 직접 지웠다. 지우지 않았더라도 환경변수는 메모리에만 있으므로 서버를 끄면 사라진다.

다시 켠 뒤 CloudShell에서 조회한 결과입니다. (2026-12-24 14:43:06 UTC, 한국 시간 23:43:06)

```text
+------------+-----------------------------+
|  Id        |  i-0ee9dc9c786c4bbde        |
|  Key       |  sw3-key                    |
|  Launch    |  2026-12-24T14:36:57+00:00  |
|  PrivateIp |  172.31.34.20               |
|  PublicIp  |  43.200.164.27              |
|  State     |  running                    |
|  Type      |  t3.micro                   |
+------------+-----------------------------+
```

`Launch`는 마지막으로 켠 시각이라 처음 만든 시각(13:44:06)과 다르다.

### 서버를 오래 켜 둘 때 먼저 확인할 것

비용을 가장 먼저 확인하겠다.

이번과 같은 구성(`t3.micro`, 디스크 8GiB, 공인 IPv4 1개)을 30일 동안 켜 두면 약 13.7달러가 든다. 계산은 (0.013 + 0.005) × 720시간 + 0.73달러이고, 단가는 [체크리스트 2장](cleanup-checklist.md#2-자원별-비용-2026-12-23-조사)에 있다.

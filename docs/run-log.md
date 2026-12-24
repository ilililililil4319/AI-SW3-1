# 클라우드 인스턴스 및 AI API 실행 기록

> ⏳ 표시는 아직 실행하지 않은 칸입니다. 내가 직접 실행한 출력으로만 채웁니다.

명령 출력의 시각은 UTC이고 한국 시간은 9시간을 더한 값입니다. 계정 번호 가운데 4자리와 SSH 허용 IP의 뒤 두 칸은 공개 저장소라서 가렸습니다.

## 1. 실습용 IAM 사용자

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

## 4. AI API 호출과 키 관리

### 4-1. 고른 서비스와 데이터 사용 정책

⏳

### 4-2. 환경변수 설정

⏳

### 4-3. 요청과 응답 원문

⏳ `scripts/server/03_ai.sh`

### 4-4. 남은 키 확인과 제거

⏳ `scripts/server/04_key_cleanup.sh`

## 5. 보너스: 껐다 켜기

⏳ `scripts/server/05_stop_start.sh`

### 서버를 오래 켜 둘 때 먼저 확인할 것

⏳

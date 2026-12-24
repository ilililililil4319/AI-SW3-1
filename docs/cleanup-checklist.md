# 클라우드 자원 점검 및 정리 체크리스트

## 1. 만든 자원

시각은 한국 시간입니다.

| 자원 | 식별자 | 생성 시각 | 과금 시작 시점 | 정리 후 조회 결과 |
| --- | --- | --- | --- | --- |
| EC2 인스턴스 | `i-0ee9dc9c786c4bbde` | 2026-12-24<br>22:44:06 | 실행 중(running)이<br>된 때부터 | 종료됨<br>(terminated) |
| 키페어 | `key-04a239bc1fbce4d75` | 2026-12-24<br>22:40:26 | 해당 없음<br>(무료) | 0개 |
| EBS 볼륨 | `vol-0184eff6703d03240` | 2026-12-24<br>22:44:07 | 볼륨이 만들어진<br>때부터 | 0개 |
| 보안 그룹 | `sg-080552ea9875f54c3` | 해당 없음 | 해당 없음<br>(무료) | 삭제됨<br>(default만 남음) |
| 공인 IPv4 주소 | `43.200.164.27`<br>(다시 켠 뒤) | 해당 없음 | 주소가 붙은<br>때부터 | 반납됨<br>(인스턴스에 주소 없음,<br>탄력적 IP 0개) |

### 직접 만든 자원과 부수적으로 생긴 자원

| 구분 | 자원 | 생긴 까닭 | 없어지는 때 |
| --- | --- | --- | --- |
| 직접 생성 | EC2 인스턴스 | 콘솔에서<br>인스턴스 시작 | 직접 종료 |
| 직접 생성 | 키페어 | 새 키 페어 생성 | 직접 삭제 |
| 직접 생성 | 보안 그룹 `sw3-sg` | 네트워크 설정에서<br>새로 만듦 | 직접 삭제 |
| 부수 생성 | EBS 볼륨 | 인스턴스의<br>디스크로 함께 생김 | 인스턴스를 종료할 때<br>함께 삭제<br>(DeleteWithInstance True) |
| 부수 생성 | 공인 IPv4 주소 | 자동 할당을 켜서<br>함께 붙음 | 인스턴스를 중지하거나<br>종료할 때 반납 |
| 부수 생성 | 네트워크 인터페이스 | 인스턴스를<br>네트워크에 연결 | 인스턴스와 함께 삭제 |

직접 만든 것은 직접 지워야 하고, 부수적으로 생긴 것은 함께 지워졌는지 확인해야 한다. 특히 EBS 볼륨은 따로 요금이 나가므로 인스턴스를 종료한 뒤 볼륨이 0개인지 조회했다.

처음부터 있던 기본 VPC, 서브넷, `default` 보안 그룹은 만든 것이 아니라서 지우지 않았다. IAM 사용자 `sw3-user`는 무료이고 다음 과제에서 쓰기 위해 남겨 두었다.

## 2. 자원별 비용 (2026-12-23 조사)

| 자원 | 서울 리전 요금 | 멈춤(stopped)일 때 | 없애는 방법 |
| --- | --- | --- | --- |
| t3.micro | 시간당 0.013달러 | 안 나감 | 인스턴스 종료 |
| EBS gp3 8GiB | GB당 월 0.0912달러<br>(8GiB 약 0.73달러) | 계속 나감 | 종료할 때 함께 삭제 |
| 공인 IPv4 | 시간당 0.005달러 | 자동 할당 주소는<br>반납되어 안 나감 | 인스턴스 중지, 종료 |
| 키페어, 보안 그룹 | 무료 | 무료 | 직접 삭제 |

셋을 더하면 한 시간에 약 0.019달러, 세 시간에 약 0.06달러입니다. 무료 플랜 계정이면 크레딧에서 빠집니다.

출처: [EC2 상태별 과금](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-instance-lifecycle.html), [공인 IPv4 요금](https://aws.amazon.com/blogs/aws/new-aws-public-ipv4-address-charge-public-ip-insights), [EBS 요금](https://aws.amazon.com/ebs/pricing), [t3.micro 서울 요금](https://www.doit.com/compute/spot/ap-northeast-2/t3.micro), [gp3 서울 요금(2025년 4월 기준)](https://dev.classmethod.jp/articles/jw-migrate-storage-types-gp2-to-gp3-on-amazon-ebs)

### 내 말로 정리

서버를 중지해도 디스크 요금은 계속 나간다. 파일을 보관하는 디스크를 계속 빌리고 있어서 보관비가 들기 때문이다.

## 3. 정리 후 다시 조회한 결과

콘솔에서 인스턴스 종료, 키페어 삭제, 보안 그룹 삭제 순서로 정리했다.

### 콘솔 화면에 보인 글자

```text
인스턴스 (1)
 sw3-server  i-0ee9dc9c786c4bbde  종료됨  t3.micro
볼륨
 볼륨이 없습니다
키 페어
 표시할 키 페어 없음
보안 그룹 (1)
 sg-0a0f51acb0a864ab3  default
```

### 명령으로 다시 조회

`scripts/cloudshell/03_after_cleanup.sh`, 2026-12-24 14:52:25 UTC (한국 시간 23:52:25)

```text
$ aws ec2 describe-instances --region ap-northeast-2 --filters Name=instance-id,Values=i-0ee9dc9c786c4bbde --query 'Reservations[].Instances[].State.Name' --output text
terminated
$ aws ec2 describe-instances --region ap-northeast-2 --filters Name=instance-state-name,Values=pending,running,stopping,stopped --query 'length(Reservations[].Instances[])'
0
$ aws ec2 describe-volumes --region ap-northeast-2 --query 'length(Volumes)'
0
$ aws ec2 describe-key-pairs --region ap-northeast-2 --query 'length(KeyPairs)'
0
$ aws ec2 describe-addresses --region ap-northeast-2 --query 'length(Addresses)'
0
$ aws ec2 describe-snapshots --region ap-northeast-2 --owner-ids self --query 'length(Snapshots)'
0
$ aws ec2 describe-security-groups --region ap-northeast-2 --query 'SecurityGroups[].[GroupId,GroupName]' --output text
sg-0a0f51acb0a864ab3    default
```

| 조회한 항목 | 조회 조건 | 결과 |
| --- | --- | --- |
| 이번 인스턴스 | 인스턴스 ID | terminated |
| 꺼지지 않은 인스턴스 | 서울 리전 전체 | 0개 |
| EBS 볼륨, 스냅샷 | 서울 리전 전체,<br>내 계정 | 0개 |
| 키페어, 탄력적 IP | 서울 리전 전체 | 0개 |
| 보안 그룹 | 서울 리전 전체 | default만 남음 |

## 4. CloudTrail 이벤트 2건

| 시각 | 이벤트 | 사용자 | 인스턴스 ID |
| --- | --- | --- | --- |
| 2026-12-24<br>22:44:06 | RunInstances<br>(생성) | `sw3-user` | `i-0ee9dc9c786c4bbde` |
| 2026-12-24<br>23:47:28 | TerminateInstances<br>(종료) | `sw3-user` | `i-0ee9dc9c786c4bbde` |

시각은 한국 시간입니다. 서버가 있던 시간은 1시간 3분입니다.

`scripts/cloudshell/04_cloudtrail.sh`, 2026-12-24 14:54:18 UTC (한국 시간 23:54:18)

```text
$ aws cloudtrail lookup-events --region ap-northeast-2 --lookup-attributes AttributeKey=ResourceName,AttributeValue=i-0ee9dc9c786c4bbde --query 'Events[?EventName==`RunInstances` || EventName==`TerminateInstances`].[EventTime,EventName,Username]' --output text
2026-12-24T14:47:28+00:00       TerminateInstances      sw3-user
2026-12-24T13:44:06+00:00       RunInstances    sw3-user
```

## 5. 내 컴퓨터와 AI 서비스 정리

- [x] 노트북의 `sw3-key.pem` 삭제
- [x] AI API 키 폐기 (Google AI Studio에서 삭제)

```text
$ rm -f ~/.ssh/sw3-key.pem
$ ls ~/.ssh/sw3-key.pem
ls: cannot access '/home/nt/.ssh/sw3-key.pem': No such file or directory
```

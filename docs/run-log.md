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

⏳ `scripts/cloudshell/02_resources.sh`

### 2-2. 키페어

| 항목 | 값 |
| --- | --- |
| 이름 | `sw3-key` |
| 보관 위치 | 내 노트북 WSL의 `~/.ssh/sw3-key.pem` |
| 생성 시각 | ⏳ |

### 2-3. 접속 전 키 파일 권한과 접속 결과

⏳ `scripts/local/01_key_and_ssh.sh`

### 2-4. SSH 22/tcp 허용 출처

⏳ `scripts/cloudshell/02_resources.sh`

### 2-5. 인스턴스 안에서 확인

⏳ `scripts/server/01_inside.sh`

## 3. 웹 서버 응답

⏳ `scripts/server/02_web.sh`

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

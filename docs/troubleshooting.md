# 오류 및 조치 기록

실습 중 실제로 받은 오류 문장을 그대로 옮기고, 원인을 어떻게 좁혔는지와 조치를 짝으로 적습니다.

## 1. 루트 사용자 MFA 등록 실패 (2026-12-23)

### 오류 메시지

```text
오류가 발생함
요청에 문제가 있습니다. 다음 세부 정보를 확인하세요.
Authentication code for device is not valid.
```

### 원인 좁히기

- 숫자를 여러 번 넣어도 같은 오류가 났다.
- 등록 화면을 나갔다가 다시 들어가 QR 코드를 찍으니, 인증 앱에 숫자가 두 줄 생겼다.
- 등록 화면은 들어갈 때마다 새 QR 코드를 만든다. 그래서 먼저 찍은 줄의 숫자는 맞지 않는다고 보았다.

### 조치

1. 인증 앱에서 두 줄을 모두 지우고 등록을 처음부터 다시 했다.
2. QR 코드를 한 번만 찍고, 같은 줄에서 연달아 나온 숫자 두 개를 넣었다.

### 결과

MFA 등록에 성공했다.

## 2. SSH 허용 출처가 내 주소 하나가 아님 (2026-12-24)

### 오류 메시지

`scripts/cloudshell/02_resources.sh`가 보여 준 결과입니다.

```text
| From | Protocol  | SourceV4  |    SourceV6      | To   |
|  22  |  tcp      |  None     |  2406:5900::/32  |  22  |
❌ 내 IP의 22번 말고 다른 규칙이 있습니다. 콘솔에서 고치세요.
```

### 원인 좁히기

- 인스턴스를 만들 때 SSH 소스로 내 IP를 골랐는데, IPv6 주소 범위가 들어가 있었다.
- 서버의 공인 IP `13.209.6.92`는 IPv4이므로 이 규칙으로는 SSH로 들어갈 수 없다.
- `/32`는 IPv4에서만 주소 한 개를 뜻한다. IPv6의 `/32`는 아주 넓은 범위다.

### 조치

1. 노트북에서 `https://checkip.amazonaws.com`을 열어 내 IPv4 주소를 확인했다.
2. 보안 그룹 `sw3-sg`에서 IPv6 규칙을 지우고, SSH 소스에 내 IPv4 주소와 `/32`를 적었다.

### 결과

```text
| From | Protocol  |     SourceV4       | SourceV6  | To   |
|  22  |  tcp      |  49.169.xxx.xxx/32  |  None     |  22  |
✅ 들어오는 길은 22번, 주소 1개(/32)뿐입니다.
```

## 3. AI API 호출이 401로 거절됨 (2026-12-24)

### 오류 메시지

```text
[상태 코드] 401
[응답 본문 원문]
{
  "error": {
    "code": 401,
    "message": "API key not valid. Please pass a valid API key.",
    "status": "UNAUTHENTICATED",
    "details": [
      {
        "@type": "type.googleapis.com/google.rpc.ErrorInfo",
        "reason": "ACCESS_TOKEN_TYPE_UNSUPPORTED",
        "metadata": {
          "method": "google.ai.generativelanguage.v1beta.GenerativeService.GenerateContent",
          "service": "generativelanguage.googleapis.com"
        }
      }
    ]
  }
}
```

### 원인 좁히기

- 응답이 왔으므로 서버의 인터넷과 주소는 정상이고, 키가 문제라고 보았다.
- 키를 화면에 드러내지 않으려고 글자 수와 앞 3글자만 확인했다.

```text
$ echo "글자 수: ${#AI_API_KEY}, 앞: ${AI_API_KEY:0:3}"
글자 수: 318, 앞: AQ.
```

- 앞부분은 Gemini 키의 모양이 맞는데 너무 길었다. 318은 53의 6배여서, 53글자 키가 6번 붙여 넣어졌다고 보았다. 입력할 때 글자가 보이지 않아 알아차리지 못했다.

### 조치

같은 53글자가 6번 반복되는지 확인한 뒤 하나만 남기고 다시 호출했다.

### 결과

```text
[상태 코드] 200
```

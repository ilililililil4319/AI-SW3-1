# AI-SW3-1 · 첫 클라우드 서버

### 클라우드에 내 작업 공간 만들고 AI 붙여 보기

> EC2 = Elastic Compute Cloud, AWS에서 빌려 쓰는 컴퓨터

AWS 서울 리전에 서버 1대를 만들어 웹 서버와 AI API를 확인하고, 만든 자원을 모두 지운 기록입니다.

⏳ 실습 진행 중입니다.

| 제출 문서 | 내용 |
| --- | --- |
| [실행 기록](docs/run-log.md) | 접속, 웹 서버, AI 호출 |
| [정리 체크리스트](docs/cleanup-checklist.md) | 자원 목록, 비용, 삭제 확인 |
| [오류 기록](docs/troubleshooting.md) | 오류 문장과 조치 |
| [실습 안내서](docs/SETUP.md) | 처음부터 따라 하는 순서 |

## 폴더 구조

```text
AI-SW3-1/
├── app/                 # 웹 페이지, AI 호출 프로그램
├── scripts/cloudshell/  # 조회만 하는 AWS 명령
├── scripts/local/       # 내 노트북: 키 권한, SSH
├── scripts/server/      # 서버 안: 웹, AI, 키 검사, 껐다 켜기
├── tests/               # 키와 인터넷 없이 하는 검사
└── docs/                # 제출 문서 3개, 안내서
```

## 검사

```bash
python3 -m unittest discover tests
```

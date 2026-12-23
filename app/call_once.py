#!/usr/bin/env python3
"""AI API(Gemini)를 한 번 호출하고 상태 코드와 응답 원문을 보여 준다.

키는 환경변수 AI_API_KEY에서만 읽는다. Python 3.10 이상, 표준 라이브러리만 사용.
"""
from __future__ import annotations

import json
import os
import sys
import urllib.error
import urllib.request

BASE = "https://generativelanguage.googleapis.com/v1beta"
MODEL = "gemini-3.1-flash-lite"
QUESTION = "한 문장으로 자기소개를 써 주세요"
TIMEOUT = 30

HINTS = {
    400: "요청 모양이나 키를 확인하세요. Gemini는 키가 틀려도 400을 줄 수 있습니다.",
    401: "키가 틀렸거나 폐기되었습니다.",
    403: "이 키에 권한이 없습니다.",
    404: "모델 이름을 확인하세요. --models로 쓸 수 있는 이름을 볼 수 있습니다.",
    429: "호출 한도를 넘었습니다. 잠시 뒤 다시 하세요.",
    503: "서비스가 붐빕니다. 잠시 뒤 다시 하세요.",
}


def build_request(key: str, path: str, payload: dict | None = None) -> urllib.request.Request:
    base = os.environ.get("AI_API_BASE", BASE)
    data = None if payload is None else json.dumps(payload).encode("utf-8")
    # 키는 주소(?key=)가 아니라 헤더에 넣는다. 주소는 기록에 남기 쉽다.
    headers = {"x-goog-api-key": key, "Content-Type": "application/json", "User-Agent": "ai-sw3-1/1.0"}
    return urllib.request.Request(f"{base}/{path}", data=data, headers=headers)


def send(request: urllib.request.Request) -> tuple[int, str]:
    """(상태 코드, 본문)을 돌려준다. 4xx, 5xx도 본문에 이유가 있으므로 똑같이 읽는다."""
    try:
        with urllib.request.urlopen(request, timeout=TIMEOUT) as response:
            return response.status, response.read().decode("utf-8", "replace")
    except urllib.error.HTTPError as error:
        with error:
            return error.code, error.read().decode("utf-8", "replace")


def answer_text(body: str) -> str:
    try:
        parts = json.loads(body)["candidates"][0]["content"]["parts"]
        return "".join(part.get("text", "") for part in parts).strip()
    except (ValueError, KeyError, IndexError, TypeError, AttributeError):
        return ""


def main(argv: list[str]) -> int:
    key = os.environ.get("AI_API_KEY", "").strip()
    if not key:
        print("[오류] 환경변수 AI_API_KEY가 없습니다.", file=sys.stderr)
        return 2
    if not key.isascii() or any(c.isspace() for c in key):
        print("[오류] AI_API_KEY에 한글이나 빈칸이 섞였습니다. 다시 붙여 넣으세요.", file=sys.stderr)
        return 2

    model = os.environ.get("AI_MODEL", MODEL)
    if argv == ["--models"]:
        request = build_request(key, "models?pageSize=200")
    else:
        print(f"[모델] {model}\n[요청] {QUESTION}")
        payload = {"contents": [{"parts": [{"text": QUESTION}]}]}
        request = build_request(key, f"models/{model}:generateContent", payload)

    try:
        status, body = send(request)
    except OSError as error:  # 연결 실패와 시간 초과
        print(f"[오류] 응답을 받지 못했습니다: {error}", file=sys.stderr)
        return 1
    body = body.replace(key, "[API 키 가림]")

    if status == 200 and argv == ["--models"]:
        for item in json.loads(body).get("models", []):
            if "generateContent" in item.get("supportedGenerationMethods", []):
                print(item["name"].removeprefix("models/"))
        return 0

    print(f"[상태 코드] {status}\n[응답 본문 원문]\n{body.strip()}")
    if status != 200:
        print(f"[힌트] {HINTS.get(status, '본문의 message를 읽어 보세요.')}", file=sys.stderr)
        return 1
    text = answer_text(body)
    print(f"[응답] {text or '(글이 없는 응답입니다)'}")
    return 0 if text else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

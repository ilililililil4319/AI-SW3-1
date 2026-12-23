"""진짜 키와 인터넷 없이 call_once.py를 검사한다. 실행: python3 -m unittest discover tests"""
import json
import os
import subprocess
import sys
import threading
import unittest
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

APP = Path(__file__).parent.parent / "app" / "call_once.py"
KEY = "fake-key-for-test"


class FakeAI(BaseHTTPRequestHandler):
    status, body, seen = 200, "", {}

    def do_POST(self):
        length = int(self.headers["Content-Length"])
        FakeAI.seen = {"path": self.path, "headers": dict(self.headers), "body": json.loads(self.rfile.read(length))}
        self.send_response(FakeAI.status)
        self.end_headers()
        self.wfile.write(FakeAI.body.encode())

    def log_message(self, *args):
        pass


class CallOnceTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = HTTPServer(("127.0.0.1", 0), FakeAI)
        threading.Thread(target=cls.server.serve_forever, daemon=True).start()
        cls.base = f"http://127.0.0.1:{cls.server.server_port}"

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()

    def call(self, status=200, body="", key=KEY, base=None):
        FakeAI.status, FakeAI.body, FakeAI.seen = status, body, {}
        env = {"PATH": os.environ["PATH"], "PYTHONUTF8": "1", "AI_API_KEY": key, "AI_API_BASE": base or self.base}
        return subprocess.run([sys.executable, str(APP)], env=env, capture_output=True, text=True, encoding="utf-8")

    def test_success_shows_status_and_raw_body(self):
        body = json.dumps({"candidates": [{"content": {"parts": [{"text": "안녕하세요"}]}}]}, ensure_ascii=False)
        done = self.call(body=body)
        self.assertEqual(done.returncode, 0)
        self.assertIn("[상태 코드] 200", done.stdout)
        self.assertIn(body, done.stdout)
        self.assertIn("[응답] 안녕하세요", done.stdout)

    def test_key_goes_in_header_not_in_address(self):
        self.call(body="{}")
        headers = {name.lower(): value for name, value in FakeAI.seen["headers"].items()}
        self.assertEqual(headers["x-goog-api-key"], KEY)
        self.assertNotIn(KEY, FakeAI.seen["path"])

    def test_error_body_is_kept_and_key_is_hidden(self):
        done = self.call(status=429, body=f'{{"error": "quota {KEY}"}}')
        self.assertEqual(done.returncode, 1)
        self.assertIn("[상태 코드] 429", done.stdout)
        self.assertNotIn(KEY, done.stdout + done.stderr)

    def test_empty_answer_is_a_failure(self):
        self.assertEqual(self.call(body='{"candidates": []}').returncode, 1)

    def test_missing_or_broken_key_stops_before_calling(self):
        for key in ("", "한글 키"):
            self.assertEqual(self.call(key=key).returncode, 2)
            self.assertEqual(FakeAI.seen, {})

    def test_no_connection(self):
        done = self.call(base="http://127.0.0.1:1")
        self.assertEqual(done.returncode, 1)
        self.assertNotIn("Traceback", done.stderr)


if __name__ == "__main__":
    unittest.main()

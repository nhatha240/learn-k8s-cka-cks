"""Tests for web/server.py (stdlib unittest; also runs under pytest). No VM or cluster needed.

Run: python3 -m unittest discover -s web -v
"""
from __future__ import annotations

import http.client
import importlib.util
import json
import os
import tempfile
import threading
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent


def load_server(lab_home: Path, history_dir: Path):
    os.environ["LAB_HOME"] = str(lab_home)
    os.environ["LAB_HISTORY_DIR"] = str(history_dir)
    spec = importlib.util.spec_from_file_location("lab_server", HERE / "server.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


class ServerTestBase(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        root = Path(self.tmp.name)
        self.home, self.hist = root / "home", root / "hist"
        (self.home / "session" / "params").mkdir(parents=True)
        self.hist.mkdir()
        (self.home / "hosts").write_text("192.168.64.9 lab-main-cp\n192.168.64.10 lab-main-w1\n")
        (self.home / "ttyd-token").write_text("0123456789abcdef0123456789abcdef\n")
        self.srv = load_server(self.home, self.hist)

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def write_session(self, mode: str = "exam", graded: bool = False) -> None:
        s = self.home / "session"
        (s / "tasks").write_text("1 cka-rbac-sa 11\n2 cka-pv-pvc-pod 22\n")
        info = f"mode={mode}\ncreated=100\nexam=cka\nseed=7\nstarted=200\ndeadline=7400\n"
        if graded:
            info += "graded=900\n"
            (s / "scores").write_text("1 cka-rbac-sa cluster-architecture 4 2 2 4.0\n2 cka-pv-pvc-pod storage 5 1 3 1.7\n")
        (s / "info").write_text(info)
        (s / "flags").write_text("2\n")


class BuildActionTest(ServerTestBase):
    def test_exam_with_seed(self) -> None:
        self.assertEqual(self.srv.build_action({"action": "exam", "exam": "cka", "seed": "42"}), ["exam", "cka", "--seed", "42"])

    def test_exam_without_seed(self) -> None:
        self.assertEqual(self.srv.build_action({"action": "exam", "exam": "cks", "seed": ""}), ["exam", "cks"])

    def test_rejects_unknown_exam(self) -> None:
        with self.assertRaises(ValueError):
            self.srv.build_action({"action": "exam", "exam": "ckad"})

    def test_rejects_non_numeric_seed(self) -> None:
        with self.assertRaises(ValueError):
            self.srv.build_action({"action": "exam", "exam": "cka", "seed": "1; rm -rf /"})

    def test_practice_known_question(self) -> None:
        self.assertEqual(self.srv.build_action({"action": "practice", "id": "cka-rbac-sa"}), ["practice", "cka-rbac-sa"])

    def test_practice_rejects_path_and_unknown_ids(self) -> None:
        for bad in ("../../etc/passwd", "cka-does-not-exist", "--force", ""):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                self.srv.build_action({"action": "practice", "id": bad})

    def test_goto_task(self) -> None:
        self.assertEqual(self.srv.build_action({"action": "goto", "n": 3}), ["goto", "3"])
        with self.assertRaises(ValueError):
            self.srv.build_action({"action": "goto", "n": "3;rm"})

    def test_rejects_unknown_action(self) -> None:
        with self.assertRaises(ValueError):
            self.srv.build_action({"action": "down"})


class SessionStateTest(ServerTestBase):
    def test_no_session(self) -> None:
        self.assertIsNone(self.srv.session_state())

    def test_exam_hides_question_ids_before_grading(self) -> None:
        self.write_session()
        st = self.srv.session_state()
        self.assertEqual([t["id"] for t in st["tasks"]], [None, None])
        self.assertEqual([t["flagged"] for t in st["tasks"]], [False, True])
        self.assertEqual(st["tasks"][0]["domain"], "cluster-architecture")
        self.assertEqual((st["seed"], st["deadline"], st["graded"]), (7, 7400, None))

    def test_exam_hides_scores_until_graded(self) -> None:
        self.write_session()
        s = self.home / "session"
        (s / "scores").write_text("1 cka-rbac-sa cluster-architecture 4 2 2 4.0\n")
        (s / "submitted").write_text("1\n")
        (s / "info").write_text((s / "info").read_text() + "current=2\n")
        st = self.srv.session_state()
        self.assertEqual(st["current"], 2)
        self.assertEqual([t["submitted"] for t in st["tasks"]], [True, False])
        self.assertIsNone(st["tasks"][0]["score"])

    def test_graded_reveals_ids_and_scores(self) -> None:
        self.write_session(graded=True)
        st = self.srv.session_state()
        self.assertEqual(st["tasks"][1]["id"], "cka-pv-pvc-pod")
        self.assertEqual(st["tasks"][1]["score"], {"ok": 1, "checks": 3, "points": 1.7})

    def test_practice_shows_id(self) -> None:
        self.write_session(mode="practice")
        self.assertEqual(self.srv.session_state()["tasks"][0]["id"], "cka-rbac-sa")


class DataTest(ServerTestBase):
    def test_bank_lists_cka_questions(self) -> None:
        ids = {q["id"] for q in self.srv.bank()}
        self.assertIn("cka-rbac-sa", ids)
        self.assertTrue(all(q["weight"] > 0 for q in self.srv.bank()))

    def test_history_skips_broken_files(self) -> None:
        (self.hist / "a.json").write_text(json.dumps({"mode": "exam", "percent": 70}))
        (self.hist / "b.json").write_text("{not json")
        self.assertEqual(self.srv.history(), [{"mode": "exam", "percent": 70}])

    def test_terminal_url_uses_secret_path(self) -> None:
        self.assertEqual(self.srv.terminal_url(), "http://192.168.64.9:7681/0123456789abcdef0123456789abcdef/")

    def test_no_terminal_without_valid_token(self) -> None:
        (self.home / "ttyd-token").write_text("../../etc")
        self.assertIsNone(self.srv.terminal_url())


class HttpTest(ServerTestBase):
    def setUp(self) -> None:
        super().setUp()
        H = self.srv.Handler
        H.token = "test-token"
        self.httpd = self.srv.ThreadingHTTPServer(("127.0.0.1", 0), H)
        H.port = self.httpd.server_address[1]
        self.port = H.port
        threading.Thread(target=self.httpd.serve_forever, daemon=True).start()

    def tearDown(self) -> None:
        self.httpd.shutdown()
        self.httpd.server_close()
        super().tearDown()

    def req(self, method: str, path: str, headers: dict | None = None, body: bytes | None = None) -> tuple[int, bytes, dict]:
        c = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        c.request(method, path, body=body, headers=headers or {})
        r = c.getresponse()
        data = r.read()
        c.close()
        return r.status, data, dict(r.getheaders())

    def auth(self) -> dict:
        return {"X-Lab-Token": "test-token"}

    def test_index_injects_token_and_sets_csp(self) -> None:
        code, data, hdr = self.req("GET", "/")
        self.assertEqual(code, 200)
        self.assertIn(b'content="test-token"', data)
        self.assertIn("frame-ancestors 'none'", hdr["Content-Security-Policy"])
        self.assertIn("frame-src http://192.168.64.9:7681", hdr["Content-Security-Policy"])

    def test_api_requires_token(self) -> None:
        self.assertEqual(self.req("GET", "/api/state")[0], 403)
        self.assertEqual(self.req("GET", "/api/state", {"X-Lab-Token": "wrong"})[0], 403)
        self.assertEqual(self.req("GET", "/api/state", self.auth())[0], 200)

    def test_non_ascii_token_header(self) -> None:
        self.assertEqual(self.req("GET", "/api/state", {"X-Lab-Token": "tökén"})[0], 403)

    def test_rejects_foreign_host_header(self) -> None:
        code = self.req("GET", "/api/state", {**self.auth(), "Host": f"evil.example:{self.port}"})[0]
        self.assertEqual(code, 403)

    def test_post_requires_token(self) -> None:
        body = json.dumps({"action": "grade"}).encode()
        self.assertEqual(self.req("POST", "/api/run", {"Content-Type": "application/json"}, body)[0], 403)

    def test_static_whitelist(self) -> None:
        self.assertEqual(self.req("GET", "/static/app.js")[0], 200)
        self.assertEqual(self.req("GET", "/static/../server.py")[0], 404)
        self.assertEqual(self.req("GET", "/static/test_server.py")[0], 404)

    def test_bad_task_number(self) -> None:
        self.assertEqual(self.req("GET", "/api/task?n=1;id", self.auth())[0], 400)

    def test_bad_run_body(self) -> None:
        code, data, _ = self.req("POST", "/api/run", self.auth(), json.dumps({"action": "exam", "exam": "x"}).encode())
        self.assertEqual(code, 400)
        self.assertIn(b"exam must be", data)


if __name__ == "__main__":
    unittest.main()

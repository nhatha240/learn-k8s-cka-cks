#!/usr/bin/env python3
"""k8s-exam-lab local web UI server (python3 stdlib only).

Binds 127.0.0.1 only. Every /api call needs the per-run token (sent by the page as X-Lab-Token) and a
localhost Host header, so other websites cannot drive the lab (CSRF / DNS rebinding).
All actions go through bin/lab; this server only reads session files and runs the CLI.
"""
from __future__ import annotations

import argparse
import hmac
import json
import os
import re
import secrets
import subprocess
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

ROOT = Path(__file__).resolve().parent.parent
STATIC = Path(__file__).resolve().parent / "static"
LAB_HOME = Path(os.environ.get("LAB_HOME", Path.home() / ".k8s-exam-lab"))
SESSION = LAB_HOME / "session"
LAB = str(ROOT / "bin" / "lab")
ANSI = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]|\x1b\[[0-9]*[A-Za-z]")
ID_RE = re.compile(r"^[a-z0-9][a-z0-9-]{1,62}$")
STATIC_FILES = {"app.css": "text/css", "app.js": "text/javascript", "md.js": "text/javascript"}
QUICK_TIMEOUT = 30


def read_kv(path: Path) -> dict[str, str]:
    out = {}
    try:
        for line in path.read_text().splitlines():
            k, sep, v = line.partition("=")
            if sep:
                out[k] = v
    except FileNotFoundError:
        pass
    return out


def read_meta(qid: str) -> dict[str, str]:
    for d in (ROOT / "questions").glob(f"*/{qid}"):
        return {**read_kv_yaml(d / "meta.yaml"), "id": qid}
    return {"id": qid}


def read_kv_yaml(path: Path) -> dict[str, str]:
    out = {}
    for line in path.read_text().splitlines():
        k, sep, v = line.partition(":")
        if sep and not line.startswith(" "):
            out[k.strip()] = v.strip()
    return out


def int_or(v: object, default: int | None = None) -> int | None:
    try:
        return int(v)
    except (TypeError, ValueError):
        return default


def session_state() -> dict | None:
    tasks_file = SESSION / "tasks"
    if not tasks_file.exists() or not tasks_file.read_text().strip():
        return None
    info = read_kv(SESSION / "info")
    flags = set()
    if (SESSION / "flags").exists():
        flags = {int_or(x) for x in (SESSION / "flags").read_text().split()}
    scores = {}
    if (SESSION / "scores").exists():
        for line in (SESSION / "scores").read_text().splitlines():
            p = line.split()
            if len(p) == 7 and int_or(p[0]) is not None:
                try:
                    pts = float(p[6])
                except ValueError:
                    continue
                scores[int(p[0])] = {"ok": int_or(p[4], 0), "checks": int_or(p[5], 0), "points": pts}
    submitted = set()
    if (SESSION / "submitted").exists():
        submitted = {int_or(x) for x in (SESSION / "submitted").read_text().split()}
    graded = bool(info.get("graded")) or info.get("mode") == "practice"
    tasks = []
    for line in tasks_file.read_text().splitlines():
        p = line.split()
        if len(p) != 3 or int_or(p[0]) is None:
            continue
        n, qid = int(p[0]), p[1]
        m = read_meta(qid)
        tasks.append({
            "n": n, "domain": m.get("domain", ""), "weight": int_or(m.get("weight"), 0),
            "time": m.get("time_estimate", ""), "context": m.get("context", ""),
            "flagged": n in flags, "submitted": n in submitted,
            # like the real exam, per-task scores stay hidden until the exam is graded
            "score": scores.get(n) if graded else None,
            # the id is a hint, so it is only revealed after grading (like the real exam)
            "id": qid if info.get("graded") or info.get("mode") == "practice" else None,
        })
    return {
        "mode": info.get("mode"), "exam": info.get("exam") or None, "seed": int_or(info.get("seed")),
        "started": int_or(info.get("started")), "deadline": int_or(info.get("deadline")),
        "graded": int_or(info.get("graded")), "created": int_or(info.get("created")),
        "current": int_or(info.get("current")), "tasks": tasks,
    }


def bank() -> list[dict]:
    out = []
    for meta in sorted((ROOT / "questions").glob("*/*/meta.yaml")):
        m = read_kv_yaml(meta)
        out.append({"id": m.get("id", meta.parent.name), "exam": m.get("exam"), "domain": m.get("domain"),
                    "weight": int_or(m.get("weight"), 0), "difficulty": int_or(m.get("difficulty"), 1),
                    "time": m.get("time_estimate", "")})
    return out


def history() -> list[dict]:
    out = []
    for f in sorted(Path(os.environ.get("LAB_HISTORY_DIR", ROOT / "history")).glob("*.json")):
        try:
            out.append(json.loads(f.read_text()))
        except (OSError, ValueError):
            continue
    return out


def terminal_origin() -> str | None:
    try:
        for line in (LAB_HOME / "hosts").read_text().splitlines():
            p = line.split()
            if len(p) >= 2 and p[1] == "lab-main-cp" and re.fullmatch(r"[0-9.]+", p[0]):
                return f"http://{p[0]}:{int_or(os.environ.get('TTYD_PORT'), 7681)}"
    except FileNotFoundError:
        pass
    return None


def terminal_url() -> str | None:
    """ttyd is served under a secret path (written by `lab web`), see cluster/node/terminal.sh."""
    origin = terminal_origin()
    try:
        token = (LAB_HOME / "ttyd-token").read_text().strip()
    except FileNotFoundError:
        return None
    if not origin or not re.fullmatch(r"[0-9a-f]{32}", token):
        return None
    return f"{origin}/{token}/"


def run_quick(*args: str) -> tuple[int, str]:
    """Run a fast CLI command (no VM work). Returns (rc, output without ANSI codes)."""
    try:
        r = subprocess.run([LAB, *args], capture_output=True, text=True, timeout=QUICK_TIMEOUT,
                           stdin=subprocess.DEVNULL, env={**os.environ, "NO_COLOR": "1"})
    except subprocess.TimeoutExpired:
        return 124, "timeout"
    return r.returncode, ANSI.sub("", r.stdout + r.stderr)


class Job:
    """One long-running CLI command at a time (exam setup, grade, end, restore...)."""

    def __init__(self) -> None:
        self.lock = threading.Lock()
        self.proc = None
        self.action = None
        self.started = None
        self.rc = None
        self.log = LAB_HOME / "web" / "job.log"

    def start(self, action: str, args: list[str]) -> bool:
        with self.lock:
            if self.proc and self.proc.poll() is None:
                return False
            self.log.parent.mkdir(parents=True, exist_ok=True)
            fh = open(self.log, "w")
            # stdout goes to a file, never /dev/null (multipass exec hangs on /dev/null)
            self.proc = subprocess.Popen([LAB, *args], stdout=fh, stderr=subprocess.STDOUT,
                                         stdin=subprocess.DEVNULL, env={**os.environ, "NO_COLOR": "1"})
            fh.close()
            self.action, self.started, self.rc = action, int(time.time()), None
            return True

    def status(self) -> dict:
        with self.lock:
            running = bool(self.proc and self.proc.poll() is None)
            if self.proc and not running:
                self.rc = self.proc.returncode
        try:
            text = ANSI.sub("", self.log.read_text(errors="replace"))[-6000:]
        except FileNotFoundError:
            text = ""
        return {"action": self.action, "running": running, "rc": self.rc, "started": self.started, "log": text}


JOB = Job()


def build_action(body: dict) -> list[str]:
    """Validate a POST /api/run body and map it to CLI args. Raises ValueError on bad input."""
    action = body.get("action")
    seed = body.get("seed")
    seed_args = []
    if seed not in (None, ""):
        if not re.fullmatch(r"\d{1,6}", str(seed)):
            raise ValueError("seed must be a number")
        seed_args = ["--seed", str(seed)]
    if action == "exam":
        if body.get("exam") not in ("cka", "cks"):
            raise ValueError("exam must be cka or cks")
        return ["exam", body["exam"], *seed_args]
    if action == "practice":
        qid = str(body.get("id", ""))
        if not ID_RE.fullmatch(qid) or qid not in {q["id"] for q in bank()}:
            raise ValueError("unknown question")
        return ["practice", qid, *seed_args]
    if action == "goto":
        n = str(body.get("n", ""))
        if not re.fullmatch(r"\d{1,2}", n):
            raise ValueError("bad task number")
        return ["goto", n]
    if action in ("grade", "end"):
        return [action]
    if action == "restore":
        return ["restore", "lab-main"]
    raise ValueError("unknown action")


class Handler(BaseHTTPRequestHandler):
    server_version = "lab-web"
    token = ""
    port = 0

    def log_message(self, fmt: str, *args: object) -> None:  # keep the terminal quiet
        pass

    def _host_ok(self) -> bool:
        return self.headers.get("Host", "") in (f"127.0.0.1:{self.port}", f"localhost:{self.port}")

    def _auth_ok(self) -> bool:
        return self._host_ok() and hmac.compare_digest(self.headers.get("X-Lab-Token", "").encode("utf-8", "replace"),
                                                     self.token.encode())

    def _send(self, code: int, body: object, ctype: str = "application/json; charset=utf-8") -> None:
        data = body if isinstance(body, bytes) else (json.dumps(body) if ctype.startswith("application/json") else body).encode()
        frame = terminal_origin() or "'none'"
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        self.send_header("Content-Security-Policy",
                         f"default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' data:; "
                         f"connect-src 'self'; frame-src {frame}; frame-ancestors 'none'; base-uri 'none'; "
                         f"form-action 'none'; object-src 'none'")
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self) -> None:
        if not self._host_ok():
            return self._send(403, {"error": "bad host"})
        u = urlparse(self.path)
        q = parse_qs(u.query)
        if u.path in ("/", "/index.html"):
            html = (STATIC / "index.html").read_text().replace("__LAB_TOKEN__", self.token)
            return self._send(200, html, "text/html; charset=utf-8")
        if u.path == "/favicon.ico":
            return self._send(204, b"", "image/x-icon")
        if u.path.startswith("/static/"):
            name = u.path[len("/static/"):]
            if name not in STATIC_FILES:
                return self._send(404, {"error": "not found"})
            return self._send(200, (STATIC / name).read_bytes(), STATIC_FILES[name] + "; charset=utf-8")
        if not u.path.startswith("/api/"):
            return self._send(404, {"error": "not found"})
        if not self._auth_ok():
            return self._send(403, {"error": "bad token"})
        n = (q.get("n") or [""])[0]
        if u.path == "/api/state":
            return self._send(200, {"session": session_state(), "job": JOB.status(), "terminal": terminal_url(),
                                    "now": int(time.time())})
        if u.path == "/api/bank":
            return self._send(200, {"questions": bank()})
        if u.path == "/api/history":
            return self._send(200, {"results": history()})
        if u.path in ("/api/task", "/api/solution", "/api/check"):
            if not re.fullmatch(r"\d{1,2}", n):
                return self._send(400, {"error": "bad task number"})
            if u.path == "/api/check":
                f = SESSION / "grade" / f"{n}.txt"
                return self._send(200, {"text": ANSI.sub("", f.read_text()) if f.exists() else ""})
            args = ["task", n, "--raw"] if u.path == "/api/task" else ["solution", n]
            rc, out = run_quick(*args)
            return self._send(200 if rc == 0 else 409, {"md": out} if rc == 0 else {"error": out.strip()})
        return self._send(404, {"error": "not found"})

    def do_POST(self) -> None:
        if not self._auth_ok():
            return self._send(403, {"error": "bad token"})
        try:
            length = min(int(self.headers.get("Content-Length", "0")), 4096)
            body = json.loads(self.rfile.read(length) or b"{}")
            if not isinstance(body, dict):
                raise ValueError("body must be an object")
        except ValueError as e:
            return self._send(400, {"error": f"bad request: {e}"})
        path = urlparse(self.path).path
        if path == "/api/flag":
            n = str(body.get("n", ""))
            if not re.fullmatch(r"\d{1,2}", n):
                return self._send(400, {"error": "bad task number"})
            rc, out = run_quick("flag", n)
            return self._send(200 if rc == 0 else 409, {"ok": rc == 0, "out": out.strip()})
        if path == "/api/run":
            try:
                args = build_action(body)
            except ValueError as e:
                return self._send(400, {"error": str(e)})
            if not JOB.start(body["action"], args):
                return self._send(409, {"error": "another action is still running"})
            return self._send(202, {"ok": True})
        return self._send(404, {"error": "not found"})


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=int(os.environ.get("LAB_WEB_PORT", "7680")))
    a = ap.parse_args()
    Handler.token = secrets.token_urlsafe(24)
    Handler.port = a.port
    srv = ThreadingHTTPServer(("127.0.0.1", a.port), Handler)
    print(f"lab web: http://127.0.0.1:{a.port}/  (Ctrl+C to stop)", flush=True)
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()

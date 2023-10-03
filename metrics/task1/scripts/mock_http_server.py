#!/usr/bin/env python3
"""Минимальный HTTP‑сервер для задания 6: /ok -> 200, /err -> 404. Отдаёт метрики в формате Prometheus."""

from http.server import HTTPServer, BaseHTTPRequestHandler
from collections import defaultdict
from threading import Lock

COUNTS = defaultdict(int)
LOCK = Lock()
METRIC = "mock_http_requests_total"


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        with LOCK:
            if self.path.rstrip("/") in ("", "/ok"):
                code = 200
            elif self.path.rstrip("/") == "/err":
                code = 404
            else:
                code = 404
            COUNTS[str(code)] += 1

        self.send_response(code)
        self.end_headers()
        self.wfile.write(f"{code}\n".encode())

    def log_message(self, *args):
        pass


def metrics():
    with LOCK:
        lines = [f"# HELP {METRIC} Total HTTP requests.", f"# TYPE {METRIC} counter"]
        for code, n in sorted(COUNTS.items()):
            lines.append(f'{METRIC}{{code="{code}"}} {n}')
    return "\n".join(lines) + "\n"


class HandlerWithMetrics(Handler):
    def do_GET(self):
        if self.path.rstrip("/") == "/metrics":
            self.send_response(200)
            self.send_header("Content-Type", "text/plain; charset=utf-8")
            self.end_headers()
            self.wfile.write(metrics().encode())
            return
        super().do_GET()


def main():
    port = 9095
    server = HTTPServer(("0.0.0.0", port), HandlerWithMetrics)
    print(f"Mock HTTP: http://127.0.0.1:{port}/  /ok -> 200  /err -> 404  /metrics", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()

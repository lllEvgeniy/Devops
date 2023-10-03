#!/usr/bin/env python3
"""HTTP‑сервер для приёма webhook от Alertmanager: лог в файл + опционально Telegram."""
import json
import os
import sys
import urllib.request
from http.server import HTTPServer, BaseHTTPRequestHandler
from datetime import datetime

LOG_PATH = "/home/jakins/project/devops/metrics/task1/alertmanager-notifications.log"

# Telegram: задать TELEGRAM_BOT_TOKEN и TELEGRAM_CHAT_ID в окружении (не хранить в репо)
TELEGRAM_BOT_TOKEN = os.environ.get("TELEGRAM_BOT_TOKEN", "").strip()
TELEGRAM_CHAT_ID = os.environ.get("TELEGRAM_CHAT_ID", "").strip()


def send_telegram(text: str) -> None:
    if not TELEGRAM_BOT_TOKEN or not TELEGRAM_CHAT_ID:
        return
    url = f"https://api.telegram.org/bot{TELEGRAM_BOT_TOKEN}/sendMessage"
    data = json.dumps({"chat_id": TELEGRAM_CHAT_ID, "text": text, "parse_mode": "HTML"}).encode("utf-8")
    req = urllib.request.Request(url, data=data, method="POST", headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            if r.status != 200:
                print(f"Telegram API error: {r.status}", file=sys.stderr, flush=True)
    except Exception as e:
        print(f"Telegram send error: {e}", file=sys.stderr, flush=True)


def format_alert_for_telegram(data: dict) -> str:
    alerts = data.get("alerts", [])
    status = data.get("status", "")
    lines = [f"<b>Alertmanager [{status}]</b>"]
    for a in alerts:
        labels = a.get("labels", {})
        ann = a.get("annotations", {})
        name = labels.get("alertname", "?")
        summary = ann.get("summary", ann.get("description", ""))
        lines.append(f"• <b>{name}</b>: {summary}")
    return "\n".join(lines)


class WebhookHandler(BaseHTTPRequestHandler):
    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0))
        body = self.rfile.read(length) if length else b""
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write(b"OK\n")

        try:
            data = json.loads(body)
            line = json.dumps(
                {"ts": datetime.utcnow().isoformat() + "Z", "payload": data},
                ensure_ascii=False,
            )
            print(line, flush=True)
            with open(LOG_PATH, "a", encoding="utf-8") as f:
                f.write(line + "\n")
            if TELEGRAM_BOT_TOKEN and TELEGRAM_CHAT_ID:
                send_telegram(format_alert_for_telegram(data))
        except Exception as e:
            print(f"error: {e}", file=sys.stderr, flush=True)

    def log_message(self, format, *args):
        pass


def main():
    server = HTTPServer(("127.0.0.1", 9099), WebhookHandler)
    print("Webhook receiver: http://127.0.0.1:9099/", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()

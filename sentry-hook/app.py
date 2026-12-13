"""Sentry -> Rocket.Chat webhook relay.

Receives Sentry project webhooks at POST /sentry/<token>, formats a plain-text
message and posts it to one of two Rocket.Chat incoming webhooks depending on
the alert level: fatal/error go to the critical channel, everything else
(warning, info) goes to the default channel.

Env vars (set in docker-compose.yml from .env):
  RC_HOOK_URL_CRITICAL  incoming webhook URL that posts to #alerts-critical
  RC_HOOK_URL_DEFAULT   incoming webhook URL that posts to #alerts
  SENTRY_HOOK_SECRET    token embedded in the Sentry webhook URL path
"""

import os

import requests
from flask import Flask, abort, jsonify, request

app = Flask(__name__)

CRITICAL_URL = os.environ.get("RC_HOOK_URL_CRITICAL", "")
DEFAULT_URL = os.environ.get("RC_HOOK_URL_DEFAULT", "")
TOKEN = os.environ.get("SENTRY_HOOK_SECRET", "")
CRITICAL_LEVELS = {"fatal", "error"}


def format_event(data: dict) -> str:
    event = data.get("event") or {}
    title = event.get("title") or data.get("message") or "Sentry alert"
    level = (data.get("level") or event.get("level") or "error").lower()
    project = data.get("project_name", "sentry")
    link = event.get("web_url") or data.get("url") or ""
    culprit = event.get("culprit") or ""

    lines = ["[SENTRY] [{}] {}".format(level.upper(), title)]
    if culprit:
        lines.append("Where: {}".format(culprit))
    lines.append("Project: {}".format(project))
    if link:
        lines.append("Details: {}".format(link))
    return "\n".join(lines)


@app.get("/healthz")
def healthz():
    return jsonify(ok=True)


@app.post("/sentry/<token>")
def sentry(token):
    if not TOKEN or token != TOKEN:
        abort(401)
    data = request.get_json(silent=True) or {}
    text = format_event(data)
    level = (data.get("level") or (data.get("event") or {}).get("level") or "error").lower()
    target = CRITICAL_URL if level in CRITICAL_LEVELS else DEFAULT_URL
    if not target:
        abort(500, "Rocket.Chat webhook URL is not configured yet (see .env)")
    requests.post(target, json={"text": text}, timeout=10)
    return jsonify(ok=True, delivered="critical" if level in CRITICAL_LEVELS else "default")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8123)

#!/usr/bin/env bash
# Creates the team channels. Safe to run again: existing channels are kept.
# Public channels anyone can join; private ones are invite-only.
#
# Usage: ./channels.sh            (reads domain and admin login from .env)
#   PUBLIC_CHANNELS="a b" PRIVATE_CHANNELS="c" ./channels.sh
set -euo pipefail
cd "$(dirname "$0")"
PUBLIC_CHANNELS="${PUBLIC_CHANNELS-sales bugs}"
PRIVATE_CHANNELS="${PRIVATE_CHANNELS-developers tech-team}"

env_value() { sed -n "s/^$1=//p" .env; }
base="https://$(env_value CHAT_DOMAIN)/api/v1"
body() {
  ADMIN_USERNAME="$(env_value ADMIN_USERNAME)" ADMIN_PASS="$(env_value ADMIN_PASS)" \
    python3 -c 'import json,os;print(json.dumps({"user":os.environ["ADMIN_USERNAME"],"password":os.environ["ADMIN_PASS"]}))'
}
auth="$(mktemp)"
trap 'curl -s -K "$auth" -X POST "$base/logout" >/dev/null 2>&1 || true; rm -f "$auth"' EXIT
# Token goes into a private curl config file so it never shows up in `ps`
body | curl -sf -H 'Content-Type: application/json' -d @- "$base/login" |
  python3 -c 'import json,sys;d=json.load(sys.stdin)["data"];print("header = \"X-Auth-Token: %s\"\nheader = \"X-User-Id: %s\"" % (d["authToken"],d["userId"]))' >"$auth"

create() { # create <channels|groups> <name>
  result="$(curl -s -K "$auth" -H 'Content-Type: application/json' -d "{\"name\":\"$2\"}" "$base/$1.create")"
  case "$result" in
    *'"success":true'*) echo "created $2" ;;
    *duplicate-channel-name*) echo "exists  $2" ;;
    *) echo "FAILED  $2: $result" >&2; return 1 ;;
  esac
}
# The first admin is not added to #general automatically
curl -sf -K "$auth" -H 'Content-Type: application/json' -d '{"roomId":"GENERAL"}' "$base/channels.join" >/dev/null ||
  { echo "FAILED  joining general" >&2; exit 1; }
echo "joined  general"
for name in $PUBLIC_CHANNELS; do create channels "$name"; done
for name in $PRIVATE_CHANNELS; do create groups "$name"; done

#!/usr/bin/env bash
# Prepares .env from .env.example: fills domains, generates all secrets,
# creates the Jitsi config directories. Run this ONCE on the VPS, from the
# kit directory, before the first `docker compose up -d`.
#
# Usage: ./setup.sh <chat.domain> <meet.domain> <admin-email>
# Example: ./setup.sh chat.acme.io meet.acme.io it@acme.io

set -euo pipefail

if [ "$#" -ne 3 ]; then
  echo "Usage: $0 <chat.domain> <meet.domain> <admin-email>"
  exit 1
fi

CHAT_DOMAIN="$1"
MEET_DOMAIN="$2"
ADMIN_EMAIL="$3"

# These characters would corrupt the sed replacements below
case "$CHAT_DOMAIN$MEET_DOMAIN$ADMIN_EMAIL" in
  *[\&\|\\[:space:]]*) echo "Domains and email must not contain & | \\ or spaces"; exit 1 ;;
esac

if [ -f .env ] || [ -f jitsi.env ]; then
  echo ".env already exists - keeping it. Delete .env and jitsi.env first if you want a clean start."
  exit 0
fi

# Detect the public IPv4 of this machine (needed by the Jitsi media bridge)
VPS_IP="$(curl -4 -s --max-time 10 https://ifconfig.me || true)"
if [ -z "${VPS_IP}" ]; then
  echo "Could not auto-detect the public IPv4. Enter it manually:"
  read -r VPS_IP
fi

gen() { openssl rand -hex 24; }

umask 077
cp .env.example .env
cp jitsi.env.example jitsi.env
sed -i \
  -e "s|__CHAT_DOMAIN__|${CHAT_DOMAIN}|g" \
  -e "s|__MEET_DOMAIN__|${MEET_DOMAIN}|g" \
  -e "s|__ADMIN_EMAIL__|${ADMIN_EMAIL}|g" \
  -e "s|__ADMIN_PASS__|$(gen)|g" \
  -e "s|__SENTRY_HOOK_SECRET__|$(gen)|g" \
  .env
sed -i \
  -e "s|__MEET_DOMAIN__|${MEET_DOMAIN}|g" \
  -e "s|__VPS_IP__|${VPS_IP}|g" \
  -e "s|__JWT_APP_SECRET__|$(gen)|g" \
  -e "s|__JICOFO_AUTH_PASSWORD__|$(gen)|g" \
  -e "s|__JVB_AUTH_PASSWORD__|$(gen)|g" \
  jitsi.env

umask 022
mkdir -p jitsi-cfg/web jitsi-cfg/jicofo jitsi-cfg/jvb \
         jitsi-cfg/storage/web jitsi-cfg/storage/transcripts jitsi-cfg/storage/prosody \
         jitsi-cfg/prosody/config jitsi-cfg/prosody/prosody-plugins-custom
# The Jitsi containers run as uid 1000 and must be able to write these
chown -R 1000:1000 jitsi-cfg

echo "Ready. Admin login (keep it private): grep ^ADMIN_ .env"
echo "Point ${CHAT_DOMAIN} and ${MEET_DOMAIN} at ${VPS_IP}, then run: docker compose up -d"

#!/usr/bin/env bash
# Prepares .env from .env.example: fills domains, generates all secrets,
# creates the Jitsi config directories. Run this ONCE on the VPS, from the
# kit directory, before the first `docker compose up -d`.
#
# Usage: ./setup.sh <chat.domain> <meet.domain> <hooks.domain> <letsencrypt-email>
# Example: ./setup.sh chat.acme.io meet.acme.io hooks.acme.io it@acme.io

set -euo pipefail

if [ "$#" -lt 4 ]; then
  echo "Usage: $0 <chat.domain> <meet.domain> <hooks.domain> <letsencrypt-email>"
  exit 1
fi

CHAT_DOMAIN="$1"
MEET_DOMAIN="$2"
HOOKS_DOMAIN="$3"
ACME_EMAIL="$4"

if [ -f .env ]; then
  echo ".env already exists - keeping it. Delete it first if you want a clean start."
  exit 0
fi

# Detect the public IPv4 of this machine (needed by the Jitsi media bridge)
VPS_IP="$(curl -4 -s --max-time 10 https://ifconfig.me || true)"
if [ -z "${VPS_IP}" ]; then
  echo "Could not auto-detect the public IPv4. Enter it manually:"
  read -r VPS_IP
fi

gen() { openssl rand -hex 24; }

cp .env.example .env
sed -i \
  -e "s|__CHAT_DOMAIN__|${CHAT_DOMAIN}|g" \
  -e "s|__MEET_DOMAIN__|${MEET_DOMAIN}|g" \
  -e "s|__HOOKS_DOMAIN__|${HOOKS_DOMAIN}|g" \
  -e "s|__ACME_EMAIL__|${ACME_EMAIL}|g" \
  -e "s|__ADMIN_EMAIL__|${ACME_EMAIL}|g" \
  -e "s|__VPS_IP__|${VPS_IP}|g" \
  -e "s|__ADMIN_PASS__|$(gen)|g" \
  -e "s|__JICOFO_AUTH_PASSWORD__|$(gen)|g" \
  -e "s|__JVB_AUTH_PASSWORD__|$(gen)|g" \
  -e "s|__SENTRY_HOOK_SECRET__|$(gen)|g" \
  .env

mkdir -p jitsi-cfg/web jitsi-cfg/transcripts \
         jitsi-cfg/prosody/config jitsi-cfg/prosody/prosody-plugins-custom \
         jitsi-cfg/jicofo jitsi-cfg/jvb
chmod 600 .env

echo "------------------------------------------------------------"
echo "Ready. Your Rocket.Chat admin credentials:"
grep -E "^(ADMIN_USERNAME|ADMIN_EMAIL|ADMIN_PASS)=" .env
echo "------------------------------------------------------------"
echo "Next: make sure DNS records point ${CHAT_DOMAIN}, ${MEET_DOMAIN} and"
echo "${HOOKS_DOMAIN} at ${VPS_IP}, then run: docker compose up -d"

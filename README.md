# Self-Hosted Slack Replacement Kit

One Docker Compose stack: Rocket.Chat (chat) + MongoDB 8.2 + Jitsi Meet
(group calls) + Caddy (automatic HTTPS) + a tiny Sentry webhook relay.

A complete PDF runbook is being finalized and will be added to this repo.
This README covers everything needed to get the stack running.

## Quick start (about 30 minutes, mostly DNS propagation)

```bash
# 1. Provision a fresh Ubuntu 24.04 VPS: 4 vCPU / 8 GB RAM / 100 GB SSD
# 2. Open firewall ports: 22/tcp, 80/tcp, 443/tcp, 10000/udp
# 3. Create 3 DNS A records -> VPS IP:   chat.yourdomain  meet.yourdomain  hooks.yourdomain
# 4. Install Docker, then upload this folder to /opt/slack-selfhost-kit
ssh root@YOUR_VPS_IP
apt-get update && apt-get -y install docker.io docker-compose-v2
# 5. Configure (fills domains, generates all secrets)
cd /opt/slack-selfhost-kit
./setup.sh chat.yourdomain.com meet.yourdomain.com hooks.yourdomain.com you@example.com
# 6. Launch
docker compose up -d
docker compose logs -f rocketchat   # wait until the server logs that it is running
```

Admin login: `grep -E 'ADMIN_' .env` (username `admin`, generated password).

After first boot, finish setup inside Rocket.Chat (push gateway, Jitsi
provider, mobile ringing) - covered in the full guide. The Sentry/Datadog
relay ships pre-wired but is OPTIONAL and deferred for now: leave
`RC_HOOK_URL_*` empty until you want to wire alerts into your channels.

## File map

| File | Purpose |
| --- | --- |
| `docker-compose.yml` | The whole stack, 9 containers |
| `.env.example` | All configuration; `setup.sh` turns it into `.env` |
| `Caddyfile` | Reverse proxy + automatic Let's Encrypt certificates |
| `setup.sh` | One-time configuration script (domains, secrets, dirs) |
| `sentry-hook/` | Flask relay: Sentry webhooks -> #alerts / #alerts-critical (optional, deferred) |

## Daily operations

```bash
docker compose ps                      # status
docker compose logs -f rocketchat      # logs
# Backup (run nightly via cron):
docker exec slack-selfhost-mongo-1 sh -c 'mongodump --archive --gzip' > mongo-$(date +%F).archive.gz
docker run --rm -v slack-selfhost_rocketchat_uploads:/data -v $PWD:/backup alpine \
  tar czf /backup/uploads-$(date +%F).tgz -C /data .
# Update Rocket.Chat: edit RC_RELEASE in .env, then
docker compose pull && docker compose up -d
```

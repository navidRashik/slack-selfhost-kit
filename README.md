# Self-Hosted Slack Replacement Kit

One Docker Compose stack: Rocket.Chat (chat) + MongoDB 8.2 + Jitsi Meet
(group calls) + Caddy (automatic HTTPS) + a tiny Sentry webhook relay.

## Component versions (verified 2026-12-13)

| Component | What this kit runs | Latest upstream |
| --- | --- | --- |
| Rocket.Chat | 9.1.0, pinned via `RC_RELEASE` | 9.1.0 (released 2026-12-03) - the kit is on the newest release |
| MongoDB | `mongo:8.2` tag, auto-pulls the latest 8.2.x patch | Rocket.Chat 9.1 officially supports MongoDB 8.x (verified with 8.2); MongoDB 9.0 is not supported by Rocket.Chat yet, so it is deliberately not used |
| Jitsi Meet | `:stable` images, always the latest stable release | stable-11509-2 (2026-12-03) |
| Caddy | `caddy:2-alpine`, auto-tracks the latest 2.x | 2.11.9 |
| sentry-hook (optional) | python:3.14-alpine, flask 3.1.3, requests 2.34.2, gunicorn 27.0.1 | rebuilt with `docker compose build` |

## Why this exists

A 50-person team (mixed technical and non-technical) wanted a Slack replacement they
fully control: one VPS, about 30 minutes of setup, automatic TLS, and no per-seat
fees. Data stays on the team's own server, official Rocket.Chat apps connect directly
to the workspace URL (no app-store publishing), and push notifications ride
Rocket.Chat's free official gateway.

**Use cases:** daily chat (channels, DMs, threads, file sharing), voice and video
calls through self-hosted Jitsi (desktop solid; mobile ringing upstream-experimental),
mobile push, ops alerts from Sentry/Datadog via the optional relay (deferred), and
REST API / MCP access for bots and AI agents.

## Documentation

- `Self-Hosted-Slack-Setup-Guide.pdf` — the complete 13-page runbook: deploy,
  workspace setup, push gateway, Jitsi calls, MCP/CLI access, backups, troubleshooting
- [AGENTS.md](AGENTS.md) — project context for AI agents and maintainers: what this
  is, why every decision was made, hard rules for changing anything
- [ROADMAP.md](ROADMAP.md) — phased plan (deployment → Plane CE tracking →
  observability → agents → hardening) and the decision log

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
provider, mobile ringing) - covered in the PDF guide. The Sentry/Datadog
relay ships pre-wired but is OPTIONAL: leave `RC_HOOK_URL_*` empty for now
and connect your alert sources later (see Appendix A of the guide).

## File map

| File | Purpose |
| --- | --- |
| `docker-compose.yml` | The whole stack, 9 containers |
| `.env.example` | All configuration; `setup.sh` turns it into `.env` |
| `Caddyfile` | Reverse proxy + automatic Let's Encrypt certificates |
| `setup.sh` | One-time configuration script (domains, secrets, dirs) |
| `sentry-hook/` | Flask relay: Sentry webhooks -> #alerts / #alerts-critical |
| `AGENTS.md` | Project context for AI agents and maintainers |
| `ROADMAP.md` | Phased plan and decision log |
| `Self-Hosted-Slack-Setup-Guide.pdf` | The complete runbook |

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

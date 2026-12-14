# Self-Hosted Slack Replacement Kit

One Docker Compose stack: Rocket.Chat (chat) + MongoDB 8.0 + Jitsi Meet
(group calls) + Caddy (automatic HTTPS) + an optional Sentry webhook relay.

## Component versions (verified 2026-12-13)

| Component | Pinned as |
| --- | --- |
| Rocket.Chat | 9.1.0 (`RC_RELEASE`) |
| MongoDB | `mongo:8.0` (`MONGO_RELEASE`), the only series Rocket.Chat 9.1.0 lists |
| Jitsi Meet | `ghcr.io/jitsi/*:stable-11509-2` (`JITSI_VERSION`) |
| Caddy | `caddy:2-alpine` |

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

## Read before you deploy

- **No DNS record for calls?** Pass `chat.yourdomain.com:8443` as the meet
  domain to `setup.sh` and open 8443/tcp.
- **Push limit.** Mobile push needs Rocket.Chat Cloud registration and the free
  plans cap monthly pushes; message text passes through their gateway unless you
  turn on "hide content". Check https://www.rocket.chat/pricing against your team size.
- **Calls need two manual steps.** Register the workspace with Rocket.Chat
  Cloud, then install the Jitsi app in Administration > Marketplace (the store
  refuses installs over the API until it is "bought" in the UI).
- **Open UDP 10000 at the hosting provider too**, not only in ufw, or calls
  fail with "your network may be blocking the call".
- **Meetings are private.** Jitsi only accepts tokens signed by Rocket.Chat.
  In the app set: domain = your meet domain,
  Token authentication = on, Application ID = `rocketchat`, Secret =
  `JWT_APP_SECRET` from `jitsi.env`, Token audience = `RocketChat`.
- **Sign-up is closed.** Admins create or invite users.
- **Docker bypasses ufw** for published ports (80, 443, 10000/udp here).

## Documentation

- [AGENTS.md](AGENTS.md) — project context for AI agents and maintainers: what this
  is, why every decision was made, hard rules for changing anything
- [ROADMAP.md](ROADMAP.md) — phased plan (deployment → Plane CE tracking →
  observability → agents → hardening) and the decision log

## Quick start

```bash
# 0. SSH keys only: set PasswordAuthentication no once your key works
# 1. Fresh Ubuntu VPS (MongoDB 8.0 will not start on Linux 6.19 - 7.0.13,
#    check with `uname -r`): 4 vCPU / 8 GB RAM / 100 GB SSD. SSH keys only.
# 2. Firewall, at the host panel too: 22/tcp, 80/tcp, 443/tcp, 10000/udp
#    (plus 8443/tcp if meetings use port 8443)
# 3. DNS A records -> VPS IP:   chat.yourdomain   meet.yourdomain
# 4. Install Docker and clone this repo
apt-get update && apt-get -y install docker.io docker-compose-v2 git
git clone https://github.com/navidRashik/slack-selfhost-kit.git /opt/slack-selfhost-kit
cd /opt/slack-selfhost-kit
# 5. Configure (writes .env and jitsi.env with generated secrets)
./setup.sh chat.yourdomain.com meet.yourdomain.com admin@yourdomain.com
# 6. Launch
docker compose up -d
docker compose logs -f rocketchat
```

Admin login: `grep ^ADMIN_ .env`. The third `setup.sh` argument is the admin account's email.

Then create the team channels (`general` already exists):

```bash
./channels.sh   # public: sales, bugs; invite-only: developers, tech-team
```

`channels.sh` logs in with the password in `.env`, so run it first. Then change
that password and turn on 2FA.

## File map

| File | Purpose |
| --- | --- |
| `docker-compose.yml` | The whole stack |
| `.env.example` | All configuration; `setup.sh` turns it into `.env` |
| `Caddyfile` | Reverse proxy + automatic Let's Encrypt certificates |
| `setup.sh` | One-time configuration script (domains, secrets, dirs) |
| `jitsi.env.example` | Jitsi settings and token login |
| `channels.sh` | Creates the team channels |
| `backup.sh` | Nightly database dump |
| `sentry-hook/` | Flask relay: Sentry webhooks -> #alerts / #alerts-critical |
| `AGENTS.md` | Project context for AI agents and maintainers |
| `ROADMAP.md` | Phased plan and decision log |

## Daily operations

```bash
docker compose ps                      # status
docker compose logs -f rocketchat      # logs
# Backup (add to cron; copy the files off the server):
./backup.sh
# Update Rocket.Chat: edit RC_RELEASE in .env, then
docker compose pull && docker compose up -d
```

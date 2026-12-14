# ROADMAP — Phased Plan and Decision Log

Companion to [AGENTS.md](AGENTS.md) (project context and hard rules). This file
tracks what is done, what is next, and why each decision was made. Update it when a
phase completes or a decision changes.

## Phase 0 — Self-hosted chat kit (this repo) — DONE

- Rocket.Chat 9.1.0 + MongoDB 8.0 + Jitsi Meet + Caddy, one compose file
- One-time `setup.sh`, `channels.sh`, `backup.sh`; optional alert relay

## Phase 1 — Production deployment — PARTLY DONE (open items below)

- [x] Server set up, SSH keys only, DNS for chat and meet
- [x] Workspace registered with Rocket.Chat Cloud, Jitsi app installed
- [x] Admin, team accounts and channels
- [ ] Open UDP 10000 at the hosting provider, then test a real call
- [ ] Push on one Android and one iPhone
- [ ] Mail server (SMTP) for invites and password resets
- [ ] Off-site backup copy and a restore drill

## Phase 2 — Project tracking (ClickUp replacement) — DEPLOYED

Plane Community Edition v1.5.1, self-hosted, from its own kit. It runs on the
chat server as a separate compose project (decision #6).

- [x] Deployed behind this kit's Caddy (site file supplied by the Plane kit), sign-up off, team accounts
- [ ] Copy existing ClickUp data
- [ ] Task alerts into a chat channel
- Not in CE (paid tiers only): wiki, time tracking, templates, dashboards,
  initiatives, teamspaces, integration marketplace
- Alternatives evaluated (2026-12): OpenProject CE (runner-up, free Gantt and
  time tracking), Vikunja, Taiga, WeKan / Planka / Kanboard, Huly

## Phase 3 — Observability (Sentry / Datadog) — DEFERRED (decision #3)

- The `sentry-hook/` relay is already staged in this repo, disabled by default
- To activate later: fill `RC_HOOK_URL_CRITICAL` / `RC_HOOK_URL_DEFAULT` in `.env`,
  then point Sentry (or any JSON webhook source) at
  `https://hooks.<domain>/sentry/<SENTRY_HOOK_SECRET>` — fatal/error events go to the
  critical channel, everything else to the default channel
- Open question at that time: self-hosted Sentry (heavy, needs its own VPS) vs SaaS
  vs Datadog agent only

## Phase 4 — Automation and AI agents — PLANNED

- One limited bot user per integration (never automate as admin)
- Incoming webhooks for one-way posts (CI results, cron jobs)
- MCP server for Rocket.Chat so coding agents can search messages and post updates;
  runs wherever the agent lives, talks to the same REST API

## Phase 5 — Hardening and durability — BACKLOG

- Offsite backup copies (rclone to S3/B2) plus a monthly restore drill
- External uptime monitoring for chat and meet
- Log rotation and a scheduled `docker system prune`
- SSH hardening (keys only, fail2ban)

## Decision log

| # | Decision | Rationale |
| --- | --- | --- |
| 1 | Rocket.Chat as the Slack replacement | Bundled Jitsi calls, free official push gateway, official iOS/Android/desktop apps that connect to any self-hosted URL |
| 2 | No app-store publishing | Official Rocket.Chat apps connect directly to the workspace URL; a custom store listing adds nothing |
| 3 | Sentry/Datadog integration deferred | Relay ships staged but disabled; wire alerts only when observability is actually needed |
| 4 | Mobile call ringing accepted as experimental | Desktop calls fully solid; mobile rings via an upstream experimental flag — communicated to the team |
| 5 | Plane CE for project tracking | $0 self-hosted, unlimited users, closest modern UX to ClickUp; OpenProject CE is the runner-up when Gantt/wiki/time tracking are must-haves |
| 6 | Plane runs on the chat server as its own compose project (changed 2026-12-13) | The server had about 5 GB free and a second server costs money; move it if chat slows down |
| 7 | MongoDB on 8.0 (was 8.2, changed 2026-12-13 before any data existed) | Rocket.Chat 9.1.0's releases API lists `compatibleMongoVersions: ["8.0"]` (verified with 8.2); MongoDB 9.0 exists upstream but would fail Rocket.Chat's version check - revisit when Rocket.Chat adds 9.x support |

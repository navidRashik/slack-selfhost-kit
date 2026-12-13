# ROADMAP — Phased Plan and Decision Log

Companion to [AGENTS.md](AGENTS.md) (project context and hard rules). This file
tracks what is done, what is next, and why each decision was made. Update it when a
phase completes or a decision changes.

## Phase 0 — Self-hosted chat kit (this repo) — DONE

- Rocket.Chat 9.1.0 + MongoDB 8.2 + Jitsi Meet + Caddy, one VPS, one compose file
- One-time `setup.sh` (domains, generated secrets, Jitsi config dirs)
- Optional Sentry/Datadog relay staged but disabled
- 13-page PDF runbook (`Self-Hosted-Slack-Setup-Guide.pdf`)
- Version audit 2026-12-13: Rocket.Chat 9.1.0 confirmed as the newest release;
  MongoDB held at 8.2 (Rocket.Chat 9.1.0 lists only the 8.0-series as
  compatible); Jitsi `:stable` = stable-11509-2; Caddy 2.11.9; sentry-hook
  on python 3.14-alpine, flask 3.1.3, requests 2.34.2, gunicorn 27.0.1

## Phase 1 — Production deployment — NEXT

- Provision the VPS (Ubuntu 24.04, 4 vCPU / 8 GB / 100 GB SSD), open
  22/tcp, 80/tcp, 443/tcp, 10000/udp
- Create DNS A records: `chat.`, `meet.`, `hooks.` → VPS IP
- Run `./setup.sh ...` then `docker compose up -d`; log in as admin
- Register the workspace for push (Administration → Connectivity Service, guide §6.1)
- Verify end to end: admin login, channel + thread + file upload, a web call, a call
  from a phone on mobile data (proves UDP 10000), push on one Android and one iPhone
- Estimated effort: 30 minutes plus DNS propagation. Blocker: none.

## Phase 2 — Project tracking (ClickUp replacement) — PLANNED, awaiting go-ahead

Decision on record: **Plane Community Edition, self-hosted** ($0, unlimited users).

- Separate VPS (4 vCPU / 8 GB) — do NOT co-locate with the chat stack (decision #6)
- Same kit pattern as this repo: `docker-compose.yml` + Caddyfile + `.env.example` +
  `setup.sh`, domain `tasks.<yourdomain>`, in its own repo (e.g. `plane-selfhost-kit`)
  so each stack stays independently deployable
- Included in CE: unlimited projects and work items with subtasks, comments, Cycles,
  Modules, Pages, estimates, multiple views
- Not in CE (paid tiers only): Wiki, time tracking, templates, dashboards,
  Initiatives, Teamspaces, integration marketplace
- Alternatives evaluated (2026-12):
  - **OpenProject CE** — runner-up; free Gantt with dependencies, wiki, and time
    tracking (Plane charges for these); heavier UI
  - **Plane Pro cloud** — ~$6/seat/month (≈$225/month for 50 seats on annual
    billing); rejected on cost
  - Also reviewed: Huly (all-in-one, heavy), Vikunja (lightweight), Taiga (scrum),
    WeKan / Planka / Kanboard (kanban-only)
- Research note: Plane's cloud Free plan caps at 12 members; that limit does **not**
  apply to self-hosted CE (confirmed by maintainers, plane issue #9086)

## Phase 3 — Observability (Sentry / Datadog) — DEFERRED (decision #3)

- The `sentry-hook/` relay is already staged in this repo, disabled by default
- To activate later: fill `RC_HOOK_URL_CRITICAL` / `RC_HOOK_URL_DEFAULT` in `.env`,
  then point Sentry (or any JSON webhook source) at
  `https://hooks.<domain>/sentry/<SENTRY_HOOK_SECRET>` — fatal/error events go to the
  critical channel, everything else to the default channel
- Open question at that time: self-hosted Sentry (heavy, needs its own VPS) vs SaaS
  vs Datadog agent only

## Phase 4 — Automation and AI agents — PLANNED

- One limited bot user per integration (never automate as admin — guide §8.1)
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
| 6 | Plane on a separate VPS | Keeps the 8 GB chat VPS within its RAM budget and isolates failure domains |
| 7 | MongoDB on 8.0 (was 8.2, changed 2026-12-13 before any data existed) | Rocket.Chat 9.1.0's releases API lists `compatibleMongoVersions: ["8.0"]` (verified with 8.2); MongoDB 9.0 exists upstream but would fail Rocket.Chat's version check - revisit when Rocket.Chat adds 9.x support |

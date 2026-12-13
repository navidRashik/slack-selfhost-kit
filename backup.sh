#!/usr/bin/env bash
# Nightly dump of the Rocket.Chat database (messages and, by default, uploads).
# Keeps 14 days in ./backups. Copy them off this machine: a backup on the same
# disk does not survive losing the server.
set -euo pipefail
cd "$(dirname "$0")"
umask 077
mkdir -p backups
out="backups/mongo-$(date +%F).archive.gz"
docker compose exec -T mongo mongodump --quiet --archive --gzip > "$out.tmp"
mv "$out.tmp" "$out"
find backups -name 'mongo-*.archive.gz' -mtime +14 -delete

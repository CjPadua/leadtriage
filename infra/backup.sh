#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
set -a; source .env; set +a

BACKUP_DIR="$HOME/backups/n8n"
KEEP_DAYS=7
mkdir -p "$BACKUP_DIR"

STAMP=$(date +%Y-%m-%d_%H%M)
FILE="$BACKUP_DIR/n8n_$STAMP.sql.gz"

docker compose exec -T postgres pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" | gzip > "$FILE.tmp"
mv "$FILE.tmp" "$FILE"

find "$BACKUP_DIR" -name 'n8n_*.sql.gz' -mtime +"$KEEP_DAYS" -delete

echo "Backup written: $FILE ($(du -h "$FILE" | cut -f1))"
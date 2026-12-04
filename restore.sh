#!/bin/bash
set -euo pipefail

PROJECT_DIR="/srv/together-backend"
DB_CONTAINER="together-db"

MARIADB_BACKUP_FILE="${1:-}"
PUBLIC_BACKUP_FILE="${2:-}"

if [[ -z "$MARIADB_BACKUP_FILE" || -z "$PUBLIC_BACKUP_FILE" ]]; then
  echo "Usage: $0 <mariadb_backup.sql.gz> <public_backup.tar.gz>"
  exit 1
fi

[[ -f "$MARIADB_BACKUP_FILE" ]] || {
  echo "Not found: $MARIADB_BACKUP_FILE"
  exit 1
}
[[ -f "$PUBLIC_BACKUP_FILE" ]] || {
  echo "Not found: $PUBLIC_BACKUP_FILE"
  exit 1
}

read -r -p "This overwrites the current database and uploads. Continue? [y/N] " answer
[[ "$answer" == "y" ]] || {
  echo "Aborted."
  exit 1
}

echo "Restoring MariaDB from $MARIADB_BACKUP_FILE..."
gunzip <"$MARIADB_BACKUP_FILE" | docker exec -i "$DB_CONTAINER" sh -c \
  'MYSQL_PWD="$MYSQL_PASSWORD" mariadb -u"$MYSQL_USER"'

echo "Extracting uploads to $PROJECT_DIR/uploads..."
mkdir -p "$PROJECT_DIR/uploads"
tar -xzf "$PUBLIC_BACKUP_FILE" -C "$PROJECT_DIR/uploads"

echo "Restore completed."

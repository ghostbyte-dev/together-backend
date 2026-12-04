#!/bin/bash
set -euo pipefail

PROJECT_DIR="/srv/together-backend"
BACKUP_DIR="/srv/together-backup"
DB_CONTAINER="together-db"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
MARIADB_BACKUP_FILE="backup_$TIMESTAMP.sql.gz"
PUBLIC_BACKUP_FILE="public_backup_$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"

# Variables in single quotes are expanded inside the container (from .env),
# so no sourcing of .env and no password on the host command line.
docker exec "$DB_CONTAINER" sh -c \
  'MYSQL_PWD="$MYSQL_PASSWORD" mysqldump -u"$MYSQL_USER" \
     --single-transaction --routines --triggers \
     --databases "$MYSQL_DATABASE"' |
  gzip >"$BACKUP_DIR/$MARIADB_BACKUP_FILE"

tar -czf "$BACKUP_DIR/$PUBLIC_BACKUP_FILE" -C "$PROJECT_DIR/uploads" .

echo "Backup completed:"
echo "  - MariaDB: $BACKUP_DIR/$MARIADB_BACKUP_FILE"
echo "  - Uploads: $BACKUP_DIR/$PUBLIC_BACKUP_FILE"

echo "Deleting old backups..."
find "$BACKUP_DIR" -type f -mtime +7 -delete

echo "Finished"

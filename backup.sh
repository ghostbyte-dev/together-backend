set -a
source /root/together-backend/.env
set +a


# Generate timestamp (format: YYYYMMDD_HHMMSS)
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

PROJECT_DIR="/root/together-backend"
# Define backup file name
MARIADB_BACKUP_FILE="backup_$TIMESTAMP.sql.gz"
PUBLIC_BACKUP_FILE="public_backup_$TIMESTAMP.tar.gz"

/usr/bin/docker exec together-backend-mariadb-1 sh -c "mysqldump \
  -u$MYSQL_USER \
  -p$MYSQL_PASSWORD \
  --databases $MYSQL_DATABASE \
  | gzip > /$MARIADB_BACKUP_FILE"

/usr/bin/docker cp together-backend-mariadb-1:/$MARIADB_BACKUP_FILE /root/together-backup/

/usr/bin/docker exec together-backend-mariadb-1 rm /$MARIADB_BACKUP_FILE

tar -czf /root/together-backup/$PUBLIC_BACKUP_FILE -C "$PROJECT_DIR/uploads" .

echo "Backup completed:"
echo "  - MongoDB: /root/together-backup/$MONGO_BACKUP_FILE"
echo "  - Public folder: /root/together-backup/$PUBLIC_BACKUP_FILE"

echo "Deleting old backups..."
find /root/together-backup -type f -mtime +7 -delete

echo "Finished"

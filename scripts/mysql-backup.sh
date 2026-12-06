#!/usr/bin/env bash
# Lists or downloads the encrypted MySQL backups (infrastructure/configs/mysql/backup.yaml).
# Decryption runs in a short-lived rclone pod in the mysql namespace that reads the key from the
# mysql-backup-spaces Secret, so nothing needs installing locally and the key never leaves the cluster.
#
#   ./scripts/mysql-backup.sh list                                   # name, size, date of every dump
#   ./scripts/mysql-backup.sh get mysql-<date>.sql.gz > dump.sql.gz  # download + decrypt one dump
#
# Restore (overwrites every schema in the dump; ask the owner first):
#   gzip -dc dump.sql.gz | MSYS_NO_PATHCONV=1 kubectl -n mysql exec -i mysql-0 -- sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot'
set -euo pipefail
export MSYS_NO_PATHCONV=1

cmd="${1:?usage: mysql-backup.sh list | get <file>}"
file="${2:-}"
[[ "$cmd" == list || ( "$cmd" == get && -n "$file" ) ]] || { echo "usage: mysql-backup.sh list | get <file>" >&2; exit 1; }

script='
export RCLONE_CONFIG_SPACES_TYPE=s3 RCLONE_CONFIG_SPACES_PROVIDER=DigitalOcean \
  RCLONE_CONFIG_SPACES_ENDPOINT=fra1.digitaloceanspaces.com \
  RCLONE_CONFIG_CRYPT_TYPE=crypt RCLONE_CONFIG_CRYPT_REMOTE=spaces:leeransetton-db-backups/mysql-encrypted \
  RCLONE_CONFIG_CRYPT_FILENAME_ENCRYPTION=off
export RCLONE_CONFIG_CRYPT_PASSWORD="$(rclone obscure "$BACKUP_ENCRYPTION_PASSWORD")"
export RCLONE_CONFIG_CRYPT_PASSWORD2="$(rclone obscure "$BACKUP_ENCRYPTION_SALT")"
if [ "$0" = list ]; then rclone lsl crypt:; else rclone cat "crypt:$1" | base64; fi
'

pod="mysql-backup-cli-$(date +%s)"
out="$(kubectl -n mysql run "$pod" --rm -i --quiet --restart=Never --image=rclone/rclone:1.76.0 \
  --override-type=strategic \
  --overrides="{\"spec\":{\"containers\":[{\"name\":\"$pod\",\"envFrom\":[{\"secretRef\":{\"name\":\"mysql-backup-spaces\"}}]}]}}" \
  --command -- sh -c "$script" "$cmd" "$file")"

if [[ "$cmd" == list ]]; then
  printf '%s\n' "$out"
else
  printf '%s\n' "$out" | base64 -d
fi

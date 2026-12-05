# Private Spaces bucket for the shared MySQL's daily dumps (infrastructure/configs/mysql/backup.yaml).
# Covered by the existing $5/month Spaces subscription (250 GiB across all buckets).
resource "digitalocean_spaces_bucket" "db_backups" {
  name   = "leeransetton-db-backups"
  region = var.region
  acl    = "private"

  # Dumps are a few MB each; keep 30 days of them.
  lifecycle_rule {
    id      = "expire-old-dumps"
    enabled = true
    expiration {
      days = 30
    }
  }
}

# Access key limited to that one bucket, used only by the backup CronJob.
resource "digitalocean_spaces_key" "db_backups" {
  name = "mysql-backup-writer"
  grant {
    bucket     = digitalocean_spaces_bucket.db_backups.name
    permission = "readwrite"
  }
}

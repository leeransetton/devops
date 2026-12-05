output "cluster_id" {
  value = digitalocean_kubernetes_cluster.main.id
}

output "kubeconfig_command" {
  description = "Run this to get a kubeconfig for kubectl."
  value       = "doctl kubernetes cluster kubeconfig save ${digitalocean_kubernetes_cluster.main.id}"
}

output "cloudflare_nameservers" {
  description = "Set these at the registrar (Squarespace) for each domain."
  value       = { for d, z in cloudflare_zone.this : d => z.name_servers }
}

output "cloudflare_ds_records" {
  description = "DS records to enter at the registrar (Squarespace) for DNSSEC."
  value = {
    for d, s in cloudflare_zone_dnssec.this : d => {
      key_tag     = s.key_tag
      algorithm   = s.algorithm
      digest_type = s.digest_type
      digest      = s.digest
      ds          = s.ds
    }
  }
}

output "db_backups_spaces_key" {
  description = "Access key for the MySQL backup bucket (goes into infrastructure/configs/mysql/backup.sops.yaml)."
  value = {
    access_key = digitalocean_spaces_key.db_backups.access_key
    secret_key = digitalocean_spaces_key.db_backups.secret_key
  }
  sensitive = true
}

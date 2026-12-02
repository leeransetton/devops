output "cluster_id" {
  value = digitalocean_kubernetes_cluster.main.id
}

output "kubeconfig_command" {
  description = "Run this to get a kubeconfig for kubectl."
  value       = "doctl kubernetes cluster kubeconfig save ${digitalocean_kubernetes_cluster.main.id}"
}

output "nameservers" {
  description = "Point each domain at these nameservers at your registrar."
  value       = ["ns1.digitalocean.com", "ns2.digitalocean.com", "ns3.digitalocean.com"]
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

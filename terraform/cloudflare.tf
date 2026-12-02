# Cloudflare hosts the public DNS for var.domains (the registrar, Squarespace, delegates to
# Cloudflare's nameservers; see output cloudflare_nameservers). The records come from
# local.hosts and local.records in dns.tf, so there is one list for every DNS provider.
# Records are DNS-only (proxied = false): traffic goes straight to the cluster's load balancer.

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

resource "cloudflare_zone" "this" {
  for_each = toset(var.domains)

  account = { id = var.cloudflare_account_id }
  name    = each.value
  type    = "full"
}

locals {
  cloudflare_records = merge(
    {
      for fqdn, r in local.host_records : "host/${fqdn}" => {
        zone     = r.zone
        type     = "A"
        name     = fqdn
        content  = r.target == "cluster" ? data.digitalocean_loadbalancer.ingress[0].ip : local.droplet_ip
        priority = null
        ttl      = 300
      }
    },
    {
      for id, r in local.records : id => {
        zone     = r.zone
        type     = r.type
        name     = r.name == "@" ? r.zone : "${r.name}.${r.zone}"
        content  = trimsuffix(r.value, ".") # Cloudflare stores hostnames without the trailing dot
        priority = try(r.priority, null)
        ttl      = 3600
      }
    },
  )
}

resource "cloudflare_dns_record" "this" {
  for_each = local.cloudflare_records

  zone_id  = cloudflare_zone.this[each.value.zone].id
  type     = each.value.type
  name     = each.value.name
  content  = each.value.content
  priority = each.value.priority
  ttl      = each.value.ttl
  proxied  = false
}

# DNSSEC signing. It only protects anything once the registrar (Squarespace) has the DS record
# from the cloudflare_ds_records output; removing this resource first requires removing that DS.
resource "cloudflare_zone_dnssec" "this" {
  for_each = cloudflare_zone.this

  zone_id = each.value.id
  status  = "active"
}

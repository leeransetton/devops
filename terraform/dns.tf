# Every DNS record in the Cloudflare zones (var.domains, see cloudflare.tf). OpenTofu owns the
# zones completely: a record that isn't listed here doesn't exist. The registrar (Squarespace)
# only delegates each domain to Cloudflare and holds its DNSSEC DS record.

locals {
  droplet_ip = "167.71.61.75" # the old droplet "main"; remove once nothing points at it

  # EDIT THIS to move a website: hostname => "cluster" (the load balancer) or "droplet".
  # zone => { record name ("@" = bare domain) => target }. TTL 300 so a move takes ~5 minutes.
  hosts = {
    "leeransetton.com" = {
      "@"         = "cluster" # apps/personal-site
      "www"       = "cluster" # apps/personal-site
      "taskirili" = "cluster" # apps/taskirili (API for the Android app)
      "financier" = "cluster" # apps/financier (personal finance app)
    }
    "sqloutputtojson.com" = {
      "@"   = "cluster" # apps/sqloutputtojson
      "www" = "cluster" # apps/sqloutputtojson
    }
    "gamadanak.com" = {
      "setton" = "cluster" # apps/secret-santa
    }
  }

  # Everything else: mail, verification, etc. Keys are stable ids; don't rename them.
  # MX/CNAME values end with a dot.
  records = {
    # Squarespace email forwarding for leeransetton.com (Squarespace runs it on Mailgun).
    "leeransetton.com/mx-a"  = { zone = "leeransetton.com", type = "MX", name = "@", value = "mxa.mailgun.org.", priority = 10 }
    "leeransetton.com/mx-b"  = { zone = "leeransetton.com", type = "MX", name = "@", value = "mxb.mailgun.org.", priority = 10 }
    "leeransetton.com/spf"   = { zone = "leeransetton.com", type = "TXT", name = "@", value = "v=spf1 include:mailgun.org ~all" }
    "leeransetton.com/dkim"  = { zone = "leeransetton.com", type = "TXT", name = "krs._domainkey", value = "k=rsa; p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDMxGrKXeWLUrUfCRNH4lZJml/snyTvkIID7LUFjpmR162fwPgKqyheNWO9m8Cl3ImbWsiYy3Hbt3s66ezALU3II6QgjgVeESxdPz8l2qYFXYZhs3KtfM6lrUKDy+2Raz6PYU/FHSQEgUPHhzLB2kmu0adbNfjiREP5Jt3ZlVT3KwIDAQAB" }
    "leeransetton.com/gsite" = { zone = "leeransetton.com", type = "CNAME", name = "4yb3syozt66x", value = "gv-qrqttncsxyvbyq.dv.googlehosted.com." } # Google site verification

    # gamadanak.com sends no mail: these tell receivers to reject anything claiming to be from it.
    "gamadanak.com/spf"   = { zone = "gamadanak.com", type = "TXT", name = "@", value = "v=spf1 -all" }
    "gamadanak.com/dmarc" = { zone = "gamadanak.com", type = "TXT", name = "_dmarc", value = "v=DMARC1; p=reject; sp=reject; adkim=s; aspf=s" }
    "gamadanak.com/dkim"  = { zone = "gamadanak.com", type = "TXT", name = "_domainkey", value = "v=DKIM1; p=" }
  }
}

locals {
  host_records = merge([
    for zone, names in local.hosts : {
      for n, target in names : "${n == "@" ? "" : "${n}."}${zone}" => { zone = zone, name = n, target = target }
    }
  ]...)
  any_cluster = anytrue([for r in local.host_records : r.target == "cluster"])
}

# The load balancer is created by Traefik (Service annotation do-loadbalancer-name = var.name),
# so it's read here rather than managed.
data "digitalocean_loadbalancer" "ingress" {
  count = local.any_cluster ? 1 : 0
  name  = var.name
}


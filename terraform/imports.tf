# Records that existed before OpenTofu managed them. Import blocks are no-ops once the
# resource is in state; keep them until the next cleanup.
import {
  for_each = toset(["leeransetton.com", "sqloutputtojson.com", "gamadanak.com"])
  to       = digitalocean_domain.this[each.value]
  id       = each.value
}

# A records that were created by hand for the droplet.
import {
  to = digitalocean_record.host["sqloutputtojson.com"]
  id = "sqloutputtojson.com,60230807"
}

import {
  to = digitalocean_record.host["www.sqloutputtojson.com"]
  id = "sqloutputtojson.com,60231007"
}

import {
  to = digitalocean_record.host["setton.gamadanak.com"]
  id = "gamadanak.com,1834404914"
}

# digitalocean_record.cluster was renamed to digitalocean_record.host.
moved {
  from = digitalocean_record.cluster["leeransetton.com"]
  to   = digitalocean_record.host["leeransetton.com"]
}

moved {
  from = digitalocean_record.cluster["www.leeransetton.com"]
  to   = digitalocean_record.host["www.leeransetton.com"]
}

# These DNS zones already existed in DigitalOcean before OpenTofu managed them.
# Safe to delete this file after the first successful apply.
import {
  for_each = toset(["leeransetton.com", "sqloutputtojson.com", "gamadanak.com"])
  to       = digitalocean_domain.this[each.value]
  id       = each.value
}

# leeransetton.com records that pointed at the droplet; taken over in place for personal-site.
import {
  to = digitalocean_record.cluster["leeransetton.com"]
  id = "leeransetton.com,25335848"
}

import {
  to = digitalocean_record.cluster["www.leeransetton.com"]
  id = "leeransetton.com,27384357"
}

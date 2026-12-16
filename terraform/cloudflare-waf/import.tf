data "cloudflare_rulesets" "zone" {
  zone_id = var.cloudflare_zone_id
}

locals {
  existing_rate_limit_ruleset_ids = [
    for r in data.cloudflare_rulesets.zone.rulesets : r.id
    if r.kind == "zone" && r.phase == "http_ratelimit"
  ]
}

import {
  for_each = toset(local.existing_rate_limit_ruleset_ids)
  to       = cloudflare_ruleset.rate_limit
  id       = "zones/${var.cloudflare_zone_id}/${each.value}"
}

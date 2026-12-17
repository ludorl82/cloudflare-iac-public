# Import ids are zone_id/record_id; record ids only exist via the API
# (scripts/gen-dns-imports.sh regenerates this shape).

import {
  to = cloudflare_dns_record.aws_a
  id = "0000000000000000000000000000005b/00000000000000000000000000000004"
}

import {
  to = cloudflare_dns_record.aws_aaaa
  id = "0000000000000000000000000000005b/0000000000000000000000000000005c"
}

import {
  to = cloudflare_dns_record.tunnel["cronicle"]
  id = "0000000000000000000000000000005b/0000000000000000000000000000000a"
}

import {
  to = cloudflare_dns_record.tunnel["eveil"]
  id = "0000000000000000000000000000005b/00000000000000000000000000000082"
}

import {
  to = cloudflare_dns_record.tunnel["frigate"]
  id = "0000000000000000000000000000005b/00000000000000000000000000000081"
}

import {
  to = cloudflare_dns_record.tunnel["grafana"]
  id = "0000000000000000000000000000005b/0000000000000000000000000000001e"
}

import {
  to = cloudflare_dns_record.tunnel["kuma"]
  id = "0000000000000000000000000000005b/00000000000000000000000000000017"
}

import {
  to = cloudflare_dns_record.tunnel["ntfy"]
  id = "0000000000000000000000000000005b/00000000000000000000000000000025"
}

import {
  to = cloudflare_dns_record.tunnel["router"]
  id = "0000000000000000000000000000005b/0000000000000000000000000000003e"
}

import {
  to = cloudflare_dns_record.tunnel["plex"]
  id = "0000000000000000000000000000005b/00000000000000000000000000000048"
}

import {
  to = cloudflare_dns_record.tunnel["unifi"]
  id = "0000000000000000000000000000005b/00000000000000000000000000000059"
}


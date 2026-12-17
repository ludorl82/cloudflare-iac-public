# tools.example — zone créée à la main dans Cloudflare (2026-11-12) puis IMPORTÉE ici, sans la recréer.
# Aucun enregistrement DNS à la main : tu.tools.example, tools.example et www.tools.example sont créés par les
# domaines personnalisés du Worker (workers-site-exemple.tf). Serveurs de noms (à mettre chez Porkbun) :
# adel.ns.cloudflare.com et matt.ns.cloudflare.com.
#
# Search Console (propriété de domaine, 2026-11-13) : preuve de propriété, TXT à l'apex.
# Posé ici et non par la validation automatique de Google, qui écrirait dans le DNS hors du code.

import {
  to = cloudflare_zone.tools_example
  id = "0000000000000000000000000000006e"
}

resource "cloudflare_zone" "tools_example" {
  account = { id = var.account_id }
  name    = "tools.example"
  type    = "full"
}

resource "cloudflare_dns_record" "tools_example_txt_google_site_verification" {
  content = "\"google-site-verification=EXAMPLEVERIFY\""
  name    = "tools.example"
  proxied = false
  ttl     = 3600
  type    = "TXT"
  zone_id = cloudflare_zone.tools_example.id
}

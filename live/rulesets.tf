# Phase 4: the four custom (kind=zone) rulesets, adopted as-is — including
# the family.example WebDAV protections built after the 2026-07-09 lockout
# incident (rate limit + geo restriction + the kill-switch rule, preserved in
# whatever enabled/disabled state it was imported in). Cloudflare-managed WAF
# rulesets are not imported. Historically these were edited via dashboard
# because API edits were painful; now that the exact live rules are code,
# prefer editing here — the 0-change import proves the representation is
# faithful.

resource "cloudflare_ruleset" "family_example_ratelimit" {
  description = ""
  kind        = "zone"
  name        = "default"
  phase       = "http_ratelimit"
  rules = [
    {
      action = "block"
      action_parameters = {
      }
      description = "kp-webdav-ratelimit"
      enabled     = true
      expression  = "(http.host eq \"vault.family.example\")"
      ratelimit = {
        characteristics     = ["ip.src", "cf.colo.id"]
        mitigation_timeout  = 10
        period              = 10
        requests_per_period = 20
        requests_to_origin  = false
      }
      ref = "00000000000000000000000000000028"
    },
  ]
  zone_id = "0000000000000000000000000000004e"
}

# articles.labodeludo.dev is open to anyone, and each search embeds the
# question on bob's GPU. A Claude connector is dialled from Anthropic's cloud,
# so every public user of it shares a few source IPs: this caps the GPU work
# they cause together, not one person. A search is one or two requests;
# 30 per 10 s still leaves room for several at once. The lab's own
# connectors use articles.pub.example.com, which this rule does not touch.
resource "cloudflare_ruleset" "labodeludo_dev_ratelimit" {
  kind    = "zone"
  name    = "default"
  phase   = "http_ratelimit"
  zone_id = "00000000000000000000000000000068"
  rules = [
    {
      action      = "block"
      description = "articles-mcp public address"
      enabled     = true
      expression  = "(http.host eq \"articles.labodeludo.dev\")"
      ratelimit = {
        characteristics     = ["ip.src", "cf.colo.id"]
        mitigation_timeout  = 10
        period              = 10
        requests_per_period = 30
        requests_to_origin  = false
      }
    },
  ]
}

resource "cloudflare_ruleset" "labodeludo_dev_firewall" {
  description = ""
  kind        = "zone"
  name        = "default"
  phase       = "http_request_firewall_custom"
  rules = [
    {
      action = "block"
      action_parameters = {
      }
      description = "block spammers and threats"
      enabled     = true
      expression  = "(cf.threat_score ge 10)"
      ref         = "0000000000000000000000000000003f"
    },
    {
      action = "managed_challenge"
      action_parameters = {
      }
      description = "Auto challenge whitelist ips"
      enabled     = true
      expression  = "(ip.src in $whitelist and http.request.uri.path in {\"/wp-admin\" \"/wp-login.php\" \"/api\"})"
      ref         = "0000000000000000000000000000004c"
    },
    {
      action = "js_challenge"
      action_parameters = {
      }
      description = "Interactive challenge otherwise"
      enabled     = true
      expression  = "(http.request.uri.path in {\"/wp-admin\" \"/api\" \"/wp-login.php\"})"
      ref         = "00000000000000000000000000000067"
    },
  ]
  zone_id = "00000000000000000000000000000068"
}

resource "cloudflare_ruleset" "pub_example_com_firewall" {
  description = ""
  kind        = "zone"
  name        = "default"
  phase       = "http_request_firewall_custom"
  rules = [
    {
      action = "block"
      action_parameters = {
      }
      description = "Geo-restrict plex.pub.example.com and ntfy.pub.example.com to Canada only"
      enabled     = true
      # Exception: Forward Email (outside Canada) POSTs webhooks to ntfy topics
      # named bga-<random>. The prefix is public, the random suffix is the secret
      # (kept in KeePass, never here). POST only: reading a topic stays CA-only.
      # Second exception: the lyn Worker (lyn.cx) publishes its abuse alerts with a
      # JSON POST to the server root "/". Its requests leave from whichever Cloudflare
      # colo served the visitor, so they are not reliably "CA". Auth (deny-all + a
      # write-only token on lyn-cx) still applies; only the country check is skipped.
      expression = "(http.host eq \"plex.pub.example.com\" or http.host eq \"ntfy.pub.example.com\") and ip.src.country ne \"CA\" and not (http.host eq \"ntfy.pub.example.com\" and http.request.method eq \"POST\" and starts_with(http.request.uri.path, \"/bga-\")) and not (http.host eq \"ntfy.pub.example.com\" and http.request.method eq \"POST\" and http.request.uri.path eq \"/\")"
      ref        = "00000000000000000000000000000084"
    },
    # ollama.pub.example.com fronts a raw Ollama server on bob, and that API is not
    # read-only — /api/pull, /api/create and /api/delete all live there. Access
    # gates the host, but this blocks everything except the method+paths the
    # Workers use, so a leaked service token buys an attacker inference and
    # nothing else. Two independent gates on purpose: Access is the
    # authentication, this is the authorization.
    #
    # The OpenAI routes /v1/chat/completions and /v1/embeddings ONLY since
    # 2026-12-10: bob runs llama-server now (nixos-iac#393), which speaks only
    # /v1, and the embeddings go to bge-m3 on vega. Ollama's /api/chat and
    # /api/embed, kept open for the transition, are closed again (nothing
    # behind this name answers them any more).
    {
      action = "block"
      action_parameters = {
      }
      description = "ollama.pub.example.com: allow only POST /v1/chat/completions, /v1/embeddings"
      enabled     = true
      expression  = "http.host eq \"ollama.pub.example.com\" and not (http.request.method eq \"POST\" and (http.request.uri.path eq \"/v1/chat/completions\" or http.request.uri.path eq \"/v1/embeddings\"))"
    },
  ]
  zone_id = "0000000000000000000000000000005b"
}

resource "cloudflare_ruleset" "family_example_firewall" {
  description = ""
  kind        = "zone"
  name        = "default"
  phase       = "http_request_firewall_custom"
  rules = [
    {
      action = "block"
      action_parameters = {
      }
      description = "block spammers and threats"
      enabled     = true
      expression  = "(cf.threat_score ge 10)"
      ref         = "00000000000000000000000000000049"
    },
    {
      action = "block"
      action_parameters = {
      }
      description = "Zone lockdown [Template]"
      enabled     = true
      expression  = "(not ip.src in $whitelist and http.request.uri.path in {\"/api\" \"/auth\"})"
      ref         = "00000000000000000000000000000051"
    },
    {
      action = "block"
      action_parameters = {
      }
      description = "geo-block vault.family.example to Canada only"
      enabled     = true
      expression  = "(http.host eq \"vault.family.example\" and ip.src.country ne \"CA\")"
      ref         = "0000000000000000000000000000003b"
    },
  ]
  zone_id = "0000000000000000000000000000004e"
}

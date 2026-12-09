# HAProxy

Deploy HAProxy with full config management, TLS termination, security headers,
CORS, rate limiting, and compression. Generic backend/route system — not tied
to any specific backend technology.

Depends on `haproxy_base` (user, dirs, error pages, systemd service).

## Safe by default

Defaults are tuned for production-grade public exposure:

- **TLS posture targets SSL Labs A+ / Mozilla "Modern intermediate":**
  TLS 1.2+1.3 only, ECDHE-only AEAD cipher list with `@SECLEVEL=2` (no DHE,
  no CBC, no SHA-1 in handshake or MAC), session tickets disabled,
  TLS_FALLBACK_SCSV honoured, OCSP stapling on by default.
- **Dual-stack bind by default:** the frontend listens on every IPv4 and
  every IPv6 address on the host. Override `haproxy_bind_addresses` to
  pin to specific NICs or disable a family.
- **Security headers default-on:** HSTS (2-year max-age, includeSubDomains,
  preload), CSP, COEP/COOP/CORP, X-Frame-Options, Referrer-Policy,
  Permissions-Policy. These apply to *every* response — backend, redirect,
  errorfile, and inline-responder — via `http-after-response`.
- **Rate limiting default-on** with conservative per-IP burst limits.
- **No credentials in the request log:** the `req_hdrs` header dump in the
  access log replaces the values of `Authorization`, `Proxy-Authorization`,
  `Cookie`, `Set-Cookie` and `X-Api-Key` with `[redacted]` (names are kept;
  the list is `haproxy_log_redact_headers`).
- **TLS handshakes are bounded** (`haproxy_timeout_client_hs`, 10s): a peer
  that opens a connection and never completes the handshake cannot hold a
  connection slot for the whole client timeout.

Loosening any of these is the caller's explicit decision via overrides.

## Connection limits

`haproxy_maxconn` is the process-wide ceiling. When it is reached HAProxy
pauses **every** listener until a slot frees, so an upstream that holds idle
connections open (any CDN reusing origin connections) can turn a short
request burst into an outage that lasts `haproxy_timeout_http_keep_alive`.
Size it for held connections, not request rate: budget roughly
`2 x haproxy_bufsize + 50 kB` per connection, and keep
`2 x haproxy_maxconn` under the service's `LimitNOFILE`.

`haproxy_frontend_maxconn` (default `0` = global) caps `frontend web` alone.
Set it below the global value so a flood on the public frontend queues in its
own listen backlog while the stats/metrics frontend and any TCP passthrough
sections keep accepting:

```yaml
        haproxy_maxconn: 20000
        haproxy_frontend_maxconn: 18000
```

> **HAProxy version:** OCSP stapling is enabled via the global
> `ocsp-update.mode on` directive, which requires HAProxy >= 3.0. Set
> `haproxy_ocsp_stapling_enabled: false` to use this role on older HAProxy.

## Install

### requirements.yml

```yaml
collections:
  - name: meysam81.general
    version: 1.11.0
```

## Usage

### Minimal (single backend)

```yaml
---
- name: Playbook
  gather_facts: true
  become: true
  hosts: all
  roles:
    - name: meysam81.general.haproxy
      vars:
        haproxy_backends:
          - name: app
            servers:
              - { name: sv0, address: "127.0.0.1", port: 3000 }
        haproxy_routes:
          - match: { host: "app.example.com" }
            backend: app
```

### Multi-backend with path routing

```yaml
        haproxy_backends:
          - name: frontend
            servers:
              - { name: sv0, address: "10.0.0.1", port: 3000 }
          - name: api
            servers:
              - { name: sv0, address: "10.0.0.2", port: 8080 }
              - { name: sv1, address: "10.0.0.3", port: 8080 }
            balance: roundrobin
            health_check: "GET /health"
        haproxy_routes:
          - match: { host: "app.example.com" }
            backend: frontend
          - match: { host: "api.example.com" }
            backend: api
```

### TCP passthrough (e.g. K8s API server)

```yaml
        haproxy_listen_sections:
          - name: apiserver
            bind: ":6443"
            mode: tcp
            servers:
              - { name: k8s, address: "127.0.0.1", port: 6443 }
            rate_limit:
              conn_rate: 10
              conn_cur: 5
```

### Feature flags

All horizontal features (security headers, rate limiting, cache control) are
enabled by default. Cloudflare enforcement is opt-in:

```yaml
        haproxy_cloudflare_enabled: false      # default
        haproxy_rate_limiting_enabled: true     # default
        haproxy_security_headers_enabled: true  # default
        haproxy_cache_control_enabled: true     # default
```

The asset `Cache-Control` values (`haproxy_cache_control_hashed`,
`haproxy_cache_control_static`) are set only on the statuses in
`haproxy_cache_control_statuses` (200, 206, 304). Any other status on an asset
path gets `haproxy_cache_control_uncacheable` (`no-store`), so a login redirect
or a 404 for a `.js` file is never stored by a CDN or a browser.

### Query strings in the access log

The HTTP log line carries the request URI, query string included. Set
`haproxy_log_redact_query: true` (default `false`, log lines unchanged) to log
the method, path and version instead, each quoted: `%{+Q}HM %{+Q}HPO %{+Q}HV`
replaces the stock `%{+Q}r`. All other fields, the `req_hdrs` dump and the WAF
fields stay as they are. Headers that repeat the URL, such as `Referer`, still
appear in `req_hdrs`. `%HPO` needs HAProxy 2.6 or newer; the role already
needs 3.0 or newer for OCSP stapling.

### Redacted request headers in the access log

The `req_hdrs` dump replaces the value of each header named in
`haproxy_log_redact_headers` with `[redacted]`; names stay, matching is
case-insensitive. The default is `Authorization`, `Proxy-Authorization`,
`Cookie`, `Set-Cookie` and `X-Api-Key`, and the rendered config is unchanged
for it. Setting the variable replaces the list, so repeat the defaults you
want to keep and add the extra names, for example `If-None-Match` when entity
tags are derived from private identifiers:

```yaml
haproxy_log_redact_headers:
  - Authorization
  - Proxy-Authorization
  - Cookie
  - Set-Cookie
  - X-Api-Key
  - If-None-Match
```

Names are placed unescaped in a regular expression, so the role fails before
rendering unless the list is non-empty and every name matches
`^[A-Za-z0-9-]+$`.

### Stats

The stats/Prometheus frontend (`/metrics`, `/stats`) binds loopback only by
default. Set `haproxy_stats_bind_address` to a private-NIC address to let an
external scraper reach it:

```yaml
        haproxy_stats_bind_address: "192.0.2.10"  # private NIC, not loopback
        haproxy_stats_auth_user: "prometheus"
        haproxy_stats_auth_password: "{{ lookup('env', 'HAPROXY_STATS_PASSWORD') }}"
```

`stats auth` only protects `/stats` (the HAProxy stats page), and only when
`haproxy_stats_auth_password` is set — `/metrics` (the Prometheus exporter) is
**always unauthenticated**, regardless of that setting. A non-loopback
`haproxy_stats_bind_address` must therefore be a private NIC address
protected by a firewall, never a public one. Setting
`haproxy_stats_auth_user`/`haproxy_stats_auth_password` is recommended
whenever you bind off loopback, to keep `/stats` from being wide open too.
`haproxy.cfg` itself is written mode `0644`, so `haproxy_stats_auth_password`
is readable by any local user on the host and shows up in `--diff` output —
it is not a substitute for network-level protection. Prefer the
firewall + private-NIC posture above over relying on `stats auth` alone.

### Escape hatches

Inject raw HAProxy config lines into specific sections:

```yaml
        haproxy_global_extra:
          - "ssl-dh-param-file /etc/haproxy/dhparam.pem"
        haproxy_frontend_extra_acls:
          - "acl is_websocket hdr(Upgrade) -i websocket"
        haproxy_frontend_extra_rules:
          - "use_backend ws if is_websocket"
```

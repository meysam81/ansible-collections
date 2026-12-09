<h1 align="center">meysam81.general</h1>

<p align="center">
  <strong>The Ansible roles I run my own servers with: HAProxy and TLS, mail, WireGuard and proxies, monitoring agents, encrypted disks. Published because they run real machines, not because they cover every case.</strong>
</p>

<p align="center">
  <a href="https://github.com/meysam81/ansible-collections/actions/workflows/ci.yml"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/meysam81/ansible-collections/ci.yml?branch=main&label=CI&logo=githubactions&logoColor=white&style=flat-square"></a>
  <a href="https://github.com/meysam81/ansible-collections/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/meysam81/ansible-collections?label=release&logo=github&style=flat-square"></a>
  <a href="LICENSE"><img alt="License" src="https://img.shields.io/github/license/meysam81/ansible-collections?style=flat-square"></a>
  <a href="https://developer.mend.io/github/meysam81/ansible-collections"><img alt="Renovate" src="https://img.shields.io/badge/renovate-enabled-1f8b4c?logo=renovatebot&logoColor=white&style=flat-square"></a>
  <br>
  <a href="https://galaxy.ansible.com/ui/repo/published/meysam81/general/"><img alt="Ansible Galaxy: meysam81.general" src="https://img.shields.io/badge/galaxy-meysam81.general-660198?logo=ansible&logoColor=white&style=flat-square"></a>
  <a href="meta/runtime.yml"><img alt="ansible-core 2.17 or newer" src="https://img.shields.io/badge/ansible--core-%3E%3D2.17-1A1918?logo=ansible&logoColor=white&style=flat-square"></a>
</p>

Setting up the same things on every server (a reverse proxy with TLS, a mail host, a VPN exit node,
metrics and log agents, disk encryption that unlocks itself at boot) means a lot of copy-pasted
tasks. This collection is those tasks as one role per job, each with its own variables and its own
README. The roles are written for Debian and Ubuntu hosts (apt and systemd) and are what the owner
runs on their own infrastructure, so expect them to fit that use first.

## Install and use

```sh
ansible-galaxy collection install meysam81.general
```

Or pin it in `requirements.yml` and run `ansible-galaxy collection install -r requirements.yml`:

```yaml
collections:
  - name: meysam81.general
    version: "<version>"
```

Then call a role by its fully qualified name. This one sets a kernel parameter:

```yaml
- name: Tune the kernel
  hosts: all
  become: true
  roles:
    - name: meysam81.general.sysctl
      vars:
        sysctl_params:
          net.core.somaxconn: 65535
```

Every variable a role reads is documented in its own README and set in its `defaults/main.yml`.
A few roles depend on another one from this collection (listed in their `meta/main.yml`);
Ansible pulls that one in.

## Roles

Each name links to the role's directory, where its README lists the variables.

### Edge, TLS and certificates

| Role                                                          | What it does                                                                                         |
| ------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| [`haproxy`](roles/haproxy/)                                   | Builds HAProxy from the upstream source tarball and sets up its user, directories and systemd unit.  |
| [`haproxy_config`](roles/haproxy_config/)                     | Writes the HAProxy config: TLS termination, security headers, CORS, rate limiting, backends, routes. |
| [`haproxy_tls_certificate`](roles/haproxy_tls_certificate/)   | Gets and renews Let's Encrypt certificates with lego (Cloudflare DNS-01) and joins them for HAProxy. |
| [`cloudflare_ips`](roles/cloudflare_ips/)                     | Fetches Cloudflare's IP ranges into a file for HAProxy `src` ACLs.                                   |
| [`coraza`](roles/coraza/)                                     | Builds the coraza-spoa WAF for HAProxy from source, with the OWASP Core Rule Set.                    |
| [`crowdsec_haproxy_bouncer`](roles/crowdsec_haproxy_bouncer/) | Installs the CrowdSec bouncer for HAProxy (Lua, SPOE). It does not edit `haproxy.cfg` for you.       |
| [`lego`](roles/lego/)                                         | Installs the lego ACME client from GitHub releases.                                                  |
| [`lego_certificate`](roles/lego_certificate/)                 | Issues and renews certificates with lego and Cloudflare DNS-01, then runs the reload hooks you list. |
| [`dane_publish`](roles/dane_publish/)                         | Publishes DANE TLSA records to Cloudflare from a certificate file, to hook into lego renewals.       |

### Mail

| Role                                          | What it does                                                                          |
| --------------------------------------------- | ------------------------------------------------------------------------------------- |
| [`postfix`](roles/postfix/)                   | Installs Postfix, set up by default as an inbound-only MX (no submission, no relay).  |
| [`postfix_exporter`](roles/postfix_exporter/) | Installs the Prometheus exporter for Postfix from GitHub releases, checksum verified. |
| [`dovecot`](roles/dovecot/)                   | Installs Dovecot 2.4 with virtual users, Maildir, IMAP and LMTP for Postfix.          |

### Network, proxies and DNS

| Role                                            | What it does                                                                                                      |
| ----------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| [`wireguard`](roles/wireguard/)                 | Sets up a WireGuard tunnel as a NAT exit node (server) or as a host that routes through one (client).             |
| [`egress_firewall`](roles/egress_firewall/)     | iptables chains so tunnel traffic can only leave through the Squid or SOCKS5 proxies.                             |
| [`inbound_routing`](roles/inbound_routing/)     | Policy routing so replies to inbound connections leave by the public interface on a full-tunnel VPN host.         |
| [`proxy_client`](roles/proxy_client/)           | Points shells, systemd services and APT at forward proxies, using drop-in files.                                  |
| [`squid`](roles/squid/)                         | Installs Squid as a forward proxy with blocklists, JSON access logs and optional CrowdSec checks.                 |
| [`dante`](roles/dante/)                         | Installs the Dante SOCKS5 proxy with a destination port allowlist and source ACLs.                                |
| [`microsocks`](roles/microsocks/)               | Builds and runs microsocks, a small SOCKS5 proxy, for hosts where Dante is not packaged.                          |
| [`blocklist_updater`](roles/blocklist_updater/) | A systemd timer that downloads threat-intelligence blocklists (URLhaus, Spamhaus DROP and more) into a directory. |
| [`dnsproxy`](roles/dnsproxy/)                   | Installs AdGuard dnsproxy as a local encrypted (DoH, DoT, DoQ) DNS forwarder.                                     |
| [`unbound`](roles/unbound/)                     | Installs unbound as a fully recursive local resolver with DNSSEC validation and a Prometheus exporter.            |
| [`ufw`](roles/ufw/)                             | Manages UFW from variables: default policies, a rule list, enable.                                                |

### Host security and upkeep

| Role                                                | What it does                                                                                                                       |
| --------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| [`crowdsec_agent`](roles/crowdsec_agent/)           | Installs the CrowdSec Security Engine with the acquisition sources and collections you choose.                                     |
| [`ssh_ca_trust`](roles/ssh_ca_trust/)               | Lets users log in with OpenSSH certificates from your CA, keeps break-glass keys, and rolls back an sshd change that breaks login. |
| [`sysctl`](roles/sysctl/)                           | Writes kernel parameters to a drop-in file in `/etc/sysctl.d/`.                                                                    |
| [`needrestart`](roles/needrestart/)                 | Restarts services still using a replaced library after every apt or dpkg run.                                                      |
| [`unattended_upgrades`](roles/unattended_upgrades/) | Automatic upgrades: security updates at once, other updates from an APT snapshot of a set age, reboot only when required.          |
| [`tang_server`](roles/tang_server/)                 | Runs a Tang server for network-bound disk encryption, with key restore, rotation and connection limits.                            |
| [`nbde_client`](roles/nbde_client/)                 | Binds a LUKS2 device to Tang servers with Clevis so it unlocks at boot, checked against pinned key thumbprints.                    |
| [`nbde_hcloud_convert`](roles/nbde_hcloud_convert/) | Converts a running Hetzner Cloud server to a LUKS2 root bound to Tang, in place, through rescue mode.                              |

### Monitoring

| Role                                                    | What it does                                                                                    |
| ------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| [`alloy`](roles/alloy/)                                 | Installs Grafana Alloy from Grafana's APT repository and manages its config and secrets.        |
| [`node_exporter`](roles/node_exporter/)                 | Installs node_exporter from GitHub releases, checksum verified.                                 |
| [`node_textfile_metrics`](roles/node_textfile_metrics/) | Exposes pending reboots, pending apt upgrades and held packages as textfile metrics on a timer. |
| [`promtail`](roles/promtail/)                           | Installs the Promtail log agent from GitHub releases.                                           |
| [`pushgateway`](roles/pushgateway/)                     | Installs the Prometheus Pushgateway from GitHub releases, checksum verified.                    |
| [`vmagent`](roles/vmagent/)                             | Installs vmagent from GitHub releases to scrape targets and remote-write to VictoriaMetrics.    |

### Services and tooling

| Role                                                    | What it does                                                                                                             |
| ------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| [`k3s`](roles/k3s/)                                     | Installs K3s from GitHub releases.                                                                                       |
| [`k8s_oidc_github_pages`](roles/k8s_oidc_github_pages/) | Publishes a cluster's OIDC discovery document and JWKS to GitHub Pages, so pods can federate with outside providers.     |
| [`kratos`](roles/kratos/)                               | Installs Ory Kratos from GitHub releases and runs it under systemd.                                                      |
| [`oathkeeper`](roles/oathkeeper/)                       | Installs Ory Oathkeeper from GitHub releases and runs it under systemd.                                                  |
| [`redis`](roles/redis/)                                 | Installs Redis from the distro package: loopback only, password required, AOF persistence, no eviction.                  |
| [`restic_backup`](roles/restic_backup/)                 | Encrypted restic backups on a systemd timer, with retention and integrity checks; S3-compatible, local and SFTP targets. |
| [`supervisor`](roles/supervisor/)                       | Installs supervisord and renders its program blocks from a list you pass.                                                |
| [`zot`](roles/zot/)                                     | Installs the zot OCI registry from GitHub releases under a sandboxed systemd unit.                                       |
| [`golang`](roles/golang/)                               | Installs Go from go.dev/dl.                                                                                              |
| [`vm_identity_gcp`](roles/vm_identity_gcp/)             | A systemd timer that saves a GCP VM identity token to a file, for OpenID Connect logins.                                 |

The collection also ships one module, `meysam81.general.unattended_upgrades_sources`, which sets
the APT snapshot option on matching suites in a sources file. The `unattended_upgrades` role uses
it; `ansible-doc meysam81.general.unattended_upgrades_sources` shows its options.

## Before you run one

These roles change real systems: firewalls, SSH and disk encryption among them. Read a role's
defaults and README first, try it on a throwaway machine, and keep console access when you touch
network or SSH settings. Nothing in the collection knows your hosts, so every address, hostname and
credential is a variable you supply.

## Contributing and security

Bug reports and fixes are welcome: [CONTRIBUTING.md](CONTRIBUTING.md) covers the layout, the test
setup and how releases happen. Please report vulnerabilities privately, as
[SECURITY.md](SECURITY.md) describes.

## License

[Apache-2.0](LICENSE).

---

If a role saved you an afternoon, a [star](https://github.com/meysam81/ansible-collections) helps
other people find it.

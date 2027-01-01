# unattended_upgrades

Automatic package upgrades with
[unattended-upgrades](https://github.com/mvo5/unattended-upgrades): security
updates install as soon as they are released, regular updates install from an
[APT archive snapshot](https://snapshot.ubuntu.com/) a fixed number of days
old, and reboots happen only when required, optionally inside a recurring
window.

## What this role does

- Installs `unattended-upgrades` and writes the whole `APT::Periodic` and
  `Unattended-Upgrade` configuration to
  `/etc/apt/apt.conf.d/52unattended-upgrades-local`. The vendor
  `50unattended-upgrades` stays untouched (no dpkg conffile prompts); `#clear`
  lines drop its values, so the effective configuration is exactly this file.
- **Delayed regular updates** (`unattended_upgrades_delay_days`, default 14):
  - `/usr/local/sbin/apt-delay-snapshot` writes
    `APT::Snapshot "<today − N days>T000000Z"` to
    `/etc/apt/apt.conf.d/99delay-snapshot`, run before every `apt-daily`
    update through a `apt-daily.service.d/50-delay-snapshot.conf` drop-in.
  - Security sources are marked `Snapshot: no` (deb822) or `[snapshot=no]`
    (one-line) in place, so security updates always install live. Mirrors and
    everything else in the sources files are left untouched.
  - The role pins the snapshot and fetches its package lists before it returns,
    so later roles in the play can install packages. It flushes handlers for
    this, which also runs any handler an earlier role has pending.
  - The `-updates` origins are allowed only while the delay is active, so
    regular updates are either at least N days old or not installed at all.
  - Debian's `-updates` and `-backports` Release files expire after 7 days,
    so a snapshot looks expired: the same file extends
    `Acquire::Min-ValidTime` for the `Debian` and `Debian Backports` labels by
    the delay plus two days. The live `Debian-Security` label keeps its full
    freshness check.
- **Reboot window** (opt-in, `unattended_upgrades_reboot_window_enabled`): a
  `reboot-if-required.timer` waits for a running `apt-daily-upgrade` (a
  oneshot unit, so `activating` counts as running), then reboots only when
  `/run/reboot-required` exists or the trigger succeeds, and gives up when the
  window closes. Every run records its [outcome](#window-outcome). The service
  refuses manual starts, so a stray `systemctl start` cannot reboot the host
  outside the window; a missed window does not fire at boot.
  - `unattended_upgrades_reboot_window_condition`: a shell command that must
    succeed first (a peer still serving, no backup running), retried every
    minute until the window closes.
  - `unattended_upgrades_reboot_window_trigger`: a shell command whose success
    requires a reboot even without `/run/reboot-required`, e.g. a service
    still running a replaced library (see Usage). Asked once the wait ends,
    so an upgrade that ran inside the window counts.
    Exit 0 requires a reboot, exit 1 does not, and any other exit (not found,
    not executable, a signal) is an error: the run records `skipped`, does
    not reboot and fails the unit. Make a failing check exit 2, or a
    pipeline will report grep's status instead.
  - `unattended_upgrades_reboot_window_kexec`: reboot through `kexec` into the
    default kernel symlink (`/boot/vmlinuz` on Ubuntu, `/vmlinuz` on Debian)
    with the running command line, skipping firmware and boot loader; any
    failure falls back to a normal reboot. `kexec-tools` is installed with
    `load_kexec` off, so ordinary reboots stay firmware reboots.
- **Faster checks** (opt-in, `unattended_upgrades_timer_on_calendar`, e.g.
  `hourly`): drop-ins replace the schedule of `apt-daily.timer` and
  `apt-daily-upgrade.timer`, so a security fix installs within the period
  instead of up to a day later. `APT::Periodic` intervals then default to
  `always`, since `apt.systemd.daily` skips runs younger than its interval.
- Ensures `apt-daily.timer` and `apt-daily-upgrade.timer` are enabled.
- **Runs `apt-daily` and `apt-daily-upgrade` before it returns**: overdue
  timers, as on a fresh host, start the unattended upgrade at a random moment
  after boot, and it holds the dpkg lock for minutes, longer than a later apt
  task waits. So every apply starts both services itself (joining a run a timer
  already started) and waits up to `unattended_upgrades_apt_daily_wait_sec`
  (default 30 minutes), failing when they take longer. It applies its timer
  changes first, flushing handlers as above.
  - Upgrades then install when the play runs, on every host of a batch at once,
    not at the timers' staggered time: use `serial` to spread them.
  - With `unattended_upgrades_automatic_reboot` on, the upgrade can reboot the
    host mid-play, which fails the play for that host.
  - The role does not check the result: a run that failed, or that the unit
    skipped (on battery), is left to the timers.
  - Under the distro's schedule `APT::Periodic` runs each step once a day, so a
    second apply the same day does not repeat a step that succeeded.
  - A timer can still start one more run later, within its random delay of
    boot; normally nothing is left for it to upgrade.
  - `0` starts nothing and waits for nothing, as before this option existed.
- Every feature is reversible: disabling it removes its files and units.

### Daily flow

1. `apt-daily.service` runs `apt-delay-snapshot`, then `apt update`: archive
   indexes come from the snapshot server, security indexes live.
2. `apt-daily-upgrade.service` runs unattended-upgrade. APT picks the highest
   available version, so a security fix installs on the next run.
3. Packages that need a reboot (kernel, libc) create `/run/reboot-required`.
4. With the reboot window on: at the window start (plus up to
   `unattended_upgrades_reboot_window_random_delay_sec`), the script waits
   until no upgrade is running and the condition (if any) holds, then reboots
   if that file exists or the trigger (if any) succeeds.

### Window outcome

Every window run that finishes replaces `/var/lib/reboot-if-required/status`
(`0644`) with one `key=value` per line:

```text
time=1767225600
outcome=skipped
reason=apt-daily-upgrade.service still active at deadline
```

- `time`: when it was written, in seconds since the epoch.
- `outcome`: `not-required`; `rebooting`, written just before the reboot; or
  `skipped`: a reboot was required, but a running upgrade or the condition
  held it past the window. The next window tries again.
- `reason`: `not required`, `reboot-required file`, `reboot trigger`, what
  held the reboot (ending in `at deadline`), or `reboot trigger failed (exit
  N)`, which comes with `skipped` and a failed service.

A run that does not finish fails `reboot-if-required.service` instead:
`TimeoutStartSec` is the window minus its random delay, plus 600 s. That is
the script's own deadline plus room for a last poll, condition and trigger,
so a condition or trigger that hangs cannot hold back later windows. Keep
both quick.

`rebooting` with a `time` after the current boot means the reboot never
happened. Alert on that, on `skipped` (a failed trigger shows as `skipped` with
the reason `reboot trigger failed (exit N)`, and the unit fails), and on a
failed `reboot-if-required.service`.

## Platform support

The delay needs APT snapshot support. The role reads the installed apt
version and acts on it:

| Distro | apt | Delay | How |
|--------|-----|-------|-----|
| Ubuntu 23.10+ (incl. 24.04) | 2.7+ | yes | every source with a known snapshot server; security marked `Snapshot: no` |
| Debian 13 trixie | 3.0 | yes | same |
| Ubuntu 22.04 / 20.04 | ≥ 2.4.11 / ≥ 2.0.10 | yes | official pockets in the distro's own sources files opted in with `snapshot=yes`, security `snapshot=no` |
| Debian 12 bookworm, older apt | < 2.7 | no | warning; **security updates only** |

Where the delay cannot apply, the role still configures unattended-upgrades
but leaves the regular-update origins out, so nothing installs undelayed.

### Sources

- A deb822 stanza mixing a `-security` suite with other suites (common on
  some cloud images) fails the play: `Snapshot:` applies to the whole stanza.
  Move the security suite into a stanza of its own.
- On apt 2.7+, sources with no known snapshot server (most third-party repos,
  Ubuntu Pro/ESM) silently stay live. Launchpad PPAs have one
  (`snapshot.ppa.launchpadcontent.net`) and are delayed like the archive.
- On Ubuntu 22.04/20.04, only `/etc/apt/sources.list` and
  `/etc/apt/sources.list.d/{ubuntu,debian}.sources` get opt-ins: third-party
  repos reuse codename suites but have no snapshot server, and an opt-in there
  breaks `apt update`. Keep third-party repos in their own files.
- Disabling the delay leaves the `Snapshot` options in place: without
  `APT::Snapshot` they do nothing.

### Network

Hosts need outbound HTTPS to `snapshot.ubuntu.com` or `snapshot.debian.org`
(allow it in `egress_firewall` or the proxy behind `proxy_client`, if used).
If the snapshot server is unreachable, archive indexes fail to update and no
regular updates install that day. Security indexes still refresh and security
updates still install. The role's own index refresh behaves the same: it
warns and the play carries on.

## Pairing with other roles

- `node_textfile_metrics` exports `node_reboot_required` from the same
  `/run/reboot-required`: alert on hosts that stay pending past a window.
- `needrestart` leaves services it must not restart (its own unsafe list,
  `needrestart_skip_services`) running replaced libraries:
  `unattended_upgrades_reboot_window_trigger` can reboot for them.
- `proxy_client` sets apt's proxy; snapshot fetches go through it.

## Runbook

Urgent non-security fix that can't wait for the delay:

```sh
sudo rm /etc/apt/apt.conf.d/99delay-snapshot
sudo apt update && sudo apt install <pkg>
sudo /usr/local/sbin/apt-delay-snapshot && sudo apt update
```

Check that the delay works: `apt-get update` must fetch the `-security`
suite from its usual host and everything else from `snapshot.*/…/<date>`.

## Install

### requirements.yml

```yaml
collections:
  - name: meysam81.general
    version: 1.13.0
```

## Usage

### playbook.yml

```yaml
---
- name: Playbook
  gather_facts: true
  become: true
  hosts: all
  roles:
    - name: meysam81.general.unattended_upgrades
```

Defaults: security live, regular updates delayed 14 days, no automatic
reboot.

### Reboot window, Sunday 00:00–02:00 UTC

```yaml
      vars:
        unattended_upgrades_reboot_window_enabled: true
```

### Hourly security checks, weekly window with a guard and kexec

```yaml
      vars:
        unattended_upgrades_timer_on_calendar: hourly
        unattended_upgrades_reboot_window_enabled: true
        unattended_upgrades_reboot_window_on_calendar: Mon *-*-* 04:15:00 UTC
        unattended_upgrades_reboot_window_duration_sec: 2700
        unattended_upgrades_reboot_window_random_delay_sec: 900
        # Skip the reboot while a peer is down.
        unattended_upgrades_reboot_window_condition: >-
          dig +short +time=2 +tries=1 @ns1.example.com example.com SOA | grep -q .
        unattended_upgrades_reboot_window_kexec: true
```

### Also reboot for services still running a replaced library

```yaml
      vars:
        unattended_upgrades_reboot_window_enabled: true
        unattended_upgrades_reboot_window_trigger: |-
          out=$(needrestart -b -r l) || exit 2
          printf '%s\n' "$out" | grep -q '^NEEDRESTART-SVC: '
```

### Weekday reboot window in local time, 1h

```yaml
      vars:
        unattended_upgrades_reboot_window_enabled: true
        unattended_upgrades_reboot_window_on_calendar: Mon..Fri *-*-* 03:00:00 Europe/Berlin
        unattended_upgrades_reboot_window_duration_sec: 3600
        unattended_upgrades_reboot_window_random_delay_sec: 600
```

### Security only, no delay

```yaml
      vars:
        unattended_upgrades_delay_days: 0
```

### Extra origin, mail on errors

```yaml
      vars:
        unattended_upgrades_origins_patterns: >-
          {{ unattended_upgrades_distro_origins[ansible_facts['distribution']].live
             + ['origin=Docker,label=Docker CE'] }}
        unattended_upgrades_mail: ops@example.com
        unattended_upgrades_mail_report: only-on-error
```

### Debian derivatives

Only Debian and Ubuntu have default origins. Elsewhere,
`unattended_upgrades_origins_patterns` is required and the play fails without
it. List the origins from `apt-cache policy`.

## Variables

Defaults follow unattended-upgrades and apt upstream except where noted.

### Delay and origins

| Variable | Default | Description |
|----------|---------|-------------|
| `unattended_upgrades_delay_days` | `14` | Age of the snapshot regular updates come from. `0` disables the delay and the regular-update origins. |
| `unattended_upgrades_origins_patterns` | distro security origins | `Origins-Pattern` entries installed live. Required on non-Debian/Ubuntu derivatives. |
| `unattended_upgrades_delayed_origins_patterns` | distro `-updates` (and Debian's point-release) origins | `Origins-Pattern` entries installed only while the delay is active. |

### Package selection

| Variable | Default | Description |
|----------|---------|-------------|
| `unattended_upgrades_package_blacklist` | `[]` | `Package-Blacklist`: Python regexes never upgraded. |
| `unattended_upgrades_package_whitelist` | `[]` | `Package-Whitelist`: when set, only matching packages are upgraded. |
| `unattended_upgrades_package_whitelist_strict` | `false` | `Package-Whitelist-Strict`: also hold back dependencies not on the whitelist. |

### Upgrade behaviour

| Variable | Default | Description |
|----------|---------|-------------|
| `unattended_upgrades_allow_apt_mark_fallback` | `true` | `Allow-APT-Mark-Fallback`. |
| `unattended_upgrades_allow_downgrade` | `false` | `Allow-downgrade` when a pin has priority > 1000. |
| `unattended_upgrades_auto_fix_interrupted_dpkg` | `true` | `AutoFixInterruptedDpkg`. |
| `unattended_upgrades_dev_release` | `auto` | `DevRelease`: `auto`, `true` or `false`. |
| `unattended_upgrades_dl_limit` | `0` | `Acquire::http::Dl-Limit` in kB/s; rendered only when > 0 (host-wide). |
| `unattended_upgrades_dpkg_options` | `[]` | `Dpkg::Options`; rendered only when set (host-wide). |
| `unattended_upgrades_install_on_shutdown` | `false` | `InstallOnShutdown`. |
| `unattended_upgrades_keep_debs_after_install` | `false` | `Keep-Debs-After-Install`. |
| `unattended_upgrades_minimal_steps` | `true` | `MinimalSteps`. |
| `unattended_upgrades_only_on_ac_power` | `true` | `OnlyOnACPower`. |
| `unattended_upgrades_skip_updates_on_metered_connections` | `true` | `Skip-Updates-On-Metered-Connections`. |
| `unattended_upgrades_update_days` | `[]` | `Update-Days`, e.g. `["Mon", "Fri"]`; empty is every day. Also holds back security updates. |

### Cleanup

| Variable | Default | Description |
|----------|---------|-------------|
| `unattended_upgrades_remove_new_unused_dependencies` | `true` | `Remove-New-Unused-Dependencies`. |
| `unattended_upgrades_remove_unused_dependencies` | `false` | `Remove-Unused-Dependencies`. |
| `unattended_upgrades_remove_unused_kernel_packages` | `true` | `Remove-Unused-Kernel-Packages`. |

### Mail and logging

| Variable | Default | Description |
|----------|---------|-------------|
| `unattended_upgrades_debug` | `false` | `Debug`. |
| `unattended_upgrades_mail` | `""` | `Mail` recipient; empty sends nothing. Needs a local MTA and mailx. |
| `unattended_upgrades_mail_report` | `on-change` | `MailReport`: `always`, `only-on-error` or `on-change`. |
| `unattended_upgrades_sender` | `root` | `Sender`. |
| `unattended_upgrades_syslog_enable` | `false` | `SyslogEnable`. |
| `unattended_upgrades_syslog_facility` | `daemon` | `SyslogFacility`. |
| `unattended_upgrades_verbose` | `false` | `Verbose`. |

### Reboot

| Variable | Default | Description |
|----------|---------|-------------|
| `unattended_upgrades_automatic_reboot` | `false` | `Automatic-Reboot`: unattended-upgrades' own reboot. Mutually exclusive with the reboot window. |
| `unattended_upgrades_automatic_reboot_ignored_users` | `[]` | `Automatic-Reboot-IgnoredUsers`. |
| `unattended_upgrades_automatic_reboot_time` | `now` | `Automatic-Reboot-Time`: `now` or `HH:MM`. |
| `unattended_upgrades_automatic_reboot_with_system_users` | `true` | `Automatic-Reboot-WithSystemUsers`. |
| `unattended_upgrades_automatic_reboot_with_users` | `true` | `Automatic-Reboot-WithUsers`. |
| `unattended_upgrades_reboot_window_condition` | `""` | Shell command (`/bin/sh -c`) that must succeed before the window reboots; retried every minute until the window closes. Empty: no condition. |
| `unattended_upgrades_reboot_window_duration_sec` | `7200` | The reboot happens within this many seconds of the window start, or not at all. |
| `unattended_upgrades_reboot_window_enabled` | `false` | Reboot only inside the window, only when required. |
| `unattended_upgrades_reboot_window_kexec` | `false` | Reboot the window's way through `kexec` (no firmware, no boot loader), falling back to a normal reboot. Needs the window. |
| `unattended_upgrades_reboot_window_on_calendar` | `Sun *-*-* 00:00:00 UTC` | systemd `OnCalendar` of the window start. |
| `unattended_upgrades_reboot_window_random_delay_sec` | `1800` | `RandomizedDelaySec`; must be shorter than the window. |
| `unattended_upgrades_reboot_window_trigger` | `""` | Shell command (`/bin/sh -c`) whose exit 0 requires a reboot even without `/run/reboot-required`, 1 does not, anything else is an error (`skipped`, the unit fails); asked once the wait ends. Empty: only the file counts. Needs the window. |

### apt-daily timers

| Variable | Default | Description |
|----------|---------|-------------|
| `unattended_upgrades_timer_on_calendar` | `""` | systemd `OnCalendar` for `apt-daily.timer` and `apt-daily-upgrade.timer`, e.g. `hourly`. Empty keeps the distro's schedule. |
| `unattended_upgrades_timer_random_delay_sec` | `600` | `RandomizedDelaySec` for both timers when the schedule is overridden. |
| `unattended_upgrades_apt_daily_wait_sec` | `1800` | The role runs `apt-daily` and `apt-daily-upgrade` itself before it returns; this is the most it waits, in seconds. `0` starts nothing and waits for nothing. |

### APT::Periodic

Intervals are days, or take an `s`/`m`/`h`/`d` suffix, or `always`.

| Variable | Default | Description |
|----------|---------|-------------|
| `unattended_upgrades_periodic_autoclean_interval` | `"0"` | `AutocleanInterval`. |
| `unattended_upgrades_periodic_backup_archive_interval` | `"0"` | `BackupArchiveInterval`. |
| `unattended_upgrades_periodic_backup_level` | `"3"` | `BackupLevel`. |
| `unattended_upgrades_periodic_clean_interval` | `"0"` | `CleanInterval`. |
| `unattended_upgrades_periodic_download_upgradeable_packages` | `"0"` | `Download-Upgradeable-Packages`. |
| `unattended_upgrades_periodic_download_upgradeable_packages_debdelta` | `"1"` | `Download-Upgradeable-Packages-Debdelta`. |
| `unattended_upgrades_periodic_enable` | `true` | `Enable`. |
| `unattended_upgrades_periodic_max_age` | `"0"` | `MaxAge`. |
| `unattended_upgrades_periodic_max_size` | `"0"` | `MaxSize` in MB. |
| `unattended_upgrades_periodic_min_age` | `"2"` | `MinAge`. |
| `unattended_upgrades_periodic_unattended_upgrade` | `"1"`, `always` with an overridden timer schedule | `Unattended-Upgrade` (upstream `0`). |
| `unattended_upgrades_periodic_update_package_lists` | `"1"`, `always` with an overridden timer schedule | `Update-Package-Lists` (upstream `0`). |
| `unattended_upgrades_periodic_verbose` | `"0"` | `Verbose`: 0 none, 1 progress, 2 command output, 3 trace. |

unattended-upgrades with live security updates, regular updates delayed through a rolling APT archive snapshot, and an optional reboot window.

## Table of contents

- [Requirements](#requirements)
- [Default Variables](#default-variables)
  - [unattended_upgrades_allow_apt_mark_fallback](#unattended_upgrades_allow_apt_mark_fallback)
  - [unattended_upgrades_allow_downgrade](#unattended_upgrades_allow_downgrade)
  - [unattended_upgrades_apt_daily_wait_sec](#unattended_upgrades_apt_daily_wait_sec)
  - [unattended_upgrades_auto_fix_interrupted_dpkg](#unattended_upgrades_auto_fix_interrupted_dpkg)
  - [unattended_upgrades_automatic_reboot](#unattended_upgrades_automatic_reboot)
  - [unattended_upgrades_automatic_reboot_ignored_users](#unattended_upgrades_automatic_reboot_ignored_users)
  - [unattended_upgrades_automatic_reboot_time](#unattended_upgrades_automatic_reboot_time)
  - [unattended_upgrades_automatic_reboot_with_system_users](#unattended_upgrades_automatic_reboot_with_system_users)
  - [unattended_upgrades_automatic_reboot_with_users](#unattended_upgrades_automatic_reboot_with_users)
  - [unattended_upgrades_debug](#unattended_upgrades_debug)
  - [unattended_upgrades_delay_days](#unattended_upgrades_delay_days)
  - [unattended_upgrades_delayed_origins_patterns](#unattended_upgrades_delayed_origins_patterns)
  - [unattended_upgrades_dev_release](#unattended_upgrades_dev_release)
  - [unattended_upgrades_dl_limit](#unattended_upgrades_dl_limit)
  - [unattended_upgrades_dpkg_options](#unattended_upgrades_dpkg_options)
  - [unattended_upgrades_install_on_shutdown](#unattended_upgrades_install_on_shutdown)
  - [unattended_upgrades_keep_debs_after_install](#unattended_upgrades_keep_debs_after_install)
  - [unattended_upgrades_mail](#unattended_upgrades_mail)
  - [unattended_upgrades_mail_report](#unattended_upgrades_mail_report)
  - [unattended_upgrades_minimal_steps](#unattended_upgrades_minimal_steps)
  - [unattended_upgrades_only_on_ac_power](#unattended_upgrades_only_on_ac_power)
  - [unattended_upgrades_origins_patterns](#unattended_upgrades_origins_patterns)
  - [unattended_upgrades_package_blacklist](#unattended_upgrades_package_blacklist)
  - [unattended_upgrades_package_whitelist](#unattended_upgrades_package_whitelist)
  - [unattended_upgrades_package_whitelist_strict](#unattended_upgrades_package_whitelist_strict)
  - [unattended_upgrades_periodic_autoclean_interval](#unattended_upgrades_periodic_autoclean_interval)
  - [unattended_upgrades_periodic_backup_archive_interval](#unattended_upgrades_periodic_backup_archive_interval)
  - [unattended_upgrades_periodic_backup_level](#unattended_upgrades_periodic_backup_level)
  - [unattended_upgrades_periodic_clean_interval](#unattended_upgrades_periodic_clean_interval)
  - [unattended_upgrades_periodic_download_upgradeable_packages](#unattended_upgrades_periodic_download_upgradeable_packages)
  - [unattended_upgrades_periodic_download_upgradeable_packages_debdelta](#unattended_upgrades_periodic_download_upgradeable_packages_debdelta)
  - [unattended_upgrades_periodic_enable](#unattended_upgrades_periodic_enable)
  - [unattended_upgrades_periodic_max_age](#unattended_upgrades_periodic_max_age)
  - [unattended_upgrades_periodic_max_size](#unattended_upgrades_periodic_max_size)
  - [unattended_upgrades_periodic_min_age](#unattended_upgrades_periodic_min_age)
  - [unattended_upgrades_periodic_unattended_upgrade](#unattended_upgrades_periodic_unattended_upgrade)
  - [unattended_upgrades_periodic_update_package_lists](#unattended_upgrades_periodic_update_package_lists)
  - [unattended_upgrades_periodic_verbose](#unattended_upgrades_periodic_verbose)
  - [unattended_upgrades_reboot_window_condition](#unattended_upgrades_reboot_window_condition)
  - [unattended_upgrades_reboot_window_duration_sec](#unattended_upgrades_reboot_window_duration_sec)
  - [unattended_upgrades_reboot_window_enabled](#unattended_upgrades_reboot_window_enabled)
  - [unattended_upgrades_reboot_window_kexec](#unattended_upgrades_reboot_window_kexec)
  - [unattended_upgrades_reboot_window_on_calendar](#unattended_upgrades_reboot_window_on_calendar)
  - [unattended_upgrades_reboot_window_random_delay_sec](#unattended_upgrades_reboot_window_random_delay_sec)
  - [unattended_upgrades_reboot_window_trigger](#unattended_upgrades_reboot_window_trigger)
  - [unattended_upgrades_remove_new_unused_dependencies](#unattended_upgrades_remove_new_unused_dependencies)
  - [unattended_upgrades_remove_unused_dependencies](#unattended_upgrades_remove_unused_dependencies)
  - [unattended_upgrades_remove_unused_kernel_packages](#unattended_upgrades_remove_unused_kernel_packages)
  - [unattended_upgrades_sender](#unattended_upgrades_sender)
  - [unattended_upgrades_skip_updates_on_metered_connections](#unattended_upgrades_skip_updates_on_metered_connections)
  - [unattended_upgrades_syslog_enable](#unattended_upgrades_syslog_enable)
  - [unattended_upgrades_syslog_facility](#unattended_upgrades_syslog_facility)
  - [unattended_upgrades_timer_on_calendar](#unattended_upgrades_timer_on_calendar)
  - [unattended_upgrades_timer_random_delay_sec](#unattended_upgrades_timer_random_delay_sec)
  - [unattended_upgrades_update_days](#unattended_upgrades_update_days)
  - [unattended_upgrades_verbose](#unattended_upgrades_verbose)
- [Dependencies](#dependencies)
- [License](#license)
- [Author](#author)

---

## Requirements

- Minimum Ansible version: `2.15`

## Default Variables

### unattended_upgrades_allow_apt_mark_fallback

#### Default value

```YAML
unattended_upgrades_allow_apt_mark_fallback: true
```

### unattended_upgrades_allow_downgrade

#### Default value

```YAML
unattended_upgrades_allow_downgrade: false
```

### unattended_upgrades_apt_daily_wait_sec

#### Default value

```YAML
unattended_upgrades_apt_daily_wait_sec: 1800
```

### unattended_upgrades_auto_fix_interrupted_dpkg

#### Default value

```YAML
unattended_upgrades_auto_fix_interrupted_dpkg: true
```

### unattended_upgrades_automatic_reboot

#### Default value

```YAML
unattended_upgrades_automatic_reboot: false
```

### unattended_upgrades_automatic_reboot_ignored_users

#### Default value

```YAML
unattended_upgrades_automatic_reboot_ignored_users: []
```

### unattended_upgrades_automatic_reboot_time

#### Default value

```YAML
unattended_upgrades_automatic_reboot_time: now
```

### unattended_upgrades_automatic_reboot_with_system_users

#### Default value

```YAML
unattended_upgrades_automatic_reboot_with_system_users: true
```

### unattended_upgrades_automatic_reboot_with_users

#### Default value

```YAML
unattended_upgrades_automatic_reboot_with_users: true
```

### unattended_upgrades_debug

#### Default value

```YAML
unattended_upgrades_debug: false
```

### unattended_upgrades_delay_days

#### Default value

```YAML
unattended_upgrades_delay_days: 14
```

### unattended_upgrades_delayed_origins_patterns

#### Default value

```YAML
unattended_upgrades_delayed_origins_patterns: "{{ unattended_upgrades_distro_origins[ansible_facts['distribution']].delayed | default([]) }}"
```

### unattended_upgrades_dev_release

#### Default value

```YAML
unattended_upgrades_dev_release: auto
```

### unattended_upgrades_dl_limit

#### Default value

```YAML
unattended_upgrades_dl_limit: 0
```

### unattended_upgrades_dpkg_options

#### Default value

```YAML
unattended_upgrades_dpkg_options: []
```

### unattended_upgrades_install_on_shutdown

#### Default value

```YAML
unattended_upgrades_install_on_shutdown: false
```

### unattended_upgrades_keep_debs_after_install

#### Default value

```YAML
unattended_upgrades_keep_debs_after_install: false
```

### unattended_upgrades_mail

#### Default value

```YAML
unattended_upgrades_mail: ''
```

### unattended_upgrades_mail_report

#### Default value

```YAML
unattended_upgrades_mail_report: on-change
```

### unattended_upgrades_minimal_steps

#### Default value

```YAML
unattended_upgrades_minimal_steps: true
```

### unattended_upgrades_only_on_ac_power

#### Default value

```YAML
unattended_upgrades_only_on_ac_power: true
```

### unattended_upgrades_origins_patterns

#### Default value

```YAML
unattended_upgrades_origins_patterns: "{{ unattended_upgrades_distro_origins[ansible_facts['distribution']].live | default([]) }}"
```

### unattended_upgrades_package_blacklist

#### Default value

```YAML
unattended_upgrades_package_blacklist: []
```

### unattended_upgrades_package_whitelist

#### Default value

```YAML
unattended_upgrades_package_whitelist: []
```

### unattended_upgrades_package_whitelist_strict

#### Default value

```YAML
unattended_upgrades_package_whitelist_strict: false
```

### unattended_upgrades_periodic_autoclean_interval

#### Default value

```YAML
unattended_upgrades_periodic_autoclean_interval: '0'
```

### unattended_upgrades_periodic_backup_archive_interval

#### Default value

```YAML
unattended_upgrades_periodic_backup_archive_interval: '0'
```

### unattended_upgrades_periodic_backup_level

#### Default value

```YAML
unattended_upgrades_periodic_backup_level: '3'
```

### unattended_upgrades_periodic_clean_interval

#### Default value

```YAML
unattended_upgrades_periodic_clean_interval: '0'
```

### unattended_upgrades_periodic_download_upgradeable_packages

#### Default value

```YAML
unattended_upgrades_periodic_download_upgradeable_packages: '0'
```

### unattended_upgrades_periodic_download_upgradeable_packages_debdelta

#### Default value

```YAML
unattended_upgrades_periodic_download_upgradeable_packages_debdelta: '1'
```

### unattended_upgrades_periodic_enable

#### Default value

```YAML
unattended_upgrades_periodic_enable: true
```

### unattended_upgrades_periodic_max_age

#### Default value

```YAML
unattended_upgrades_periodic_max_age: '0'
```

### unattended_upgrades_periodic_max_size

#### Default value

```YAML
unattended_upgrades_periodic_max_size: '0'
```

### unattended_upgrades_periodic_min_age

#### Default value

```YAML
unattended_upgrades_periodic_min_age: '2'
```

### unattended_upgrades_periodic_unattended_upgrade

#### Default value

```YAML
unattended_upgrades_periodic_unattended_upgrade: "{{ 'always' if unattended_upgrades_timer_on_calendar else '1' }}"
```

### unattended_upgrades_periodic_update_package_lists

#### Default value

```YAML
unattended_upgrades_periodic_update_package_lists: "{{ 'always' if unattended_upgrades_timer_on_calendar else '1' }}"
```

### unattended_upgrades_periodic_verbose

#### Default value

```YAML
unattended_upgrades_periodic_verbose: '0'
```

### unattended_upgrades_reboot_window_condition

#### Default value

```YAML
unattended_upgrades_reboot_window_condition: ''
```

### unattended_upgrades_reboot_window_duration_sec

#### Default value

```YAML
unattended_upgrades_reboot_window_duration_sec: 7200
```

### unattended_upgrades_reboot_window_enabled

#### Default value

```YAML
unattended_upgrades_reboot_window_enabled: false
```

### unattended_upgrades_reboot_window_kexec

#### Default value

```YAML
unattended_upgrades_reboot_window_kexec: false
```

### unattended_upgrades_reboot_window_on_calendar

#### Default value

```YAML
unattended_upgrades_reboot_window_on_calendar: Sun *-*-* 00:00:00 UTC
```

### unattended_upgrades_reboot_window_random_delay_sec

#### Default value

```YAML
unattended_upgrades_reboot_window_random_delay_sec: 1800
```

### unattended_upgrades_reboot_window_trigger

#### Default value

```YAML
unattended_upgrades_reboot_window_trigger: ''
```

### unattended_upgrades_remove_new_unused_dependencies

#### Default value

```YAML
unattended_upgrades_remove_new_unused_dependencies: true
```

### unattended_upgrades_remove_unused_dependencies

#### Default value

```YAML
unattended_upgrades_remove_unused_dependencies: false
```

### unattended_upgrades_remove_unused_kernel_packages

#### Default value

```YAML
unattended_upgrades_remove_unused_kernel_packages: true
```

### unattended_upgrades_sender

#### Default value

```YAML
unattended_upgrades_sender: root
```

### unattended_upgrades_skip_updates_on_metered_connections

#### Default value

```YAML
unattended_upgrades_skip_updates_on_metered_connections: true
```

### unattended_upgrades_syslog_enable

#### Default value

```YAML
unattended_upgrades_syslog_enable: false
```

### unattended_upgrades_syslog_facility

#### Default value

```YAML
unattended_upgrades_syslog_facility: daemon
```

### unattended_upgrades_timer_on_calendar

#### Default value

```YAML
unattended_upgrades_timer_on_calendar: ''
```

### unattended_upgrades_timer_random_delay_sec

#### Default value

```YAML
unattended_upgrades_timer_random_delay_sec: 600
```

### unattended_upgrades_update_days

#### Default value

```YAML
unattended_upgrades_update_days: []
```

### unattended_upgrades_verbose

#### Default value

```YAML
unattended_upgrades_verbose: false
```

## Dependencies

None.

## License

Apache-2.0

## Author

Meysam Azad

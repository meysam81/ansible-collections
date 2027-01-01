# Changelog

## [1.16.0](https://github.com/meysam81/ansible-collections/compare/v1.15.1...v1.16.0) (2027-01-01)


### Features

* **haproxy_config:** the request headers whose values are redacted in the log are configurable ([#175](https://github.com/meysam81/ansible-collections/issues/175)) ([7810e40](https://github.com/meysam81/ansible-collections/commit/7810e407dde25497ece9869f89703a7b86a0f00b))
* **unattended_upgrades:** run apt-daily and the unattended upgrade before the role returns ([#188](https://github.com/meysam81/ansible-collections/issues/188)) ([b153937](https://github.com/meysam81/ansible-collections/commit/b153937737890ca2c2d5d7ef0c7530343fe80861))


### Bug Fixes

* **deps-security:** update dependency filelock to v4.3.0 [security] ([#170](https://github.com/meysam81/ansible-collections/issues/170)) ([30b3009](https://github.com/meysam81/ansible-collections/commit/30b300972616d3bdbc9f732e9359f07b39799b9c))
* **deps-security:** update dependency wcmatch to v13 [security] ([#182](https://github.com/meysam81/ansible-collections/issues/182)) ([528c494](https://github.com/meysam81/ansible-collections/commit/528c4942ed97c7511c155453c649751f9f794e39))
* **dovecot:** the user validation no longer prints password hashes ([#191](https://github.com/meysam81/ansible-collections/issues/191)) ([35e0bb4](https://github.com/meysam81/ansible-collections/commit/35e0bb4f8414df001ac4707566b88ac4df1975b0))
* **unattended_upgrades:** fetch the snapshot's package lists before the role ends ([#181](https://github.com/meysam81/ansible-collections/issues/181)) ([8854db8](https://github.com/meysam81/ansible-collections/commit/8854db84fcf34bc2d96c5541eab851df529d7e6c))

## [1.15.1](https://github.com/meysam81/ansible-collections/compare/v1.15.0...v1.15.1) (2026-12-08)


### Features

* **haproxy_config:** configurable stick-table type for the main rate table ([#166](https://github.com/meysam81/ansible-collections/issues/166)) ([75eeeb4](https://github.com/meysam81/ansible-collections/commit/75eeeb49e56747488fa04dc1d9a9f81be6514477))
* **restic_backup:** optional hourly retention (restic_keep_hourly, per-job keep_hourly) ([#173](https://github.com/meysam81/ansible-collections/issues/173)) ([ffa8f62](https://github.com/meysam81/ansible-collections/commit/ffa8f623927a24ccbed870b435fc6dff0c0b5d45))

## [1.15.0](https://github.com/meysam81/ansible-collections/compare/v1.14.7...v1.15.0) (2026-11-29)


### Features

* **nbde_hcloud_convert:** fresh-host mode, first-boot wait, Tang reachability before downtime ([#151](https://github.com/meysam81/ansible-collections/issues/151)) ([6de9307](https://github.com/meysam81/ansible-collections/commit/6de9307bc78a851491080196170ea6b440139be2))
* **ssh_ca_trust:** certificate trust, per-user CA binding, break-glass keys, dead-man rollback ([#138](https://github.com/meysam81/ansible-collections/issues/138)) ([764bdea](https://github.com/meysam81/ansible-collections/commit/764bdea8cacf962d1f578423209f802375881596))

## [1.14.7](https://github.com/meysam81/ansible-collections/compare/v1.14.6...v1.14.7) (2026-11-24)


### Features

* **restic_backup:** several backup jobs per host, pre-backup commands, failure hook ([#162](https://github.com/meysam81/ansible-collections/issues/162)) ([3969eb3](https://github.com/meysam81/ansible-collections/commit/3969eb3ade11fc5d3aed3fe2b762c7ecec8f0a83))


### Miscellaneous Chores

* **deps:** lock file maintenance ([#159](https://github.com/meysam81/ansible-collections/issues/159)) ([4ccb0ac](https://github.com/meysam81/ansible-collections/commit/4ccb0ac840038b59c7e89b8b77bb8d8f2bf469d2))

## [1.14.6](https://github.com/meysam81/ansible-collections/compare/v1.14.5...v1.14.6) (2026-11-24)


### Features

* **redis:** Redis server role (loopback, password, AOF, no eviction by default) ([#161](https://github.com/meysam81/ansible-collections/issues/161)) ([5248cbe](https://github.com/meysam81/ansible-collections/commit/5248cbede1ad5efd328764afae267936079d90f2))


### Miscellaneous Chores

* prepare release 1.14.6 ([d56b49c](https://github.com/meysam81/ansible-collections/commit/d56b49c390d7342e79197762a80b3f2242a907f6))

## [1.14.5](https://github.com/meysam81/ansible-collections/compare/v1.14.4...v1.14.5) (2026-11-11)


### Bug Fixes

* **nbde_hcloud_convert:** boolean conditionals for the server IPv4 and backup checks ([#149](https://github.com/meysam81/ansible-collections/issues/149)) ([dcae952](https://github.com/meysam81/ansible-collections/commit/dcae952fff11e715d308893b22ba10cf4496adb3))

## [1.14.4](https://github.com/meysam81/ansible-collections/compare/v1.14.3...v1.14.4) (2026-11-11)


### Features

* **haproxy:** 3.4.7 by default; opt-in query-string redaction in logs ([#146](https://github.com/meysam81/ansible-collections/issues/146)) ([9f9ef2d](https://github.com/meysam81/ansible-collections/commit/9f9ef2d268c7390ec4e8cd4b9052b4f8fb47fb59))
* **nbde_hcloud_convert:** convert a Hetzner Cloud host to a Tang-bound encrypted root ([#148](https://github.com/meysam81/ansible-collections/issues/148)) ([9b422b9](https://github.com/meysam81/ansible-collections/commit/9b422b948e98897aaffd1692b08e433fbcca9a44))


### Miscellaneous Chores

* prepare release 1.14.4 ([adc1a5d](https://github.com/meysam81/ansible-collections/commit/adc1a5d0683df2e13d34d6b9d1b75328a5a3280f))

## [1.14.3](https://github.com/meysam81/ansible-collections/compare/v0.14.3...v1.14.3) (2026-11-09)


### Miscellaneous Chores

* prepare release 1.14.3 ([0f6f596](https://github.com/meysam81/ansible-collections/commit/0f6f596ac3569d1cfeced4b3df86a7c7664a15cf))

## [0.14.3](https://github.com/meysam81/ansible-collections/compare/v1.14.2...v0.14.3) (2026-11-09)


### Features

* tang_server and nbde_client roles for network-bound disk encryption ([#144](https://github.com/meysam81/ansible-collections/issues/144)) ([eef01c2](https://github.com/meysam81/ansible-collections/commit/eef01c246059677fba1b097851f8079dcddba405))
* **zot:** OCI registry and pull-through cache role ([#140](https://github.com/meysam81/ansible-collections/issues/140)) ([cf421a0](https://github.com/meysam81/ansible-collections/commit/cf421a0d378a70f1be312fa5f5c5c42d593e2b86))


### Miscellaneous Chores

* **deps:** lock file maintenance ([#141](https://github.com/meysam81/ansible-collections/issues/141)) ([7e04d23](https://github.com/meysam81/ansible-collections/commit/7e04d23b1d02b59f46852b6f9cb9f6b85e020d15))

## [1.14.2](https://github.com/meysam81/ansible-collections/compare/v1.14.1...v1.14.2) (2026-11-03)


### Bug Fixes

* **unattended_upgrades:** a reboot trigger and a recorded window outcome ([#137](https://github.com/meysam81/ansible-collections/issues/137)) ([4cd27b7](https://github.com/meysam81/ansible-collections/commit/4cd27b702973c2e12761aa000e968992d3a8a0fc))

## [1.14.1](https://github.com/meysam81/ansible-collections/compare/v1.14.0...v1.14.1) (2026-11-02)


### Bug Fixes

* **unattended_upgrades:** kexec-tools order, first --check, snapshot outages; ci: drop SonarCloud ([#135](https://github.com/meysam81/ansible-collections/issues/135)) ([1ea1551](https://github.com/meysam81/ansible-collections/commit/1ea1551b9e2c7163b0fd6155c17b211a798e4045))

## [1.14.0](https://github.com/meysam81/ansible-collections/compare/v1.13.1...v1.14.0) (2026-11-02)


### Features

* **needrestart:** restart services running replaced libraries after upgrades ([#134](https://github.com/meysam81/ansible-collections/issues/134)) ([be5693e](https://github.com/meysam81/ansible-collections/commit/be5693e368e679805a3efb2730e6d1e72c9da9e7))
* **unattended_upgrades:** hourly checks, a reboot condition, kexec reboots ([#133](https://github.com/meysam81/ansible-collections/issues/133)) ([4c3e87f](https://github.com/meysam81/ansible-collections/commit/4c3e87f660493c3a419e9d0be6c6784eff1dbe32))


### Bug Fixes

* **unattended_upgrades:** ship unattended_upgrades_sources as a collection module ([#131](https://github.com/meysam81/ansible-collections/issues/131)) ([6db217c](https://github.com/meysam81/ansible-collections/commit/6db217ce4354e7f9614d0407209b95941353a0d4))

## [1.13.1](https://github.com/meysam81/ansible-collections/compare/v1.13.0...v1.13.1) (2026-11-01)


### Bug Fixes

* **haproxy_config:** redact credential headers in the request header log ([#126](https://github.com/meysam81/ansible-collections/issues/126)) ([a4b8202](https://github.com/meysam81/ansible-collections/commit/a4b8202c9bd42a1c5236188eae6a3f61f6a629c4))
* **k3s,dnsproxy,alloy,crowdsec_agent:** verify downloads that run as root; gate publish on ansible-lint ([#127](https://github.com/meysam81/ansible-collections/issues/127)) ([487e368](https://github.com/meysam81/ansible-collections/commit/487e368edc48e471ed1ea6c34f1cda1b37771654))

## [1.13.0](https://github.com/meysam81/ansible-collections/compare/v1.12.0...v1.13.0) (2026-10-16)


### Features

* add postfix, dovecot & restic backup ([5955da6](https://github.com/meysam81/ansible-collections/commit/5955da67cd4b29ed4b5006882ec3c9355c2aaf13))
* add PQC to postfix and default-backend URL to haproxy ([f03c2e6](https://github.com/meysam81/ansible-collections/commit/f03c2e632f2046ea7ef224934ec94719756d0bc9))
* add supervisor role and optimize haproxy & unbound ([ffadfb9](https://github.com/meysam81/ansible-collections/commit/ffadfb9ea10b51ff7b0e5b7b10f30e24da0872ca))
* add unbound role ([69abad9](https://github.com/meysam81/ansible-collections/commit/69abad9bebee940c055ecf5c386ad7f3027376a4))
* **coraza:** coraza_skip_paths renders an SPOE event condition ([#117](https://github.com/meysam81/ansible-collections/issues/117)) ([85d78ec](https://github.com/meysam81/ansible-collections/commit/85d78ec1b4309408028d37feb809a718c508a703))
* **haproxy:** increase robustness of hashed assets ([3139b80](https://github.com/meysam81/ansible-collections/commit/3139b8036de420da01c69df5b812572c39104cca))
* increase the default security level of haproxy & postfix ([b4d27e2](https://github.com/meysam81/ansible-collections/commit/b4d27e2c4543505a8067a620c87e24dd65263aac))
* **node_textfile_metrics:** host hygiene metrics on a timer; node_exporter listen and textfile variables ([#113](https://github.com/meysam81/ansible-collections/issues/113)) ([60f4163](https://github.com/meysam81/ansible-collections/commit/60f4163b93a7a2e80dd46a68b4ccd42254e6359b))
* observability roles (alloy, postfix_exporter, dovecot metrics, restic metrics, lego resolvers) ([#111](https://github.com/meysam81/ansible-collections/issues/111)) ([dd30c0a](https://github.com/meysam81/ansible-collections/commit/dd30c0a18571bbb9a78e7f9e39a3da615df2a8db))
* **unattended_upgrades:** live security, snapshot-delayed regular updates, reboot window ([#125](https://github.com/meysam81/ansible-collections/issues/125)) ([c0a3f36](https://github.com/meysam81/ansible-collections/commit/c0a3f36996ac71417fd6f593f3b0486c340f2163))


### Bug Fixes

* **deps:** disable dependabot ([4614867](https://github.com/meysam81/ansible-collections/commit/4614867df5aeaa7e83472c76441ec451dbfb7bed))
* **dnsproxy:** listen on all addresses ([3083994](https://github.com/meysam81/ansible-collections/commit/30839947ac48167d0f6103911760953a0bd276e3))
* **haproxy:** address the regex issue in the ACL ([2d5a954](https://github.com/meysam81/ansible-collections/commit/2d5a954aee15071730a965f5e787be91faf4c334))
* **haproxy:** remove daemon from global ([f173e86](https://github.com/meysam81/ansible-collections/commit/f173e869eef7aa2dd4c74ae8d37a503f1b9a63ff))
* **haproxy:** remove the broken syscall filter ([b02d618](https://github.com/meysam81/ansible-collections/commit/b02d6185f52f6786fa8381cdd94379bbfdd38fb2))
* **haproxy:** resort to string comparison instead of regex ([fba0d6b](https://github.com/meysam81/ansible-collections/commit/fba0d6b1337293cdb09e4b52f034ae8deb540b87))
* **lego:** add reuse-key only to renew subcommand ([559db10](https://github.com/meysam81/ansible-collections/commit/559db108e7c064aea11e46cac7e22854a15dff42))
* remove default alt-svc from haproxy ([cad03b6](https://github.com/meysam81/ansible-collections/commit/cad03b606f877bb99a7bd73fabb102a2c94ea45f))
* start dnsproxy in the tasks and parse tls domain properly ([bcf8993](https://github.com/meysam81/ansible-collections/commit/bcf89935be44ce6265c3994bc93da9c14af6ca84))
* **unbound:** disable forwarders for unbound and mask unbound-resolvconf ([47c9ad0](https://github.com/meysam81/ansible-collections/commit/47c9ad0fe65898e96b45cb7261069c16c375509a))
* **unbound:** use absolute path for apparmor ([012ddfa](https://github.com/meysam81/ansible-collections/commit/012ddfa6be45dc7ec4c10bd6331c3fe01379eb0c))

## [1.12.0](https://github.com/meysam81/ansible-collections/compare/v1.11.2...v1.12.0) (2026-04-04)


### Features

* add dante role ([bd226d6](https://github.com/meysam81/ansible-collections/commit/bd226d65e0dafa199895f68e51b4bc45b0c55f0f))
* add microsocks role ([2cc7d6d](https://github.com/meysam81/ansible-collections/commit/2cc7d6d96720b09594deecea015ba93c74559742))
* **dante:** compile from source if not available in apt ([7aaddab](https://github.com/meysam81/ansible-collections/commit/7aaddab957e657639d0bbedcb7014c79d71fede2))
* **egress:** add support for microsocks rules ([7cd063a](https://github.com/meysam81/ansible-collections/commit/7cd063aacee3966222cbc655a49bd9125f048bd7))


### Bug Fixes

* add the missing ipv6 iptable rules for socks proxy ([a6e06e4](https://github.com/meysam81/ansible-collections/commit/a6e06e489b19a573cbbd8478f17884f550ebfc2a))
* **CI:** address the last remaining ansible-lint issue ([bedaf07](https://github.com/meysam81/ansible-collections/commit/bedaf07d0c7badc7a6c729345c0aeea889594cfa))
* **CI:** allow failures on systemd services in isolated runs ([d979ecd](https://github.com/meysam81/ansible-collections/commit/d979ecdef6d8a5dd2c2e8fe675d24c447f4abcc8))
* **CI:** do not fail services if they failed on CI ([6ad1785](https://github.com/meysam81/ansible-collections/commit/6ad1785d3b24cec925f8ec913895d7be11990aa1))
* **CI:** make linter happy ([98e3e2c](https://github.com/meysam81/ansible-collections/commit/98e3e2c31664467b60bc122ddecd40810f4f4856))
* **dante:** remove default interface ([c11ecd0](https://github.com/meysam81/ansible-collections/commit/c11ecd0cb943cd6f75554cd351b73b9571448b75))
* **dnsproxy:** move resolve conf to templates ([dbba758](https://github.com/meysam81/ansible-collections/commit/dbba75827882e4f6bad213caee432f90e7cb8dff))
* **haproxy:** remove -i flag from subdomain regex ([0de5e24](https://github.com/meysam81/ansible-collections/commit/0de5e24d73f1050458aae13d62571614ab79776e))
* **k8s-oidc:** ensure git is installed and deploy ci.yml by default ([2e2ada6](https://github.com/meysam81/ansible-collections/commit/2e2ada628a89de6f0131498bd7c3bbc77f103c34))
* write resolve conf in idempotent manner ([30fbf9c](https://github.com/meysam81/ansible-collections/commit/30fbf9c69596e264b8016fbaabe0aaba7ff0dfeb))

## [1.11.2](https://github.com/meysam81/ansible-collections/compare/v1.11.1...v1.11.2) (2026-04-01)


### Features

* add 6 more items to blocklist updater ([975c9f1](https://github.com/meysam81/ansible-collections/commit/975c9f16a372887956ca3c35a93e603a52b96988))
* add egress firewall for wg-squid integration ([c706c32](https://github.com/meysam81/ansible-collections/commit/c706c32527910ea032d5f5765e871759a874438d))
* add inbound-routing role ([85790ac](https://github.com/meysam81/ansible-collections/commit/85790ac626c938e6cd37f3ed2609637517c2f7c8))
* add k3s role ([04c7669](https://github.com/meysam81/ansible-collections/commit/04c76693c1e4cfa1754d353cba4679b4e197538f))
* add proxy client for system-wide config ([7db8533](https://github.com/meysam81/ansible-collections/commit/7db853370bec3610c6af49038af8625c7861f505))
* apply security hardening to systemd services ([9e5d504](https://github.com/meysam81/ansible-collections/commit/9e5d504abe9b29b5552030985ff3e600301414a3))
* complete the dnsproxy Q/A & verification ([6674ee8](https://github.com/meysam81/ansible-collections/commit/6674ee8d4de0fbd8913120667a76f500a63d35cb))
* complete the migration to DAG dependency setup ([ff530af](https://github.com/meysam81/ansible-collections/commit/ff530af3bc963f080f470f1c483aa612450fd520))
* complete the review and verification of lego and tls cert ([307367d](https://github.com/meysam81/ansible-collections/commit/307367d0562b7fd2ecbed4c8ad6608f273de55f1))
* complete the squid role with full security hardening ([4d326e9](https://github.com/meysam81/ansible-collections/commit/4d326e920cd5ee73e901a1e656d47c66594e336c))
* finalize cloudflare-ips and the haproxy suite ([7a7dfe4](https://github.com/meysam81/ansible-collections/commit/7a7dfe49bcdf7aaf319a58fa342ab9aba74f3631))
* log squid to journal in human-readable format ([556fd2f](https://github.com/meysam81/ansible-collections/commit/556fd2fd0cc3599a8bae509909247731f7175390))
* **wireguard:** add ipv6 native support ([988635e](https://github.com/meysam81/ansible-collections/commit/988635e8993dbea7578ef1490fa329112448ae04))
* **wireguard:** allow multiple clients to wg server ([4f92455](https://github.com/meysam81/ansible-collections/commit/4f9245593f2264b4bb3d11a4b12b105c34594928))


### Bug Fixes

* address missing dnsproxy binary ([328b2b0](https://github.com/meysam81/ansible-collections/commit/328b2b00ab4a544763d4f23d265cd14d76b7c4c5))
* address syntax error ([fd4dbff](https://github.com/meysam81/ansible-collections/commit/fd4dbffe323f8636eeaaf1215807adfcdbd80e97))
* always log to journal ([5f9fe7f](https://github.com/meysam81/ansible-collections/commit/5f9fe7fe35286168988afe7e8a242294e50a4b08))
* **CI:** remove tags from trigger ([55d078a](https://github.com/meysam81/ansible-collections/commit/55d078a397cf7debf612dfa166565a1c237034c9))
* **dnsproxy:** verify binary working before disabling other resolvers ([9e2b95a](https://github.com/meysam81/ansible-collections/commit/9e2b95a95dad9e52e4a8a04d64790fc3336a4a6a))
* **dnsproxy:** write sysctl without exec permission ([543feb7](https://github.com/meysam81/ansible-collections/commit/543feb72c5aa8cdf3cebc6b8c0ef6166133ce552))
* **squid:** create separate lists for blocklist ACLs ([94226be](https://github.com/meysam81/ansible-collections/commit/94226beb15bf3f32a243b1bc10eb7af45f546cb7))
* **squid:** drop the breaking dns nameserver ([e6789fa](https://github.com/meysam81/ansible-collections/commit/e6789fa2e4ffdcf2d89f8deaefa35c33b8798145))
* start haproxy after creating config ([56cb1c5](https://github.com/meysam81/ansible-collections/commit/56cb1c55c166ec3e0996c8a3c26f965d34e3c593))
* use static import task instead ([bc1bfb5](https://github.com/meysam81/ansible-collections/commit/bc1bfb558c1448ff8b826704fefbc201c4f4d353))


### Miscellaneous Chores

* **CI:** force release ([677ec39](https://github.com/meysam81/ansible-collections/commit/677ec398d3f6bcd6a1535ba20ea8c2a8a14dd4fe))
* **CI:** trigger another force release ([74579a6](https://github.com/meysam81/ansible-collections/commit/74579a68c2da7957254856e868a1795193c4c8c5))

## [1.12.0](https://github.com/meysam81/ansible-collections/compare/v1.11.1...v1.12.0) (2026-04-01)


### Features

* add 6 more items to blocklist updater ([975c9f1](https://github.com/meysam81/ansible-collections/commit/975c9f16a372887956ca3c35a93e603a52b96988))
* add egress firewall for wg-squid integration ([c706c32](https://github.com/meysam81/ansible-collections/commit/c706c32527910ea032d5f5765e871759a874438d))
* add inbound-routing role ([85790ac](https://github.com/meysam81/ansible-collections/commit/85790ac626c938e6cd37f3ed2609637517c2f7c8))
* add k3s role ([04c7669](https://github.com/meysam81/ansible-collections/commit/04c76693c1e4cfa1754d353cba4679b4e197538f))
* add proxy client for system-wide config ([7db8533](https://github.com/meysam81/ansible-collections/commit/7db853370bec3610c6af49038af8625c7861f505))
* apply security hardening to systemd services ([9e5d504](https://github.com/meysam81/ansible-collections/commit/9e5d504abe9b29b5552030985ff3e600301414a3))
* complete the dnsproxy Q/A & verification ([6674ee8](https://github.com/meysam81/ansible-collections/commit/6674ee8d4de0fbd8913120667a76f500a63d35cb))
* complete the migration to DAG dependency setup ([ff530af](https://github.com/meysam81/ansible-collections/commit/ff530af3bc963f080f470f1c483aa612450fd520))
* complete the review and verification of lego and tls cert ([307367d](https://github.com/meysam81/ansible-collections/commit/307367d0562b7fd2ecbed4c8ad6608f273de55f1))
* complete the squid role with full security hardening ([4d326e9](https://github.com/meysam81/ansible-collections/commit/4d326e920cd5ee73e901a1e656d47c66594e336c))
* finalize cloudflare-ips and the haproxy suite ([7a7dfe4](https://github.com/meysam81/ansible-collections/commit/7a7dfe49bcdf7aaf319a58fa342ab9aba74f3631))
* log squid to journal in human-readable format ([556fd2f](https://github.com/meysam81/ansible-collections/commit/556fd2fd0cc3599a8bae509909247731f7175390))
* **wireguard:** add ipv6 native support ([988635e](https://github.com/meysam81/ansible-collections/commit/988635e8993dbea7578ef1490fa329112448ae04))
* **wireguard:** allow multiple clients to wg server ([4f92455](https://github.com/meysam81/ansible-collections/commit/4f9245593f2264b4bb3d11a4b12b105c34594928))


### Bug Fixes

* address missing dnsproxy binary ([328b2b0](https://github.com/meysam81/ansible-collections/commit/328b2b00ab4a544763d4f23d265cd14d76b7c4c5))
* address syntax error ([fd4dbff](https://github.com/meysam81/ansible-collections/commit/fd4dbffe323f8636eeaaf1215807adfcdbd80e97))
* always log to journal ([5f9fe7f](https://github.com/meysam81/ansible-collections/commit/5f9fe7fe35286168988afe7e8a242294e50a4b08))
* **dnsproxy:** verify binary working before disabling other resolvers ([9e2b95a](https://github.com/meysam81/ansible-collections/commit/9e2b95a95dad9e52e4a8a04d64790fc3336a4a6a))
* **dnsproxy:** write sysctl without exec permission ([543feb7](https://github.com/meysam81/ansible-collections/commit/543feb72c5aa8cdf3cebc6b8c0ef6166133ce552))
* **squid:** create separate lists for blocklist ACLs ([94226be](https://github.com/meysam81/ansible-collections/commit/94226beb15bf3f32a243b1bc10eb7af45f546cb7))
* **squid:** drop the breaking dns nameserver ([e6789fa](https://github.com/meysam81/ansible-collections/commit/e6789fa2e4ffdcf2d89f8deaefa35c33b8798145))
* start haproxy after creating config ([56cb1c5](https://github.com/meysam81/ansible-collections/commit/56cb1c55c166ec3e0996c8a3c26f965d34e3c593))
* use static import task instead ([bc1bfb5](https://github.com/meysam81/ansible-collections/commit/bc1bfb558c1448ff8b826704fefbc201c4f4d353))

## [1.11.1](https://github.com/meysam81/ansible-collections/compare/v1.11.0...v1.11.1) (2026-03-29)


### Features

* add dnsproxy role ([524e3f1](https://github.com/meysam81/ansible-collections/commit/524e3f129aacfd36f4486d4b5fd23eb9a1811cf3))
* add squid and blocklist role ([faea07a](https://github.com/meysam81/ansible-collections/commit/faea07aa06a4607d420f2ad677f267f31dcc15dd))
* add wireguard role and siblings ([78ddd5d](https://github.com/meysam81/ansible-collections/commit/78ddd5dc2c6e0253cb6fac00492c4fded7638adb))
* **haproxy:** update to the latest stable haproxy v3.3.6 ([2ad1d5b](https://github.com/meysam81/ansible-collections/commit/2ad1d5bd90194f288f963407d80ede536f9ef48b))


### Bug Fixes

* add assertions to crowsed, squid and blocklist ([dca555a](https://github.com/meysam81/ansible-collections/commit/dca555ad84bdd6c2821de85d0f9cd7dbc8857efb))
* **CI:** make haproxy test happy, again ([20d7475](https://github.com/meysam81/ansible-collections/commit/20d74755c1285277424bb9d4b6e397458bbb189d))
* **CI:** make linter happy ([0e3742c](https://github.com/meysam81/ansible-collections/commit/0e3742cf4b22c95a2fb0a2dfa6c7ece90dc43fd2))
* **CI:** make linter happy ([e30340e](https://github.com/meysam81/ansible-collections/commit/e30340e903dcf7847f1fe0d438be74544c141756))
* **docs:** add notes and assertions in wg role ([6413713](https://github.com/meysam81/ansible-collections/commit/641371325a9c41feb1c9171245febd9c5e08ba2e))
* drop autoincrement from domain_verifications ([ced114c](https://github.com/meysam81/ansible-collections/commit/ced114cee40d9c98255697570cb330fba81c091b))
* **haproxy:** allow for more flexibility in haproxy config ([0328715](https://github.com/meysam81/ansible-collections/commit/032871504f9ffd863ebecb6c5b9915eb4e27386e))

## [1.11.0](https://github.com/meysam81/ansible-collections/compare/v1.10.13...v1.11.0) (2026-03-28)


### Features

* add haproxy, coraza, lego and cloudflare IPs ([947d256](https://github.com/meysam81/ansible-collections/commit/947d2568aa8df3648d2afe7b35be38e809f583f1))
* add readme and harden the systemd service definitions ([e652bbf](https://github.com/meysam81/ansible-collections/commit/e652bbfea48789799eabf74d39847506afdb7525))
* **CI:** autodiscover roles for testing ([27fa439](https://github.com/meysam81/ansible-collections/commit/27fa43923fe08264f4e729a91da5026fad85f966))
* create golang role to download from go.dev ([709c56b](https://github.com/meysam81/ansible-collections/commit/709c56b8097632874e9fefbfe4e64b56912cfdac))
* **dev:** add flake for local dev ([8fd426d](https://github.com/meysam81/ansible-collections/commit/8fd426da99a592b11d095ded5104da4bdbe667b2))


### Bug Fixes

* **CI:** address failing test jobs ([33c6a2e](https://github.com/meysam81/ansible-collections/commit/33c6a2e39adea532e0dc2465b1cb2612b84a0793))
* **CI:** drop semantic-release in favor of release-please ([9bc70ad](https://github.com/meysam81/ansible-collections/commit/9bc70ad9d57d919bd279a68fe376f72f52bcf352))
* **CI:** make haproxy tests happy ([86cf1d8](https://github.com/meysam81/ansible-collections/commit/86cf1d8ef1bfb3cf639923f4c3ebac1fefe61fc7))
* **CI:** rename release please config file ([4e75f97](https://github.com/meysam81/ansible-collections/commit/4e75f976bb9b4481cad20b68500f18f026ee1559))
* **haproxy:** address cache response header invalidation ([ea479d4](https://github.com/meysam81/ansible-collections/commit/ea479d4a05dc3b83775b982aaaf9a080ea11418f))
* ignore superpowers ([2fd03e9](https://github.com/meysam81/ansible-collections/commit/2fd03e951f7f192c0f972a9ba689c22484ec2d9d))
* obscure the temp and add gpg verification where available ([d9a2b3f](https://github.com/meysam81/ansible-collections/commit/d9a2b3f1dce80a8d163cb767df11cd351af9c0dc))
* update the current version ([4c646c2](https://github.com/meysam81/ansible-collections/commit/4c646c2b7530426582f5e0d7b670531ded80e1b2))

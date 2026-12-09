# Security policy

## Reporting a vulnerability

Please report vulnerabilities privately through GitHub:
[Report a vulnerability](https://github.com/meysam81/ansible-collections/security/advisories/new).
Do not open a public issue for one.

Say what you found, how to reproduce it, and what an attacker gains. Once a fix is released the
advisory is published, with credit if you want it.

## Scope

The roles and the module in this repository, as released on Ansible Galaxy: for example a role
that leaves a service open, writes a secret where others can read it, or leaks one into logs.

Out of scope: weaknesses in the software a role installs (report those upstream), problems that
come from variables you set, and reports from automated scanners without a demonstrated impact.

Only the latest release is supported.

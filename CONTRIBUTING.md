# Contributing

Thanks for looking. This is a personal collection with one maintainer, so a little coordination
saves both of us time.

- **Bugs:** open an issue with the role, what you ran, what you expected and what happened. A fix
  is welcome as a pull request.
- **New roles or big changes:** open an issue first. The roles exist because the maintainer runs
  them, so not every idea fits.
- **Security:** never in a public issue. See [SECURITY.md](SECURITY.md).

## Layout

- `roles/<name>/`: one directory per role, each usable on its own. Variables in `defaults/main.yml`
  start with the role's name (`postfix_*`, `haproxy_config_*`).
- `plugins/modules/`: the one module the collection ships.
- `playbook.yml`: a test playbook that runs every role, selected by tag (`-t <role>`).
- `tests/`: scripts and playbooks for the roles that have their own checks.
- `molecule/default/`: a Molecule scenario on the Docker driver.
- `Vagrantfile` and `vagrant.yml`: a local Ubuntu VM (VirtualBox) to try roles on.
- `galaxy.yml`, `meta/runtime.yml`: collection metadata and the minimum ansible-core version.

## Rules for a role

- Examples, defaults and comments use reserved names (`example.com`, `192.0.2.0/24`,
  `2001:db8::/32`), never a real host, domain or address.
- A role works on its own. If it needs another role, that is declared in `meta/main.yml` and
  documented.
- Defaults that need a secret are empty, and the README says how to set it. Tasks that handle
  secrets use `no_log: true`.
- Tasks are safe to run twice. A restart or reload that follows a change goes in a handler.
- Edit `roles/<name>/HEADER.md`, not `roles/<name>/README.md`: the README is generated from the
  role and the header by [ansible-doctor](https://ansible-doctor.geekdocs.de/) (the pre-commit hook
  and `just ansible-doctor` run it).
- Do not edit `CHANGELOG.md`, or the `version` in `galaxy.yml`: release-please owns both.

## Set up

With Nix, `nix develop` gives you Python, `just`, `yq`, Vagrant, `prek`, `actionlint`, `ruff`,
`git-cliff` and a Docker client, and creates `.venv` from the hash-pinned `requirements.txt`.
Without Nix, install the same by hand and run `just reqs` in a virtualenv.

- `requirements.in` lists the Python tools (ansible, ansible-doctor, ansible-lint, molecule);
  `requirements.txt` is its hash-pinned lock, refreshed by Renovate.
- `requirements.yml` lists the collections the roles use. Install them with
  `ansible-galaxy collection install -r requirements.yml`.

| Command                       | What it does                                                                                    |
| ----------------------------- | ----------------------------------------------------------------------------------------------- |
| `just check`                  | Runs `pre-commit run -a`, every hook on all files (`prek run -a` is the same in the Nix shell). |
| `just ansible-doctor`         | Regenerates the per-role READMEs.                                                               |
| `just reqs`                   | Installs the pinned Python requirements.                                                        |
| `just build`                  | Builds the collection tarball.                                                                  |
| `just install`                | Installs that tarball.                                                                          |
| `just test-vagrant -t <role>` | Runs `playbook.yml` against the Vagrant VM.                                                     |

`just publish` pushes a built tarball to Galaxy by hand; releases normally go through CI, below.

## Testing a role

Check the syntax with `ansible-playbook --syntax-check playbook.yml`, then try the role on a
disposable machine: the Vagrant VM, or a container or VM of your own.

CI runs `ansible-playbook playbook.yml -i localhost.yml -t <role>` on a GitHub runner, once per
role, which changes the machine it runs on. Do not run that on a computer you care about. A few
roles also have scripts in `tests/` that CI runs (`unattended_upgrades`, `haproxy_config`, `dovecot`,
`restic_backup`, `redis` and `nbde_hcloud_convert`); read `.github/workflows/ci.yml` for the exact
commands. Some roles are left out of the CI matrix because they cannot run on a runner.

## Pull requests

- Keep a pull request to one change.
- Run the hooks (`just check`) before you push. CI also runs ansible-lint and Trivy.
- Write commit messages as [Conventional Commits](https://www.conventionalcommits.org)
  (`fix: ...`, `feat: ...`): commitlint checks them, and releases are generated from them.

## Releases

Releases are automatic. On every push to `main`, release-please reads the commits since the last
release and keeps a release pull request open, with the next version and changelog. Merging it
tags the release and bumps `galaxy.yml`, and the `publish-galaxy` job in CI builds the collection
and publishes it to
[Ansible Galaxy](https://galaxy.ansible.com/ui/repo/published/meysam81/general/) with the
repository's `ANSIBLE_GALAXY_TOKEN` secret. Nobody tags by hand.

## License

By contributing you agree that your work is licensed under the [Apache-2.0](LICENSE) license.

#!/bin/sh
# Runs the dovecot role's user validation (tasks/validate-users.yml) on this
# machine and checks that no password_hash reaches the output, whether the
# entries pass or fail, and that a refused entry is still named.
# Run: tests/dovecot-validate-users.test.sh (needs ansible; no root).
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

cat > "$work/play.yml" << 'PLAY'
- name: Dovecot | validate users
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: The role's validation
      ansible.builtin.include_role:
        name: dovecot
        tasks_from: validate-users.yml
PLAY

users() {
  printf '{"dovecot_users": [
    {"name": "a@example.com", "password_hash": "{SHA512-CRYPT}MARKERaaaa"},
    {"name": "b@example.com", "password_hash": "%s"}]}\n' "$1" > "$work/users.json"
}

fail=0
# check <name> <verbosity> <expected: pass|refuse>
check() {
  rc=0
  ANSIBLE_ROLES_PATH="$root/roles" ANSIBLE_VERBOSITY="$2" ANSIBLE_NOCOLOR=1 \
    ansible-playbook -i localhost, "$work/play.yml" -e "@$work/users.json" \
    > "$work/out" 2>&1 || rc=$?
  msg=
  case "$3" in
    pass) [ "$rc" -eq 0 ] || msg="exit $rc, expected 0" ;;
    refuse)
      if [ "$rc" -eq 0 ]; then
        msg="a bad entry passed"
      elif ! grep -q 'dovecot_users\[1\] (b@example.com)' "$work/out"; then
        msg="the refused entry is not named"
      fi
      ;;
  esac
  if grep -q MARKER "$work/out"; then msg="a password_hash is in the output"; fi
  if [ -n "$msg" ]; then
    echo "FAIL $1 (verbosity $2): $msg"
    fail=1
  else
    echo "ok   $1 (verbosity $2)"
  fi
}

for v in 0 2; do
  users '{SHA512-CRYPT}MARKERbbbb'
  check "valid entries" "$v" pass
  users 'plaintextMARKER'
  check "a hash with no scheme" "$v" refuse
done

exit "$fail"

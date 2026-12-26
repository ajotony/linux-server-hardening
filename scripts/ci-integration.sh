#!/usr/bin/env bash
# Hardens THIS machine. Run it only on a disposable CI runner or test VM.
set -euo pipefail

[ "${CI:-}" = "true" ] || { echo "Refusing to run: this modifies the local machine (CI=true required)."; exit 1; }

ssh-keygen -q -t ed25519 -N '' -f "$RUNNER_TEMP/ci_key"
export ADMIN_SSH_PUBLIC_KEY_FILE="$RUNNER_TEMP/ci_key.pub"
export SSH_ALLOWED_SOURCE_CIDR="203.0.113.10/32"
export PATH="$RUNNER_TEMP/venv/bin:$PATH"

# The GitHub runner user ships in the docker group, which DOCKER-04 rejects.
sudo gpasswd -d "$(id -un)" docker >/dev/null 2>&1 || true

run() {
  ansible-playbook -i 'localhost,' -c local \
    -e "server_hostname=$(hostname) docker_enabled=true ansible_python_interpreter=/usr/bin/python3" \
    -e '{"linux_target": "all"}' "playbooks/$1.yml"
}

run site
run site | tee "$RUNNER_TEMP/second-run.log"
grep -Eq 'changed=0 +unreachable=0 +failed=0' "$RUNNER_TEMP/second-run.log" \
  || { echo "The second run was not idempotent."; exit 1; }
run audit

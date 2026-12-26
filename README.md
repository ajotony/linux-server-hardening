# Linux Server Hardening & Compliance Automation

[![Ansible CI](https://github.com/ajotony/linux-server-hardening/actions/workflows/ansible-ci.yml/badge.svg)](https://github.com/ajotony/linux-server-hardening/actions/workflows/ansible-ci.yml)

Ansible that hardens Debian and Ubuntu servers, audits the result control by control, and fixes drift.

```mermaid
flowchart LR
    A[Fresh server] --> B[site.yml<br/>harden]
    B --> C[audit.yml<br/>check each control]
    C -->|all pass| D[Compliant]
    C -->|drift found| E[remediate.yml]
    E --> C
```

## What it configures

| Area | What it does |
|---|---|
| Access | Dedicated admin user, key-only SSH, no root login, validated sudo policy |
| Firewall | UFW: deny inbound, SSH only from your management network |
| Kernel | Five network sysctl settings |
| Fail2ban | Bans repeated SSH login failures |
| Docker (optional) | Log rotation, no privilege escalation, localhost binding on the default network |
| Baseline | Hostname, Chrony time sync, standard packages |

The audit reports up to 22 controls and saves a JSON report per host. See [Compliance](docs/compliance.md).

## Quick start

Needs Ansible Core 2.17 on your machine, and a server you can already reach over SSH with sudo.

```bash
ansible-galaxy collection install -r requirements.yml

export DEBIAN_LAB_HOST=<server ip>
export UBUNTU_LAB_HOST=<server ip>
export SSH_ALLOWED_SOURCE_CIDR=<your ip>/32
export ADMIN_SSH_PUBLIC_KEY_FILE=~/.ssh/id_ed25519.pub

ansible-playbook playbooks/audit.yml --limit debian-lab      # before: expect failures
ansible-playbook playbooks/site.yml --limit debian-lab       # harden
ansible-playbook playbooks/audit.yml --limit debian-lab      # after
```

> Test on a disposable server first and keep console access.

The audit exits with an error when any control fails, so it can gate a pipeline.

## Configuration

The policy lives in one file, [`playbooks/group_vars/all.yml`](playbooks/group_vars/all.yml), which both the
configuration roles and the audit read. Override it per host in the inventory:

```yaml
docker_enabled: true          # install and harden Docker
fail2ban_enabled: false       # turn Fail2ban off
firewall_allowed_ports:
  - {port: 443, proto: tcp}
```

## Design decisions

- **No lockouts.** SSH is allowed through UFW before UFW is enabled. Password login is only disabled after the
  admin's key is confirmed. An invalid SSH change is rolled back and SSH is not reloaded.
- **Fail closed.** The run stops if the management network is unset, because an empty value would open SSH to
  everyone.
- **One source of truth.** Configuration and audit share the same values, so they cannot disagree.
- **IP forwarding is off, except on Docker hosts.** A normal server should not route traffic. Containers need
  it, so the value follows `docker_enabled`.
- **Docker and UFW.** Docker writes its own firewall rules, so UFW does not protect published ports. On the
  default network they bind to `127.0.0.1`; Compose networks do not inherit this, so name the address there.
- **No automatic `docker` group.** Membership is equivalent to root.

## Testing

CI lints the code, applies the baseline to a throwaway runner with Docker enabled, applies it again to confirm
nothing changes, then runs the audit. It deploys nothing.

## Limitations

- A passing audit shows only that these checks passed at that moment. It is not a certification.
- Changing the SSH port is not supported.
- Firewall rules added outside Ansible are not removed (the audit flags extra SSH rules).
- Monitoring, patch management and provisioning are out of scope.

## Documentation

[Architecture](docs/architecture.md) · [Deployment](docs/deployment.md) · [Compliance](docs/compliance.md) ·
[Security](docs/security.md) · [Recovery](docs/recovery.md)

## Licence

[MIT](LICENSE). Copyright (c) 2026 Anthony Ajibola-Ajo

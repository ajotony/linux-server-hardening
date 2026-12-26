# Deployment Guide

## Overview

This guide describes how to prepare the Ansible control node, configure managed server inventories, and execute the Linux hardening framework.

## Requirements

### Control Node

- Linux operating system.
- Python 3.
- Ansible Core 2.17.14.
- OpenSSH client.
- Git.
- Network access to managed servers.

### Managed Servers

- Debian or Ubuntu.
- SSH service enabled.
- Python 3.
- Administrative account with sudo privileges.

## Installation

Clone the repository:

```bash
git clone <REPOSITORY_URL>
cd linux-server-hardening
```

Create a Python virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
```

Install dependencies:

```bash
pip install ansible-core==2.17.14 yamllint ansible-lint
```

Install Ansible collections:

```bash
ansible-galaxy collection install -r requirements.yml
```

## Environment Configuration

Supply the following local environment variables:

```bash
export DEBIAN_LAB_HOST="DEBIAN_SERVER_IP"
export UBUNTU_LAB_HOST="UBUNTU_SERVER_IP"
export SSH_ALLOWED_SOURCE_CIDR="MANAGEMENT_IP/32"
export ADMIN_SSH_PUBLIC_KEY_FILE="$HOME/.ssh/YOUR_PUBLIC_KEY.pub"
export ANSIBLE_PRIVATE_KEY_FILE="$HOME/.ssh/YOUR_PRIVATE_KEY"
```

Do not commit real server addresses, private keys, or sensitive credentials.

## Inventory Validation

Inspect the inventory:

```bash
ansible-inventory --list
```

Test connectivity:

```bash
ansible linux_servers -m ping
```

## Configuration Deployment

Apply the complete baseline:

```bash
ansible-playbook playbooks/site.yml
```

Individual configuration playbooks are also available:

```bash
ansible-playbook playbooks/users.yml
ansible-playbook playbooks/ssh-hardening.yml
ansible-playbook playbooks/hostname.yml
ansible-playbook playbooks/time-sync.yml
ansible-playbook playbooks/packages.yml
ansible-playbook playbooks/firewall.yml
ansible-playbook playbooks/docker.yml
ansible-playbook playbooks/fail2ban.yml
```

## Compliance Auditing

```bash
ansible-playbook playbooks/audit.yml
```

## Configuration Remediation

```bash
ansible-playbook playbooks/remediate.yml
```

## Targeted Execution

Use `--limit` to restrict execution:

```bash
ansible-playbook playbooks/audit.yml --limit debian-lab
```

## Operational Precautions

- Verify SSH connectivity before deployment.
- Confirm the approved management CIDR.
- Verify upstream firewall and security group rules.
- Test SSH and firewall changes against staging first.
- Maintain an alternative recovery method.
- Review changes before applying them to production.

## Environment Separation

Staging and production should maintain separate inventories and environment-specific variables.

Production credentials must not be reused in staging, and production deployment should follow an approved change process.

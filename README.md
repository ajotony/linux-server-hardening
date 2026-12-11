# Linux Server Hardening & Compliance Automation

An Ansible-based framework for automating Linux server configuration, security hardening, compliance auditing, and configuration drift remediation across Debian and Ubuntu environments.

## Overview

This project establishes a consistent Linux security baseline through reusable Ansible roles and playbooks.

It automates administrative access management, SSH hardening, firewall configuration, kernel security settings, package management, and time synchronization.

It also provides automated compliance checks and remediation capabilities to identify and correct configuration drift.

## Objectives

- Standardize Linux server configurations.
- Automate security hardening across managed servers.
- Enforce secure SSH and administrative access.
- Implement host-based firewall and kernel security controls.
- Audit servers against defined security baselines.
- Detect and remediate configuration drift.
- Integrate automated configuration validation into CI.

## Architecture

The framework uses an Ansible control-node architecture.

| Component | Responsibility |
|---|---|
| Ansible Control Node | Executes configuration and audit playbooks |
| Managed Servers | Debian and Ubuntu Linux systems |
| Ansible Roles | Reusable configuration and security tasks |
| Inventory | Environment-specific host configuration |
| Compliance Role | Evaluates implemented security controls |
| GitHub | Version-controlled source of truth |
| GitHub Actions | Automated CI validation |

GitHub Actions validates configuration changes, while Ansible executes configuration management and compliance operations from the control node.

## Technology Stack

- **Operating Systems:** Debian, Ubuntu
- **Automation:** Ansible Core 2.17.14
- **Security:** OpenSSH, UFW, Linux sysctl
- **Time Synchronization:** Chrony
- **Version Control:** Git and GitHub
- **CI:** GitHub Actions
- **Validation:** yamllint, Ansible syntax checks

## Repository Structure

```text
linux-server-hardening/
├── .github/workflows/
├── docs/
├── inventory/
│   ├── staging/
│   └── production/
├── playbooks/
├── roles/
├── requirements.yml
├── ansible.cfg
├── .gitignore
├── .yamllint
├── LICENSE
└── README.md
```

## Prerequisites

**Control Node**
- Linux operating system
- Python 3
- Ansible Core 2.17.14
- OpenSSH client
- Git

**Managed Nodes**
- Debian or Ubuntu
- SSH access
- Python 3
- Administrative account with sudo privileges

## Installation

Clone the repository:

```bash
git clone <REPOSITORY_URL>
cd linux-server-hardening
```

Install Ansible and validation dependencies:

```bash
python3 -m venv .venv
source .venv/bin/activate

pip install ansible-core==2.17.14 yamllint ansible-lint
```

Install required collections:

```bash
ansible-galaxy collection install -r requirements.yml
```

## Configuration

Configure the appropriate environment inventory and supply the required server addresses, SSH management CIDR, and key paths through local environment variables.

Example:

```bash
export DEBIAN_LAB_HOST="DEBIAN_SERVER_IP"
export UBUNTU_LAB_HOST="UBUNTU_SERVER_IP"
export SSH_ALLOWED_SOURCE_CIDR="MANAGEMENT_IP/32"
export ADMIN_SSH_PUBLIC_KEY_FILE="$HOME/.ssh/id_ed25519.pub"
export ANSIBLE_PRIVATE_KEY_FILE="$HOME/.ssh/id_ed25519"
```

Do not commit private keys, plaintext credentials, or environment-specific secrets.

Use Ansible Vault to protect sensitive variables.

## Usage

Test connectivity:

```bash
ansible linux_servers -m ping
```

Apply the complete configuration baseline:

```bash
ansible-playbook playbooks/site.yml
```

Run compliance auditing:

```bash
ansible-playbook playbooks/audit.yml
```

Remediate configuration drift:

```bash
ansible-playbook playbooks/remediate.yml
```

Target a specific server:

```bash
ansible-playbook playbooks/audit.yml --limit debian-lab
```

## Compliance Controls

The framework implements 15 security controls across four categories:

| Category | Controls |
|---|---|
| SSH Security | 3 |
| Administrative Access | 3 |
| Firewall | 3 |
| Time Synchronization | 1 |
| Kernel Security | 5 |

Compliance results are generated through the compliance role and can be retained as JSON reports.

See [Compliance Documentation](docs/compliance.md) for the full control definitions.

## Continuous Integration

GitHub Actions automatically validates changes submitted to the `main` branch through pushes and pull requests.

The current workflow performs:

- Ansible dependency installation.
- YAML linting.
- Ansible playbook syntax validation.

The GitHub repository serves as the source of truth for approved configuration. GitHub Actions enforces automated validation, while actual server configuration is executed through the Ansible control node.

CI validation does not constitute runtime testing or production deployment.

## Security

- Restrict SSH access to approved management networks.
- Disable direct root SSH access.
- Use SSH public-key authentication.
- Protect private keys and sensitive credentials.
- Encrypt sensitive Ansible variables using Ansible Vault.
- Test firewall and SSH changes in staging.
- Maintain a recovery path before applying remote access changes.

## Documentation

- [Architecture](docs/architecture.md)
- [Deployment](docs/deployment.md)
- [Compliance](docs/compliance.md)
- [Security](docs/security.md)
- [Recovery](docs/recovery.md)

## Project Status

The framework has been implemented and validated against the Debian lab environment, with all 15 implemented compliance controls passing.

Ubuntu runtime validation remains pending successful connectivity and testing.

## License

Released under the [MIT License](LICENSE).

Copyright (c) 2026 Anthony Ajibola-Ajo
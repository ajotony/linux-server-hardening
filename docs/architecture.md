# Architecture

## Overview

The Linux Server Hardening and Compliance Automation framework uses Ansible to manage configuration across Debian and Ubuntu Linux servers.

It follows a control-node architecture in which a centralized Ansible control node connects to managed servers over SSH.

## Architecture Components

| Component | Responsibility |
|---|---|
| Ansible Control Node | Executes playbooks and manages remote systems |
| Inventory | Defines managed hosts and environment variables |
| Ansible Roles | Encapsulate reusable configuration tasks |
| Playbooks | Orchestrate configuration and auditing operations |
| Managed Nodes | Debian and Ubuntu Linux servers |
| Compliance Role | Evaluates implemented security controls |
| GitHub | Stores approved configuration and project history |
| GitHub Actions | Validates repository changes |

## Execution Architecture

1. Configuration is maintained in GitHub.
2. Engineers create and submit changes through Git.
3. GitHub Actions validates YAML and Ansible syntax.
4. Approved configuration is merged into the main branch.
5. The Ansible control node retrieves the approved configuration.
6. Playbooks execute against the selected managed servers.
7. Compliance auditing evaluates the resulting server state.

## Role Responsibilities

| Role | Responsibility |
|---|---|
| users | Administrative account and SSH public-key management |
| ssh_hardening | SSH security configuration |
| hostname | Hostname configuration |
| packages | Baseline package installation |
| time_sync | Chrony configuration |
| firewall | UFW and kernel security configuration |
| docker | Optional Docker installation and daemon hardening |
| fail2ban | SSH brute-force protection |
| compliance | Security control auditing and reporting |

## Network and Access Model

The control node communicates with managed servers over SSH.

Privilege escalation uses sudo to perform administrative operations.

SSH access should be restricted to approved management networks through both host-level firewall rules and upstream network security controls.

## Design Principles

- Reusable configuration through Ansible roles.
- Separation of inventory and configuration logic.
- Environment-specific configuration.
- Idempotent configuration management.
- Centralized version control.
- Automated validation before configuration changes are approved.
- Explicit security and recovery considerations.

## CI/CD Responsibility

GitHub Actions currently provides continuous integration validation. It does not perform remote server deployment.

The Ansible control node remains responsible for executing configuration, auditing and remediation playbooks.

# Recovery and Troubleshooting

## Overview

This document describes recovery considerations for common failures during Linux server configuration and hardening.

## SSH Connectivity Failure

Possible causes:

- Incorrect target IP or DNS resolution.
- SSH service stopped.
- Incorrect SSH username or private key.
- Incorrect SSH permissions.
- Host firewall blocking the management source.
- Cloud security group or upstream firewall restrictions.

Initial checks from the control node:

```bash
ssh -vvv USER@SERVER_IP
```

Check Ansible connectivity:

```bash
ansible linux_servers -m ping -vvv
```

## Firewall Lockout

A firewall configuration that excludes the management source can prevent remote SSH access.

Recovery should use an approved alternative access path, such as:

- Cloud provider console.
- Serial console.
- Out-of-band management.
- Recovery environment.

Inspect firewall rules:

```bash
sudo ufw status numbered
```

Restore only the required management access after confirming the correct source CIDR.

Do not disable firewall protection indiscriminately.

## SSH Configuration Failure

Validate the SSH daemon configuration:

```bash
sudo sshd -t
```

Inspect service status:

```bash
sudo systemctl status ssh
```

If SSH configuration is invalid, use console or recovery access to correct the configuration before restarting the service.

## Ansible Execution Failure

Run playbooks with additional verbosity:

```bash
ansible-playbook playbooks/site.yml -vvv
```

Check:

- Inventory resolution.
- SSH connectivity.
- Privilege escalation.
- Required collections.
- Target operating system compatibility.
- Variable definitions.

## Configuration Drift

Run the compliance audit:

```bash
ansible-playbook playbooks/audit.yml
```

Review failed controls before remediation:

```bash
ansible-playbook playbooks/remediate.yml
```

Run the audit again to verify the result.

## Cloud-Level Recovery

If a managed server becomes inaccessible, investigate the cloud networking and operating system independently.

Check:

- Instance state.
- Public or private IP assignment.
- Security group rules.
- Network ACLs and routing.
- Operating system firewall.
- SSH service health.
- Boot and system logs.

## Recovery Principle

Always preserve an alternative access path before modifying SSH or firewall settings on a remote production server.

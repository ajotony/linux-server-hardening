# Security Considerations

## Overview

Security is a core requirement of the Linux hardening framework.

The project applies security controls through Ansible while maintaining separation between configuration, credentials, and execution environments.

## SSH Security

The framework enforces:

- Disabled direct root SSH login.
- Disabled SSH password authentication.
- Enabled public-key authentication.
- Restricted management source access.

Private SSH keys must remain on authorized control nodes or approved secret-management systems.

## Administrative Access

The framework manages a dedicated administrative account and its sudo privileges.

Administrative access should follow least-privilege principles.

The admin account has passwordless sudo so that Ansible can run unattended. Set `admin_sudo_passwordless: false`
if your policy forbids it; ACCESS-03 will then fail by design.

## Firewall Security

UFW is used to enforce host-based network access policies.

The baseline includes:

- Active firewall.
- Default inbound deny.
- Explicit SSH management access.

Upstream cloud security groups and network firewalls should provide additional access restrictions.

## Kernel Security

The firewall role also applies defined kernel security parameters through sysctl.

Expected values should be reviewed against operating system compatibility and application requirements before production deployment.

## Secrets Management

Sensitive variables should be protected using Ansible Vault.

Never commit:

- Private SSH keys.
- Plaintext passwords.
- API tokens.
- Cloud credentials.
- Vault password files.
- Unencrypted environment secrets.

Environment-specific values should be supplied through secure local configuration or an approved secret-management platform.

## Docker and Fail2ban

Docker is opt-in. Published ports bypass UFW, so on the default bridge network they bind to
`127.0.0.1` (Compose networks need the address written in the port mapping), and no account is added to
the `docker` group. Fail2ban watches SSH and never bans the management network.

## GitHub Security

The repository should use:

- Protected main branch.
- Pull request reviews.
- Required CI checks.
- Restricted repository access.
- GitHub Secrets for any future automated deployment credentials.

GitHub Actions should receive only the permissions required by its workflow.

## Operational Security

Before applying security changes:

1. Verify the target environment.
2. Review configuration changes.
3. Confirm management network access.
4. Test in staging.
5. Maintain a recovery path.
6. Audit the resulting configuration.

## Security Limitations

The implemented controls provide a defined Linux security baseline.

They do not replace vulnerability management, patch management, endpoint detection, network monitoring, penetration testing, or a comprehensive security assessment.

# Compliance and Security Controls

## Overview

The compliance role evaluates managed Debian and Ubuntu servers against 15 defined security controls.

The audit checks the effective SSH configuration, administrative access, UFW firewall state, Chrony service status, and kernel network security parameters.

## Implemented Controls

### SSH Security

| Control | Requirement |
|---|---|
| SSH-01 | Root SSH login is disabled (`PermitRootLogin no`) |
| SSH-02 | SSH password authentication is disabled (`PasswordAuthentication no`) |
| SSH-03 | SSH public-key authentication is enabled (`PubkeyAuthentication yes`) |

The audit evaluates the effective SSH configuration using `sshd -T`.

### Administrative Access

| Control | Requirement |
|---|---|
| ACCESS-01 | Configured administrative user exists |
| ACCESS-02 | Administrative user belongs to the `sudo` group |
| ACCESS-03 | Administrative user can execute sudo non-interactively |

### Firewall

| Control | Requirement |
|---|---|
| FW-01 | UFW firewall is active |
| FW-02 | Default inbound firewall policy is deny |
| FW-03 | Configured SSH management source appears in UFW status |

The firewall role permits SSH from the configured management CIDR and applies a default inbound deny policy.

**FW-03 limitation:** The current audit checks whether the approved management source appears in UFW output. It does not independently prove that no broader SSH allow rule exists.

### Time Synchronization

| Control | Requirement |
|---|---|
| TIME-01 | Chrony service is running |

### Kernel Security

The following kernel network parameters are enforced through the firewall role:

| Control | Parameter | Expected value |
|---|---|---|
| KERNEL-01 | `net.ipv4.ip_forward` | `0` |
| KERNEL-02 | `net.ipv4.tcp_syncookies` | `1` |
| KERNEL-03 | `net.ipv4.conf.all.accept_redirects` | `0` |
| KERNEL-04 | `net.ipv4.conf.default.accept_redirects` | `0` |
| KERNEL-05 | `net.ipv4.conf.all.send_redirects` | `0` |

The values are persisted in:

`/etc/sysctl.d/99-ansible-network-hardening.conf`

## Audit Execution

Run the complete compliance audit:

```bash
ansible-playbook playbooks/audit.yml
```

Target one server:

```bash
ansible-playbook playbooks/audit.yml --limit debian-lab
```

## Audit Results

The compliance role reports:

- Passed controls.
- Failed controls.
- Total controls evaluated.
- Overall audit result.

JSON reports are generated under:

`reports/compliance/`

The audit can be configured to fail when controls do not pass.

## Remediation

Run the remediation playbook:

```bash
ansible-playbook playbooks/remediate.yml
```

After remediation, execute the compliance audit again to verify the resulting configuration.

## Limitations

A passing audit confirms only that the implemented checks passed at the time of execution.

It does not establish complete regulatory compliance or replace vulnerability assessments, penetration testing, or broader security reviews.

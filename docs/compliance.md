# Compliance and Security Controls

## Overview

The compliance role evaluates managed Debian and Ubuntu servers against the security controls below.

The audit checks the effective SSH configuration, administrative access, UFW firewall state, Chrony service status, and kernel network security parameters.

## Implemented Controls

| Control | Requirement | Why it matters |
|---|---|---|
| SSH-01 | Root SSH login disabled | Forces named accounts and sudo |
| SSH-02 | Password authentication disabled | Stops password guessing |
| SSH-03 | Public-key authentication enabled | The remaining way in |
| SSH-04 | X11 forwarding disabled | Servers do not need it |
| SSH-05 | Authentication attempts limited to 4 | Slows guessing per connection |
| ACCESS-01 | Admin user exists | A known account for operations |
| ACCESS-02 | Admin user is in `sudo` | Privilege comes from sudo, not root login |
| ACCESS-03 | Admin user has non-interactive sudo | Unattended runs work |
| FW-01 | UFW active | Host-level filtering |
| FW-02 | Inbound denied by default | Only approved traffic gets in |
| FW-03 | Every SSH allow rule (IPv4 and IPv6) is limited to the approved source | SSH is not open to the internet |
| TIME-01 | Chrony running | Accurate logs and certificates |
| KERNEL-01 | `net.ipv4.ip_forward` is `0` (`1` on Docker hosts) | A server should not route between networks |
| KERNEL-02 | `net.ipv4.tcp_syncookies` is `1` | Resists SYN floods |
| KERNEL-03 | `net.ipv4.conf.all.accept_redirects` is `0` | Ignores route changes from the network |
| KERNEL-04 | `net.ipv4.conf.default.accept_redirects` is `0` | Same, for new interfaces |
| KERNEL-05 | `net.ipv4.conf.all.send_redirects` is `0` | Not a router |
| F2B-01 | Fail2ban SSH jail active | Bans repeated failures |
| DOCKER-01 | Docker daemon running | Only when `docker_enabled` |
| DOCKER-02 | `no-new-privileges` set | Limits escalation inside containers |
| DOCKER-03 | Default-network ports bind to `127.0.0.1` | UFW does not filter Docker ports |
| DOCKER-04 | `docker` group is empty | Membership is equivalent to root |

The count depends on which components are enabled: 18 with the defaults, 22 with Docker enabled and
17 with Fail2ban disabled and Docker off. DOCKER-02 and DOCKER-03 read `daemon.json`, not the running daemon.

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

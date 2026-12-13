# Iron-Infra

[![IaC Security CI](https://github.com/Pratikchandrathakur/Iron-Infra/actions/workflows/ci.yml/badge.svg)](https://github.com/Pratikchandrathakur/Iron-Infra/actions/workflows/ci.yml)
[![Terraform](https://img.shields.io/badge/Terraform-%E2%89%A51.6-7B42BC?logo=terraform&logoColor=white)](terraform/)
[![Ansible](https://img.shields.io/badge/Ansible-hardening_role-EE0000?logo=ansible&logoColor=white)](ansible/)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-restricted_baseline-326CE5?logo=kubernetes&logoColor=white)](kubernetes/)
[![Scanned: Checkov](https://img.shields.io/badge/scanned-Checkov-4B32C3)](https://www.checkov.io/)

**Infrastructure-as-code blueprints for hardened Linux servers and Kubernetes clusters.** Secure defaults are built in rather than bolted on: no SSH open to the internet, IMDSv2 only, encrypted disks and logs, default-deny networking. Every change is checked in CI before it lands.

---

## What's inside

```text
Iron-Infra/
├── terraform/aws-hardened-vps/   # AWS VPC + hardened Ubuntu 24.04 VPS
├── ansible/                      # "hardening" role for any Ubuntu 22.04/24.04 server
├── kubernetes/baseline/          # Restricted namespace, default-deny network policies, quotas
└── .github/workflows/ci.yml      # fmt, validate, Checkov, ansible-lint, kubeconform
```

### 1. Terraform: hardened VPS on AWS (`terraform/aws-hardened-vps`)

| Control | How |
|---|---|
| No open SSH | Access is through **AWS Systems Manager Session Manager**. Port 22 is closed unless you list your own CIDRs in `ssh_allowed_cidrs`, and `0.0.0.0/0` is rejected by validation. |
| Metadata protection | **IMDSv2 required**, hop limit 1 (blocks SSRF-style credential theft) |
| Encryption | Encrypted gp3 root volume; VPC flow logs encrypted with a customer-managed **KMS key with rotation** |
| Network | Dedicated VPC, locked-down default security group, HTTPS-only ingress, egress limited to ports 80/443, no auto-assigned public IPs (Elastic IP only) |
| Audit | VPC flow logs for all traffic, kept 365 days by default; detailed monitoring on |
| Least privilege | Instance role has only `AmazonSSMManagedInstanceCore`; flow-log role can only write to its own log group |

```bash
cd terraform/aws-hardened-vps
cp terraform.tfvars.example terraform.tfvars   # adjust region, size, AZ
terraform init
terraform plan
terraform apply

# Connect without SSH:
aws ssm start-session --target "$(terraform output -raw instance_id)"
```

### 2. Ansible: server hardening role (`ansible/`)

Works on any Ubuntu 22.04/24.04 host, on AWS or any other provider.

- **SSH:** no root login, keys only, no password or keyboard-interactive auth, no forwarding, `MaxAuthTries 3`, optional `AllowUsers`. The config is validated with `sshd -t` before it is applied, so a bad change can't lock you out.
- **Firewall:** UFW denies incoming traffic by default, rate-limits SSH and opens only the ports you list.
- **Brute-force protection:** fail2ban jail for SSH.
- **Kernel/network sysctl:** no ICMP redirects or source routing, reverse-path filtering, SYN cookies, `kptr_restrict`, `dmesg_restrict`, full ASLR, protected links.
- **Patching & auditing:** unattended security upgrades, auditd and AppArmor enabled.

```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
cp inventory.example.ini inventory.ini   # add your server(s)
ansible-playbook site.yml
```

Tune it in `roles/hardening/defaults/main.yml`, for example `hardening_open_tcp_ports` or `hardening_ssh_allow_users`.

### 3. Kubernetes baseline (`kubernetes/baseline`)

```bash
kubectl apply -f kubernetes/baseline/
```

- `apps` namespace enforcing the **restricted Pod Security Standard** (no root, no privilege escalation, no host access)
- **Default-deny** ingress and egress `NetworkPolicy`, with only DNS to kube-dns allowed
- `LimitRange` and `ResourceQuota` so no workload runs unbounded

## CI checks

Every push and pull request runs:

| Job | Checks |
|---|---|
| Terraform | `terraform fmt -check`, `init -backend=false`, `validate` |
| Checkov | Misconfiguration scan of Terraform and Kubernetes; results go to **Security → Code scanning** |
| Ansible | `ansible-lint --profile production`, playbook syntax check |
| Kubernetes | `kubeconform -strict` schema validation, `yamllint` |

## Roadmap

- [x] Hardened AWS VPS (Terraform) with SSM-only access, IMDSv2, KMS-encrypted flow logs
- [x] Ubuntu hardening role (Ansible)
- [x] Kubernetes namespace baseline (Pod Security, default-deny, quotas)
- [ ] Hardened k3s/kubeadm cluster provisioning (Terraform + Ansible)
- [ ] CIS benchmark verification (`kube-bench`, Lynis) in CI
- [ ] Remote Terraform state (S3 + DynamoDB locking, encrypted)

## Related projects

- [AuditBot](https://github.com/Pratikchandrathakur/AuditBot): secret scanner, AI-agent guardrails, and `sshd_config` / AWS posture auditing
- [Secure-Pipeline-Demo](https://github.com/Pratikchandrathakur/Secure-Pipeline-Demo): shift-left CI/CD with secret detection, SAST and signed artifacts

## License

[Apache-2.0](LICENSE)

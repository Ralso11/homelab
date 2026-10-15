# Homelab documentation

Guides for rebuilding and understanding the homelab. They describe what is **in this repository**.
Parts that were done on the server but never saved here are listed in
[rebuild-plan.md](rebuild-plan.md#not-captured-in-this-repository-yet) so they can be written up
when the server is back.

| Guide | What it covers |
|---|---|
| [docker-stacks.md](docker-stacks.md) | The Docker Compose stacks (Gitea, monitoring, Nginx Proxy Manager, Uptime Kuma) and Portainer |
| [ansible.md](ansible.md) | The two playbooks and how to run them |
| [kubernetes.md](kubernetes.md) | The k3s manifests (nginx demo, Vaultwarden) and what to document next |
| [terraform-and-cicd.md](terraform-and-cicd.md) | Terraform for Proxmox VMs, credentials handling, and the Gitea Actions workflow |
| [rebuild-plan.md](rebuild-plan.md) | Step-by-step plan to rebuild on new hardware, with a credentials checklist |
| [../tailscale/README.md](../tailscale/README.md) | Remote access design |
| [../n8n/workflows/README.md](../n8n/workflows/README.md) | Monitoring workflows and alert thresholds |

Rules used in all guides:
- No real IP addresses, passwords, tokens or chat IDs in this repository.
- Every secret lives in a password manager and is passed in at run time.
- Commands marked **Reference** are standard commands for the rebuild, not a record of the original build.

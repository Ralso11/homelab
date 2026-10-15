# Homelab

A self-hosted DevOps learning environment on a single Proxmox server: virtual machines, Docker services,
a small Kubernetes (k3s) cluster, GitOps with ArgoCD, infrastructure as code with Terraform and Ansible,
secure remote access with Tailscale, and automated monitoring with Telegram alerts.

Everything here is documented so it can be rebuilt. Real IP addresses and credentials are intentionally
not part of this public repository.

## Architecture

```mermaid
flowchart TB
    ADM["Admin laptop<br/>(anywhere)"] -->|"Tailscale mesh VPN"| SR
    subgraph HW["Proxmox VE host (Dell Precision T1700)"]
        subgraph DOCKER["VM: Docker host"]
            SR["Tailscale subnet router"]
            DK["Docker Compose stacks<br/>Portainer, Uptime Kuma, Nginx Proxy Manager,<br/>Gitea, Grafana, Prometheus, Homarr, n8n"]
        end
        subgraph K3S["VMs: k3s cluster"]
            KM["k3s-master<br/>control plane, ArgoCD"]
            KW["k3s-worker"]
        end
    end
    KM --- KW
    DK -->|"n8n workflows: SSH health checks"| KM
    DK -->|"alerts"| TG["Telegram bot"]
    TF["Terraform<br/>(bpg/proxmox provider)"] -->|"creates VMs"| HW
    AN["Ansible"] -->|"configures hosts"| DOCKER
    GIT["Git repository"] -->|"GitOps"| KM
```

## Hardware
| Component | Details |
|---|---|
| CPU | Intel Xeon E3-1241 v3 (4 cores / 8 threads) |
| RAM | 16 GB DDR3 |
| GPU | NVIDIA Quadro K2200 |
| Storage | 238 GB SSD |
| Hypervisor | Proxmox VE |

## Virtual machines
| VM | Role |
|---|---|
| Docker host (Debian) | Docker services and Tailscale subnet router |
| k3s-master (Debian) | Kubernetes control plane |
| k3s-worker (Debian) | Kubernetes worker node |

## Docker services
| Service | Purpose |
|---|---|
| Portainer | Docker management UI |
| Uptime Kuma | Service uptime monitoring |
| Nginx Proxy Manager | Reverse proxy |
| Gitea | Self-hosted Git server (with Gitea Actions) |
| Grafana | Metrics dashboards |
| Prometheus | Metrics database |
| Node Exporter | Host hardware metrics |
| Homarr | Service dashboard |
| n8n | Automation and monitoring alerts |

## Kubernetes (k3s)
| Service | Purpose |
|---|---|
| ArgoCD | GitOps controller |
| Gitea | Git server running on Kubernetes |
| Vaultwarden | Self-hosted password manager |
| Test web app | nginx deployment and service for experiments |

## Remote access
- Tailscale mesh VPN on all machines.
- The Docker host is a **subnet router** that advertises the home LAN to the tailnet.
- Services stay reachable from anywhere with their normal local addresses.
- No ports are forwarded on the router. See [tailscale/](tailscale/README.md).

## Monitoring and alerting
- Grafana and Prometheus for metrics, Uptime Kuma for availability.
- Three n8n workflows send Telegram alerts: system health (CPU, RAM, disk, container count),
  k3s master health and k3s worker health. See [n8n/workflows/](n8n/workflows/README.md).

## Infrastructure as code
- **Terraform** (`bpg/proxmox` provider) defines the VMs. Credentials come from environment variables,
  never from the repository (see `terraform/variables.tf`).
- **Ansible** installs Docker and deploys the stacks.
- **Gitea Actions** workflow in `.gitea/workflows/`. It is currently a dry run that lists the manifests
  that would be deployed; real deployment is done by ArgoCD.

## Repository structure
```
stacks/        Docker Compose files for each service
ansible/       inventory and playbooks
kubernetes/    manifests (nginx demo, Vaultwarden)
terraform/     Proxmox VM definitions
n8n/           documentation of the monitoring workflows
tailscale/     network configuration notes
.gitea/        CI workflow
```

## Documentation
Step-by-step guides are in [docs/](docs/README.md): Docker stacks, Ansible, Kubernetes,
Terraform and CI/CD, and a [rebuild plan](docs/rebuild-plan.md) with a credentials checklist.

## Security notes
- Secrets are kept in a password manager (KeePassXC) and passed in at run time.
- `.gitignore` excludes Terraform state, `*.tfvars`, runner registration files and backups.
- Lesson learned: an earlier version of this repository contained a hard-coded credential. It was removed
  and the credential has to be treated as compromised, so the server rebuild uses new ones.

## Roadmap
- [ ] Rebuild on new hardware, fully from code, with new credentials.
- [x] Document the Docker stacks, Ansible, Kubernetes manifests and Terraform/CI (see docs/).
- [ ] Capture ArgoCD, Helm and Ingress details during the rebuild.
- [ ] Write the Tailscale setup up step by step.
- [ ] Add backups and a restore test.

## Tools and technologies
Proxmox VE, Docker and Docker Compose, Kubernetes (k3s), Helm, ArgoCD, Ansible, Terraform, Tailscale,
Grafana, Prometheus, n8n, Gitea, Nginx Proxy Manager.

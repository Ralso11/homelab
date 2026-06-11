# Homelab Infrastructure

Personal homelab running on Proxmox VE with Docker, Kubernetes, Ansible, Terraform, ArgoCD, Tailscale, and automated monitoring.

## Hardware
- CPU: Intel Xeon E3-1241 v3 (4 cores / 8 threads)
- RAM: 16 GB DDR3
- GPU: NVIDIA Quadro K2200
- Storage: 238 GB SSD
- Proxmox: https://10.43.115.60:8006

## Virtual Machines
| VM | IP | Tailscale IP | Purpose |
|----|----|----|---|
| razvan | 10.43.115.56 | 100.65.79.112 | Docker host + subnet router |
| k3s-master | 10.43.115.58 | 100.123.200.3 | Kubernetes control plane |
| k3s-worker | 10.43.115.62 | 100.112.93.43 | Kubernetes worker node |
| Proxmox host | 10.43.115.60 | 100.88.12.80 | Hypervisor - emergency access |

## Docker Services (10.43.115.56)
| Service | URL | Purpose |
|---------|-----|---------|
| Portainer | https://10.43.115.56:9443 | Docker management UI |
| Uptime Kuma | http://10.43.115.56:3001 | Service uptime monitoring |
| Nginx Proxy Manager | http://10.43.115.56:81 | Reverse proxy |
| Gitea | http://10.43.115.56:3000 | Self-hosted Git server |
| Grafana | http://10.43.115.56:3030 | Metrics dashboard |
| Prometheus | http://10.43.115.56:9090 | Metrics database |
| Node Exporter | http://10.43.115.56:9100 | Hardware metrics |
| Homarr | http://10.43.115.56:7575 | Service dashboard |
| n8n | http://10.43.115.56:5678 | Automation + monitoring alerts |

## Kubernetes Services (k3s cluster)
| Service | URL | Purpose |
|---------|-----|---------|
| ArgoCD | https://10.43.115.58:30641 | GitOps controller |
| Gitea (k8s) | http://10.43.115.58:30300 | Git server on k8s |
| Vaultwarden | http://10.43.115.58:30400 | Password manager |
| webapp | http://10.43.115.58:30090 | Test webapp |

## Remote Access
- Tailscale mesh VPN on all machines
- Subnet router on razvan advertising 10.43.115.0/24
- Access all services from anywhere using local IPs via Tailscale
- No port forwarding required

## Monitoring & Alerting
- Grafana + Prometheus — visual metrics dashboard
- Uptime Kuma — service uptime monitoring
- n8n workflows — automated Telegram alerts for:
  - CPU/RAM/Disk thresholds
  - Docker container count
  - k3s master health
  - k3s worker health

## Repository Structure
- stacks/ - Docker Compose files for all services
- ansible/ - Ansible playbooks for server automation
- kubernetes/ - Kubernetes manifests
- terraform/ - Proxmox VM definitions
- n8n/ - Monitoring workflow documentation
- tailscale/ - Network configuration documentation

## Tools & Technologies
- Proxmox VE — hypervisor
- Docker + Docker Compose — containerization
- Kubernetes (k3s) — container orchestration
- Helm — Kubernetes package manager
- ArgoCD — GitOps continuous deployment
- Ansible — server configuration automation
- Terraform — infrastructure as code
- Tailscale — secure remote access VPN
- Grafana + Prometheus — metrics and monitoring
- n8n — workflow automation and alerting
- Gitea — self-hosted Git server
- Nginx Proxy Manager — reverse proxy

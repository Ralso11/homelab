# Homelab Infrastructure

Personal homelab running on Proxmox VE with Docker and Kubernetes.

## Hardware
- CPU: Intel Xeon E3-1241 v3 (4 cores / 8 threads)
- RAM: 16 GB DDR3
- Storage: 238 GB SSD
- Proxmox: https://10.43.115.60:8006

## Virtual Machines
| VM | IP | Purpose |
|----|----|----|
| razvan | 10.43.115.56 | Docker host |
| k3s-master | 10.43.115.58 | Kubernetes control plane |
| k3s-worker | 10.43.115.62 | Kubernetes worker node |

## Docker Services (10.43.115.56)
| Service | URL | Purpose |
|---------|-----|---------|
| Portainer | https://10.43.115.56:9443 | Docker management UI |
| Uptime Kuma | http://10.43.115.56:3001 | Service monitoring |
| Nginx Proxy Manager | http://10.43.115.56:81 | Reverse proxy |
| Gitea | http://10.43.115.56:3000 | Git server |
| Grafana | http://10.43.115.56:3030 | Metrics dashboard |
| Prometheus | http://10.43.115.56:9090 | Metrics database |
| Node Exporter | http://10.43.115.56:9100 | Hardware metrics |

## Kubernetes Services
| Service | URL | Purpose |
|---------|-----|---------|
| Gitea (k8s) | http://10.43.115.58:30300 | Git server on k8s |
| Vaultwarden | http://10.43.115.58:30400 | Password manager |
| webapp | http://10.43.115.58:30090 | Test webapp |
| ArgoCD | https://10.43.115.58:30641 | GitOps controller |

## Repository Structure
- stacks/ - Docker Compose files
- ansible/ - Ansible playbooks
- kubernetes/ - Kubernetes manifests
- terraform/ - Proxmox VM definitions

## Tools
- Ansible: automate server configuration
- Terraform: provision Proxmox VMs as code
- ArgoCD: GitOps - auto-sync k8s from Git
- Helm: Kubernetes package manager

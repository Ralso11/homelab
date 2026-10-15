# Rebuild plan

Goal: rebuild the homelab on new hardware, from code, with new credentials kept in a password manager.
The old Proxmox credential was once public (see the history of `terraform/main.tf`), so **nothing is reused**.

## Order of work
```mermaid
flowchart TB
    A["1. Password manager<br/>create entries"] --> B["2. Install Proxmox VE<br/>new password, API token"]
    B --> C["3. Terraform<br/>create the VMs"]
    C --> D["4. Ansible<br/>base setup, Docker"]
    D --> E["5. Docker stacks"]
    D --> F["6. Tailscale<br/>subnet router"]
    D --> G["7. k3s cluster"]
    G --> H["8. Kubernetes apps<br/>and ArgoCD"]
    E --> I["9. Monitoring and alerts"]
    H --> I
    I --> J["10. Backups and<br/>restore test"]
```

## 1. Credentials checklist (password manager)
Create these entries **before** you install anything, so every secret is saved the moment it exists.
| Entry | Contents |
|---|---|
| Proxmox root | New long password |
| Proxmox API token (Terraform) | Token ID and secret |
| Tailscale auth key | Created in the Tailscale admin console, expiring |
| Gitea admin | Admin user and password |
| Gitea runner registration token | Generated in Gitea when needed |
| Vaultwarden ADMIN_TOKEN | Long random value |
| Grafana admin | New password after first login |
| Nginx Proxy Manager admin | New login after first start |
| Telegram bot token | From BotFather (the chat ID is not secret by itself but keep it here) |
| k3s node token | Shown on the master after install |
| SSH keys | Public key list, private keys stay on their machine |

Rules: one entry per secret, a note saying where it is used, and a copy of the database outside the lab.

## 2. Proxmox VE
- Install on the new hardware, set a strong root password from the password manager.
- Update the system and configure the network (static address recommended).
- Create a limited user and an **API token** for Terraform (Datacenter, Permissions).
- Optional: enable two-factor authentication for the web login.

## 3. VMs with Terraform
- Use [terraform-and-cicd.md](terraform-and-cicd.md). Three VMs: Docker host, k3s-master, k3s-worker.
- Extend `vm.tf` (CPU, RAM, disk size, a cloud-init template) before applying.

## 4. Base setup with Ansible
- Follow [ansible.md](ansible.md). Add: a non-root user with SSH keys, updates, Tailscale.

## 5. Docker stacks
- Follow [docker-stacks.md](docker-stacks.md). Copy `prometheus.yml` to `/root/monitoring/` before starting the monitoring stack.
- Pin image versions this time.

## 6. Tailscale
- Follow [../tailscale/README.md](../tailscale/README.md). Reference commands:
```
curl -fsSL https://tailscale.com/install.sh | sh
echo 'net.ipv4.ip_forward = 1' | sudo tee -a /etc/sysctl.d/99-tailscale.conf
sudo sysctl -p /etc/sysctl.d/99-tailscale.conf
sudo tailscale up --advertise-routes=<LAN-subnet>/24 --accept-routes
```
Then approve the route in the Tailscale admin console.

## 7 and 8. Kubernetes
- Follow [kubernetes.md](kubernetes.md): k3s, then the namespace and secret for Vaultwarden, then the manifests.
- Reference for ArgoCD:
```
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
```

## 9. Monitoring and alerts
- Grafana: add Prometheus as a data source, import a Node Exporter dashboard.
- Uptime Kuma: recreate the monitors.
- n8n: recreate the three workflows described in [../n8n/workflows/README.md](../n8n/workflows/README.md)
  and export them as JSON files into this repository (with credentials removed).

## 10. Backups and restore test
- Back up Docker volumes and the Vaultwarden PVC data.
- Restore one backup on a spare VM. **A backup that was never restored is only a hope.**

## Not captured in this repository yet
Done on the old server, but no files are stored here. Capture them during the rebuild:
- [ ] Homarr compose file
- [ ] n8n compose file and the exported workflow JSON files
- [ ] ArgoCD installation and Application definitions
- [ ] Gitea on Kubernetes (NodePort 30300) manifests
- [ ] Helm charts or values files, and any Ingress definitions
- [ ] The `webapp` test deployment
- [ ] Gitea runner service unit
- [ ] Tailscale installation notes in `tailscale/README.md` (step by step)

## Lessons already learned
- Never put credentials in a file that is tracked by Git. Use variables, environment variables, or a password manager.
- `.gitignore` does not remove files that are already tracked: use `git rm --cached` for those.
- Public repositories keep their history. After a leak the only real fix is to change the credential.

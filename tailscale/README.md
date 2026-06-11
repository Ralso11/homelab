# Tailscale Configuration

## Overview
Secure remote access to the entire homelab using Tailscale mesh VPN.

## Network Nodes
| Machine | Local IP | Tailscale IP | Role |
|---------|----------|--------------|------|
| Proxmox host | 10.43.115.60 | 100.88.12.80 | Hypervisor - emergency access |
| razvan (Debian VM) | 10.43.115.56 | 100.65.79.112 | Docker host + subnet router |
| k3s-master | 10.43.115.58 | 100.123.200.3 | Kubernetes control plane |
| k3s-worker | 10.43.115.62 | 100.112.93.43 | Kubernetes worker |
| Windows PC (work) | - | 100.112.119.80 | Admin machine |

## Subnet Router
- Advertised subnet: 10.43.115.0/24
- Router: razvan (10.43.115.56)
- Approved in Tailscale admin panel
- IP forwarding enabled permanently in /etc/sysctl.conf

## Access
- All homelab services accessible via 10.43.115.x IPs from anywhere via Tailscale
- Proxmox web UI: https://10.43.115.60:8006
- No port forwarding required on router

## Commands
tailscale status          # show all connected nodes
tailscale up --advertise-routes=10.43.115.0/24 --accept-routes

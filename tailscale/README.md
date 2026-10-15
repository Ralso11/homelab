# Tailscale Configuration

## Overview
Secure remote access to the whole homelab with the Tailscale mesh VPN (WireGuard based).
No port forwarding is needed on the router.

## Network nodes
| Machine | Role |
|---------|------|
| Proxmox host | Hypervisor, emergency access |
| Docker host (Debian VM) | Docker services and **subnet router** |
| k3s-master | Kubernetes control plane |
| k3s-worker | Kubernetes worker |
| Admin workstation | Client used to reach everything |

Real LAN and Tailscale addresses are intentionally not listed in this public repository.

## Subnet router
- The Docker host advertises the home LAN subnet to the tailnet.
- The route is approved in the Tailscale admin console.
- IP forwarding is enabled permanently in `/etc/sysctl.conf`.

## Access
- With Tailscale connected, services on the LAN are reachable from anywhere using their normal local addresses.
- The Proxmox web UI is reachable the same way (port 8006).

## Commands
```
tailscale status
tailscale up --advertise-routes=<LAN-subnet>/24 --accept-routes
```

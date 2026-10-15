# Docker stacks

All services run on the Docker host VM. Each stack has its own folder under `stacks/` with a
`docker-compose.yml`.

## Overview
| Stack | Services | Ports on the host | Data (named volumes) |
|---|---|---|---|
| `stacks/gitea` | Gitea | 3000 (web), 222 (SSH) | `gitea_data` |
| `stacks/monitoring` | Prometheus, Grafana, Node Exporter | 9090, 3030, 9100 | `prometheus_data`, `grafana_data` |
| `stacks/nginx-proxy-manager` | Nginx Proxy Manager | 80, 81 (admin), 443 | `npm_data`, `npm_letsencrypt` |
| `stacks/uptime-kuma` | Uptime Kuma | 3001 | `uptime_kuma_data` |
| started by Ansible | Portainer | 9000, 9443 | `portainer_data` |

Not in this repository yet: Homarr and n8n (see [rebuild-plan.md](rebuild-plan.md#not-captured-in-this-repository-yet)).

## How to start a stack
From the stack folder:
```
cd stacks/uptime-kuma
docker compose up -d
docker compose ps
```
- `up -d` creates and starts the containers in the background.
- `ps` shows their state. Stop with `docker compose down` (volumes and data stay).

## Stack notes

### Gitea (`stacks/gitea`)
- Web UI on port 3000. Git over SSH is mapped to host port **222**, so it does not clash with the
  host's own SSH on port 22.
- No database is configured, so Gitea uses its default embedded SQLite database. That is fine for a lab.
  For anything bigger, add PostgreSQL.
- A Gitea Actions runner (`act_runner`) was used for the CI workflow. Its registration file is not stored
  in this repository on purpose (it contains a token); see [terraform-and-cicd.md](terraform-and-cicd.md).

### Monitoring (`stacks/monitoring`)
- **Prometheus** scrapes itself and Node Exporter every 15 seconds (`prometheus.yml`).
- **Grafana** (host port 3030, container port 3000) is the dashboard. After the first start, add Prometheus
  as a data source with the URL `http://prometheus:9090`.
- **Node Exporter** exposes host metrics (CPU, memory, disk).
- Important detail: `prometheus.yml` is mounted from a **host path** (`/root/monitoring/prometheus.yml`).
  On a rebuild, copy the file to that path first, or the Prometheus container starts without the right config.
- The scrape target is `monitoring-node-exporter-1:9100`. That name comes from Docker Compose
  (project `monitoring`, service `node-exporter`, instance 1), so the project folder must be called `monitoring`.

### Nginx Proxy Manager (`stacks/nginx-proxy-manager`)
- Admin UI on port 81, HTTP and HTTPS on 80 and 443.
- Certificates are stored in the `npm_letsencrypt` volume.
- Use it to give services names and TLS instead of opening many ports.

### Uptime Kuma (`stacks/uptime-kuma`)
- Web UI on port 3001. Monitors are created in the UI and stored in the `uptime_kuma_data` volume,
  so **back that volume up** if you want to keep your monitors.

### Portainer (Ansible)
- Not a compose stack: the playbook `deploy-homelab.yml` starts it with `docker run` (see [ansible.md](ansible.md)).

## Known weak points (fix on the rebuild)
- Every image uses the `latest` tag. A new `docker compose pull` can change behavior. Pin versions
  (for example `louislam/uptime-kuma:1`) and update on purpose.
- Services publish ports directly on the host. Better: publish only Nginx Proxy Manager and reach everything
  else through it, plus Tailscale for remote access.
- No backups are defined. Named volumes live only on the VM disk.
- No resource limits. One runaway container can slow the whole VM.

## Backup idea (to implement)
```
docker run --rm -v uptime_kuma_data:/data -v "$PWD":/backup alpine tar czf /backup/uptime_kuma_data.tgz -C /data .
```
This archives one volume into the current folder. Do the same for each volume and copy the archives off the machine.

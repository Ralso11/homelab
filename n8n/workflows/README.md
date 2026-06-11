# n8n Monitoring Workflows

## Overview
Automated server monitoring system using n8n with Telegram alerts.

## Workflows

### 1. system-health-monitor (v3.5)
- **Purpose:** Monitor CPU, RAM, Disk, Docker container count on Debian VM
- **Schedule:** Every 1 minute
- **SSH Target:** 10.43.115.56 (razvan user)
- **Command:** `echo "$(grep 'cpu ' /proc/stat | awk '{usage=($2+$4)*100/($2+$4+$5)} END {print usage}') $(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}') $(df / | awk 'NR==2 {print $5}' | tr -d '%') $(docker ps -q | wc -l)"`
- **Thresholds:** CPU > 80%, RAM > 85%, Disk > 80%, Docker < 9
- **Cooldown:** 15 minutes between alerts
- **Severity levels:** ok, warning, critical

### 2. k3s-master-monitor (v1.0)
- **Purpose:** Monitor Kubernetes control plane health
- **Schedule:** Every 1 minute
- **SSH Target:** 10.43.115.58 (razvan user)
- **Command:** `kubectl get nodes | grep -v Ready`
- **Alert:** Telegram if kubectl fails

### 3. k3s-worker-monitor (v1.3)
- **Purpose:** Monitor k3s worker node service health
- **Schedule:** Every 1 minute
- **SSH Target:** 10.43.115.62 (razvan user)
- **Command:** `systemctl is-active k3s-agent`
- **Alert:** Telegram if service is not active

## Telegram Bot
- **Bot name:** k3s-alerts-bot
- **Username:** k3s_worker_monitor_bot
- **Chat ID:** 1114839037

## Alert Format
Alerts include severity level, system snapshot (CPU/RAM/Disk/Docker), and timestamp.

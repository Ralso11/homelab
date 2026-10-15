# Ansible

Ansible configures the Docker host from text files, so the setup is repeatable.

## What is in the repository
```
ansible/
  inventory/hosts                 one group, "homelab", pointing at localhost
  playbooks/install-docker.yml    installs Docker and curl
  playbooks/deploy-homelab.yml    installs packages, enables Docker, starts Portainer
```

## The inventory
```
[homelab]
localhost ansible_connection=local
```
Meaning: the group `homelab` contains only the machine you run Ansible on (`ansible_connection=local`,
no SSH). So you run the playbooks **on the Docker host itself**. To manage other machines later, add them
to this group with their hostnames and SSH user.

## Playbook 1: `install-docker.yml`
Runs with `become: true` (as root through sudo). Steps:
1. Update the apt cache.
2. Install the `docker.io` package.
3. Enable the Docker service and start it.
4. Install `curl`.

## Playbook 2: `deploy-homelab.yml`
Steps:
1. Install `docker.io`, `curl` and `git`, and update the apt cache.
2. Enable and start Docker.
3. Create the volume `portainer_data` (errors are ignored if it exists).
4. Check whether a container named `portainer` already exists.
5. Start Portainer **only if it does not exist** (`when: portainer_check.rc != 0`), on ports 9000 and 9443,
   with `--restart=always`, the Docker socket mounted, and the data volume.

The "only if missing" check is what makes the playbook safe to run again (idempotent behavior, built by hand).

## How to run
```
sudo apt install ansible
cd ansible
ansible-playbook -i inventory/hosts playbooks/deploy-homelab.yml --ask-become-pass
```
- `-i` picks the inventory.
- `--ask-become-pass` asks for the sudo password. Do not put passwords in files.
- Add `--check` to preview without changing anything (the `command` tasks are skipped in check mode,
  so the preview is only partly accurate).

## Improvements for the rebuild
- Replace the `command: docker ...` tasks with the `community.docker` modules (`docker_volume`,
  `docker_container`). They are idempotent by design and need no `ignore_errors`.
- Merge the two playbooks: `deploy-homelab.yml` already installs Docker, so `install-docker.yml` is redundant.
- Pin the Portainer image instead of `latest`.
- Add tasks for: base packages, a non-root user with SSH keys, unattended upgrades, and Tailscale.
- Move the compose stacks into Ansible tasks so one command rebuilds everything.

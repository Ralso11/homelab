# Terraform and CI/CD

## Terraform: Proxmox VMs
Files in `terraform/`:
| File | Purpose |
|---|---|
| `main.tf` | Provider setup: the `bpg/proxmox` provider, version pinned to `0.46.0` |
| `variables.tf` | Inputs for the Proxmox URL, user and password (the password is `sensitive`) |
| `vm.tf` | One test VM: 2 CPU cores, 2048 MB RAM, a 20 GB disk on `local-lvm`, network bridge `vmbr0` |
| `.terraform.lock.hcl` | The exact provider version and checksums (commit this file) |

### Credentials
Nothing secret is stored in the repository. Terraform reads three environment variables:
```
export TF_VAR_proxmox_endpoint="https://<proxmox-host>:8006/"
export TF_VAR_proxmox_username="<user>@pam"
export TF_VAR_proxmox_password="<from the password manager>"
```
`TF_VAR_<name>` is how Terraform fills the variable `<name>` from the environment.

Better for the rebuild: use a **Proxmox API token** with limited rights instead of a login password.
In Proxmox: Datacenter, Permissions, API Tokens. The provider accepts it through `api_token` in the provider block.
A token can be revoked on its own, and it can have fewer permissions than a user.

### Workflow
```
cd terraform
terraform init
terraform plan
terraform apply
```
- `init` downloads the provider.
- `plan` previews changes. Always read it.
- `apply` creates the VM after you type `yes`.
- `terraform destroy` removes what Terraform created.

### Notes
- The provider block has `insecure = true`, which skips TLS certificate checks. That is common with Proxmox's
  self-signed certificate, but on the rebuild it is better to install a real certificate or trust the Proxmox CA.
- `node_name` in `vm.tf` must match the **Proxmox node name** exactly.
- State is local (`terraform.tfstate`). It is excluded by `.gitignore` and must never be committed.
  For the rebuild, keep it in a safe place or use a remote backend.
- A state backup file and a runner file used to be tracked in Git and were removed. The state can contain data
  about the infrastructure, so it should stay out of public repositories.

## CI/CD: Gitea Actions
The workflow `.gitea/workflows/deploy.yml`:
- Trigger: every push to `main`.
- One job on the runner label `ubuntu-latest` (mapped to the host, see below).
- Steps: check out the code, then print the list of files in `kubernetes/` and the contents of
  `nginx-deployment.yml`.

**Current state: a dry run.** It does not deploy anything. It shows what would be deployed.
Real deployment of the Kubernetes manifests is meant to be done by ArgoCD (GitOps): ArgoCD watches the repository
and applies changes itself, so the pipeline does not need cluster credentials.

### The runner
- Gitea Actions uses `act_runner`. Its label here is `ubuntu-latest:host`, meaning jobs run directly on the runner
  machine, not in a container.
- On registration the runner writes a `.runner` file that contains an authentication token.
  That file must **never** be committed. It is now in `.gitignore`.
- On the rebuild, register a **new** runner with a fresh registration token from the Gitea admin page
  (Site Administration, Actions, Runners).

### Reference: register a runner (not recorded from the original build)
```
./act_runner register --instance http://<gitea-host>:3000 --token '<registration token from Gitea>' --labels ubuntu-latest:host
./act_runner daemon
```
Run the daemon as a service (systemd) so it survives reboots.

## Ideas to extend
- Add `kubeval` or `kubeconform` to validate manifests in CI before ArgoCD applies them.
- Add `terraform fmt -check` and `terraform validate` as a CI step for the `terraform/` folder.
- Document the ArgoCD Application definitions here when the cluster is rebuilt.

# Credentials are NOT stored in this repository.
# Provide them as environment variables before running Terraform:
#   export TF_VAR_proxmox_endpoint="https://<proxmox-host>:8006/"
#   export TF_VAR_proxmox_username="<user>@pam"
#   export TF_VAR_proxmox_password="<from your password manager>"

variable "proxmox_endpoint" {
  description = "Proxmox API URL"
  type        = string
}

variable "proxmox_username" {
  description = "Proxmox user, for example root@pam"
  type        = string
}

variable "proxmox_password" {
  description = "Proxmox password (kept in the password manager, never in Git)"
  type        = string
  sensitive   = true
}

terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.46.0"
    }
  }
}

provider "proxmox" {
  endpoint  = "https://10.43.115.60:8006/"
  username  = "root@pam"
  password  = "Qwerty11!!"
  insecure  = true
}

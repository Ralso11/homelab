resource "proxmox_virtual_environment_vm" "terraform-test" {
  name            = "terraform-test"
  node_name       = "razvan"
  stop_on_destroy = true

  cpu {
    cores = 2
  }

  memory {
    dedicated = 2048
  }

  disk {
    datastore_id = "local-lvm"
    size         = 20
    interface    = "scsi0"
    file_format  = "raw"
  }

  network_device {
    bridge = "vmbr0"
  }
}

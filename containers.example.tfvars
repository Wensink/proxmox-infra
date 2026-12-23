proxmox_endpoint = "https://proxmox.example.com:8006/"
proxmox_node     = "pve"
datastore_id     = "local-lvm"
template_file_id = "local:vztmpl/debian-12-standard_12.7-1_amd64.tar.zst"
ssh_public_key   = "ssh-ed25519 REPLACE_WITH_YOUR_PUBLIC_KEY"

containers = {
  example = {
    vm_id        = 200
    ipv4_address = "192.0.2.10/24"
    ipv4_gateway = "192.0.2.1"
    cores        = 1
    memory       = 512
    disk_size    = 8
  }
}

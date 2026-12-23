variable "proxmox_endpoint" {
  description = "Proxmox API endpoint, including port."
  type        = string
}

variable "proxmox_insecure" {
  description = "Disable TLS certificate verification for the Proxmox API."
  type        = bool
  default     = false
}

variable "proxmox_node" {
  description = "Proxmox node on which to create the containers."
  type        = string
}

variable "datastore_id" {
  description = "Storage ID for container root disks."
  type        = string
}

variable "template_file_id" {
  description = "Volume ID of an existing Debian LXC template on the node."
  type        = string
}

variable "network_bridge" {
  description = "Proxmox bridge for container networking."
  type        = string
  default     = "vmbr0"
}

variable "ssh_public_key" {
  description = "SSH public key to authorize for root in new containers."
  type        = string
}

variable "containers" {
  description = "Containers keyed by hostname; IPv4 addresses must use CIDR notation."
  type = map(object({
    vm_id        = number
    ipv4_address = string
    ipv4_gateway = optional(string)
    cores        = optional(number, 1)
    memory       = optional(number, 512)
    disk_size    = optional(number, 8)
  }))

  validation {
    condition = alltrue([
      for container in values(var.containers) :
      can(cidrnetmask(container.ipv4_address))
    ])
    error_message = "Each container must have a valid IPv4 address in CIDR notation."
  }
}

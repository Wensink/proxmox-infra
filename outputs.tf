output "ansible_inventory" {
  description = "Ansible inventory for the provisioned containers."
  value = {
    all = {
      children = {
        containers = {
          hosts = {
            for name, container in proxmox_virtual_environment_container.container : name => {
              ansible_host = split("/", var.containers[name].ipv4_address)[0]
              ansible_user = "root"
            }
          }
        }
      }
    }
  }
}

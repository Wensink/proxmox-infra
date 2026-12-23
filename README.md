# proxmox-infra

Create unprivileged Debian LXC containers on Proxmox VE with OpenTofu, then
bootstrap them with Ansible.

## Prerequisites

- OpenTofu 1.6 or newer, Ansible, and SSH on the control machine.
- Proxmox VE 8 or 9, an API token with permission to create and manage
  containers and use the selected storage and network bridge.
- A Debian LXC template already downloaded to the selected node, with SSH
  server and root public-key login enabled. The containers need network access
  to Debian package repositories. The controller must be able to reach them
  over SSH.
- A trusted Proxmox API certificate, or explicitly set `proxmox_insecure = true`
  in your local variables file for a self-signed certificate.

## Provision and configure

1. Copy `containers.example.tfvars` to `containers.tfvars` and replace all
   example values, including the public SSH key and template volume ID.
   Each container needs a unique VM ID and static IPv4 address in CIDR notation;
   the gateway is optional. Resource sizes are in CPU cores, MiB of memory and
   GiB of disk. The map key becomes the container hostname.
2. Set the API token in the environment (do not commit it):

   ```sh
   export PROXMOX_VE_API_TOKEN='user@realm!tokenid=secret'
   ```

3. From the repository root, initialize, review and apply the configuration:

   ```sh
   tofu init
   tofu plan -var-file=containers.tfvars
   tofu apply -var-file=containers.tfvars
   ```

4. Generate the inventory from the applied state and run Ansible using the
   private key corresponding to the configured public key:

   ```sh
   tofu output -json ansible_inventory > ansible/inventory.yml
   ansible-playbook -i ansible/inventory.yml ansible/site.yml --private-key ~/.ssh/id_ed25519
   ```

   Verify container SSH host keys before accepting them. Regenerate the inventory
   after every apply. The playbook waits for SSH, installs Python when needed,
   and installs CA certificates.

To remove the managed containers, run
`tofu destroy -var-file=containers.tfvars`. This deletes their disks and data.
OpenTofu state and local variables are ignored by Git; protect and back up the
state because it can contain sensitive infrastructure information. Use a secure
remote backend when collaborating.

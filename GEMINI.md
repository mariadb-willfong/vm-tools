# AI Context for VM Project

## Critical Facts
- **VM Host:** `dell` (192.168.1.250)
- **Primary Image:** `/opt/iso/Rocky-10-GenericCloud-Base.latest.x86_64.qcow2`
- **Default User:** `wfong`
- **Default Hardware:** 4GB RAM, 50GB Disk.
- **Timezone:** `Asia/Ho_Chi_Minh`
- **Networking:** Use the `default` libvirt NAT network. Hostname resolution is handled via `libvirt-nss` on the `dell` host.

## Implementation Guidelines
- **MariaDB Enterprise Token:** A valid MariaDB Customer Download Token must be stored in a file named `.mariadb_token` at the project root. This token is used by Makefiles and Ansible playbooks to configure enterprise repositories.
- **Prefer Cloud Images:** Use Cloud-Init and the `.qcow2` cloud image instead of ISOs and Kickstart.
- **Bare Commands:** Use `ansible.builtin.command` for `virt-install`, `qemu-img`, and `cloud-localds`.
- **Cloud-Init:** Utilize `genisoimage` on the host to generate a `cidata` seed ISO for injecting configuration (replaces `cloud-localds`).
- **Storage:** Always copy the base image from `/opt/iso/` to `/var/lib/libvirt/images/` and use `qemu-img resize` to expand it to the target size before booting.
- **Access:** Do not output IP addresses; refer to VMs by their `vm_name` assuming `libvirt-nss` is configured on the host.
- **Logging:** All MariaDB instances MUST have the error log enabled and configured to `/var/log/mariadb/mariadb.log`. Ensure the directory exists and has correct permissions.

## Connection & Privilege Escalation
- **Remote Host Targeting:** The `vm_host` (`dell`) is a remote server. Playbooks must connect via SSH using `ansible_user=wfong`. Never use `ansible_connection=local` for `dell` unless specifically instructed.
- **Sudo Requirements:** Assume the `wfong` user on the `dell` host has passwordless sudo configured (`NOPASSWD`). It is not necessary to pass `-K` or provide a password for `become`.
- **VM Access:** Once VMs are provisioned, they are accessed via `wfong` using the SSH key at `~/.ssh/mariadb_ed25519.pub`. Since VMs reside on a NAT network on the `dell` host, external access requires using `dell` as a jump host (e.g., via `ProxyCommand`).

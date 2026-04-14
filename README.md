# VM Provisioning Project

This project contains Ansible playbooks to provision virtual machines on a Rocky Linux 10 host using Cloud-Init and Cloud Images.

## Infrastructure Details
- **VM Host:** `dell` (192.168.1.250)
- **Host OS:** Rocky Linux 10
- **Hypervisor:** KVM / libvirt
- **Network Mode:** Default NAT (`192.168.122.x`)
- **Timezone:** Asia/Ho_Chi_Minh (UTC+7)
- **Default Specs:** 4GB RAM, 2 vCPUs, 50GB Disk
- **Default User:** `wfong`

## Image Resources
Existing images are located on the host `dell` at `/opt/iso/`:
- **Cloud Image (Required):** `Rocky-10-GenericCloud-Base.latest.x86_64.qcow2`

## One-Time Host Setup: Hostname Resolution
To access VMs by their name (e.g., `ssh wfong@test-vm-01`) directly from the `dell` host, you must enable the libvirt NSS module.

Run these commands once on the `dell` host:
1. Install the module: `sudo dnf install -y libvirt-nss`
2. Update `/etc/nsswitch.conf`:
   Find the line starting with `hosts:` and add `libvirt_guest` before `dns`.
   Example: `hosts: files myhostname libvirt_guest dns`

## Usage

### Provision a Test VM
The provisioning playbook copies the Cloud Image, resizes the disk to 50GB, and uses Cloud-Init to inject your `~/.ssh/mariadb_ed25519.pub` key and create the `wfong` user.
```bash
ansible-playbook -i test-vm-create/inventory.ini test-vm-create/provision.yml
```
*Note: This process is extremely fast (approx. 30 seconds).*

### List VMs
You can list the virtual machines on the `dell` host using the provided Makefile:
```bash
# List all VMs (running and stopped)
make list

# List only running VMs
make list-running
```

### Teardown/Clean up
To remove the test VM and its virtual disk:
```bash
ansible-playbook -i test-vm-create/inventory.ini test-vm-create/teardown.yml
```

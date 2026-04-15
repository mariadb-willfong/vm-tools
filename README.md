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

## Remote Access & Jumphost
Since VMs are provisioned on the `dell` host's NAT network, they are not directly reachable from your local machine. You must use `dell` as a jumphost.

The cluster inventories already include the necessary `ansible_ssh_common_args`:
```ini
ansible_ssh_common_args='-o ProxyCommand="ssh -W %h:%p wfong@dell" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null'
```

For direct SSH access from your terminal, you can add a similar configuration to your `~/.ssh/config`:
```ssh
Host galera-node* mariadb-node* maxscale-node
    ProxyJump wfong@dell
    User wfong
    IdentityFile ~/.ssh/mariadb_ed25519
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
```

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

## MariaDB Enterprise Provisioning
This project supports provisioning MariaDB Enterprise Server on Rocky Linux 10 VMs.

### Setup
1. Create a `.mariadb_token` file in the project root containing your MariaDB Customer Download Token.
2. Ensure you have the SSH key `~/.ssh/mariadb_ed25519.pub` available.

### Usage
Provision specific versions from the root directory:
```bash
make mariadb-10.6
make mariadb-11.4
make mariadb-11.8
```

### MariaDB MaxScale Cluster
A specialized playbook directory `mariadb-maxscale-cluster` is available for setting up a high-availability environment:
- **Primary/Replica:** Two nodes in a failover target configuration.
- **MaxScale:** A proxy with a readwrite split listener and auto-failover monitor.
- **Downstream Replica:** A third MariaDB node that replicates from MaxScale's readwrite port.

Deploy it from the `mariadb-maxscale-cluster` directory:
```bash
cd mariadb-maxscale-cluster
make provision
make configure
```

To remove all MariaDB Enterprise VMs:
```bash
make mariadb-teardown-all
```

### Troubleshooting
You can monitor the installation progress (including repository setup and package installation) by checking the Cloud-Init log on the VM:
```bash
# On the VM
sudo tail -f /var/log/cloud-init-output.log
```

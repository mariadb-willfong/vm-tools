.PHONY: list list-running

# List all VMs (both running and stopped) on the host
list:
	ssh dell sudo virsh list --all

# List only currently running VMs on the host
list-running:
	ssh dell sudo virsh list --state-running

# MariaDB Enterprise Provisioning
mariadb-10.6:
	$(MAKE) -C mariadb-enterprise 10.6

mariadb-11.4:
	$(MAKE) -C mariadb-enterprise 11.4

mariadb-11.8:
	$(MAKE) -C mariadb-enterprise 11.8

mariadb-teardown-all:
	$(MAKE) -C mariadb-enterprise teardown-all

# MariaDB MaxScale Cluster
cluster-provision:
	$(MAKE) -C mariadb-maxscale-cluster provision

cluster-configure:
	$(MAKE) -C mariadb-maxscale-cluster configure

cluster-teardown:
	$(MAKE) -C mariadb-maxscale-cluster teardown

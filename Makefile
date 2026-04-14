.PHONY: list list-running

# List all VMs (both running and stopped) on the host
list:
	ssh dell sudo virsh list --all

# List only currently running VMs on the host
list-running:
	ssh dell sudo virsh list --state-running

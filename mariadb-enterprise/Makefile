# Makefile for MariaDB Enterprise Provisioning

# Read token from root directory
TOKEN ?= $(shell cat ../.mariadb_token 2>/dev/null)

.PHONY: check-token 10.6 11.4 11.8 all teardown-10.6 teardown-11.4 teardown-11.8 teardown-all

# Target to ensure the token file exists
check-token:
	@if [ -z "$(TOKEN)" ]; then \
		echo "Error: MariaDB Download Token not found."; \
		echo "Please save your token in the project root file: ../.mariadb_token"; \
		exit 1; \
	fi

# Provisioning targets
10.6: check-token
	ansible-playbook -i inventory.ini provision.yml \
		-e vm_name=mariadb-es-10-6 \
		-e mariadb_version=10.6.25-21 \
		-e mariadb_token=$(TOKEN)

11.4: check-token
	ansible-playbook -i inventory.ini provision.yml \
		-e vm_name=mariadb-es-11-4 \
		-e mariadb_version=11.4.10-7 \
		-e mariadb_token=$(TOKEN)

11.8: check-token
	ansible-playbook -i inventory.ini provision.yml \
		-e vm_name=mariadb-es-11-8 \
		-e mariadb_version=11.8.6-3 \
		-e mariadb_token=$(TOKEN)

all: 10.6 11.4 11.8

# Teardown targets
teardown-10.6:
	ansible-playbook -i inventory.ini teardown.yml -e vm_name=mariadb-es-10-6

teardown-11.4:
	ansible-playbook -i inventory.ini teardown.yml -e vm_name=mariadb-es-11-4

teardown-11.8:
	ansible-playbook -i inventory.ini teardown.yml -e vm_name=mariadb-es-11-8

teardown-all: teardown-10.6 teardown-11.4 teardown-11.8

.PHONY: provision configure teardown

# Read token from root directory
TOKEN ?= $(shell cat ../.mariadb_token 2>/dev/null)

# Optional Ansible arguments (e.g., -K for sudo password)
ARGS ?=

provision:
	@if [ -z "$(TOKEN)" ]; then echo "Error: ../.mariadb_token not found."; exit 1; fi
	ansible-playbook -i inventory.ini provision.yml -e "mariadb_token=$(TOKEN)" $(ARGS)

configure:
	@if [ -z "$(TOKEN)" ]; then echo "Error: ../.mariadb_token not found."; exit 1; fi
	ansible-playbook -i inventory.ini configure.yml -e "mariadb_token=$(TOKEN)" $(ARGS)

test:
	ansible-playbook -i inventory.ini test.yml $(ARGS)

teardown:

	ansible-playbook -i inventory.ini teardown.yml $(ARGS)

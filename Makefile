ENV_NAME ?= monde-cloud-env

.PHONY: build_env set_cloud_env

# Regenerate $(ENV_NAME)/output_script/setup-script.sh from $(ENV_NAME)/environment.
build_env:
	bash build-setup.sh "$(CURDIR)/$(ENV_NAME)"

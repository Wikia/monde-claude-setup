# In a recipe, write shell variables with $$ ($$HOME). A single $ is expanded by make, not the shell.

remote_set_cloud_env:
	@echo "Logging session start..."
	@echo "$$(date -u +%FT%TZ) SessionStart fired, HEAD=$$(git -C "$$CLAUDE_PROJECT_DIR" rev-parse --short HEAD)" >> /tmp/monde-session-start-hook.log
	@echo "Session start logged. /n"

	@echo "Setting up configuration..."
	mkdir -p "$$HOME/.config" && cp -R "$$CLAUDE_PROJECT_DIR/.config/." "$$HOME/.config/"
	@echo "Configuration setup completed. /n"

remote_check_env_settings:
	@echo "Checking environment settings... /n"

	@echo "1. Running network access check..."
	bash "$$CLAUDE_PROJECT_DIR/env_settings/scripts/network_access_check.sh"
	@echo "Network access check completed. /n"

remote_sync_routines:
	@bash "$$CLAUDE_PROJECT_DIR/env_settings/scripts/sync_routines.sh"


make sync_routines:
	claude --cloud "Sync environmental settings + set routines" --permission-mode auto

.PHONY: remote_set_cloud_env remote_check_env_settings remote_sync_routines
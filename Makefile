.PHONY: help tag-patch tag-minor tag-major push-tags

# Default target
help:
	@echo "SecretEnv GitHub Action - Release Management"
	@echo ""
	@echo "Usage:"
	@echo "  make tag-patch MSG='Your commit message'  - Create patch version (v1.0.x)"
	@echo "  make tag-minor MSG='Your commit message'  - Create minor version (v1.x.0)"
	@echo "  make tag-major MSG='Your commit message'  - Create major version (vx.0.0)"
	@echo "  make push-tags                            - Push all tags to remote"
	@echo ""
	@echo "Example:"
	@echo "  make tag-patch MSG='Fix binary operator error with empty values'"

# Get current version
CURRENT_VERSION := $(shell git tag -l 'v*.*.*' | sort -V | tail -n 1 | sed 's/^v//')
MAJOR := $(word 1,$(subst ., ,$(CURRENT_VERSION)))
MINOR := $(word 2,$(subst ., ,$(CURRENT_VERSION)))
PATCH := $(word 3,$(subst ., ,$(CURRENT_VERSION)))

# Check if MSG is provided
check-msg:
ifndef MSG
	$(error MSG is required. Usage: make tag-patch MSG='Your commit message')
endif

# Patch version (1.0.1 -> 1.0.2)
tag-patch: check-msg
	@echo "Current version: v$(CURRENT_VERSION)"
	@NEW_PATCH=$$(($(PATCH) + 1)); \
	NEW_VERSION="$(MAJOR).$(MINOR).$$NEW_PATCH"; \
	echo "Creating new patch version: v$$NEW_VERSION"; \
	git add -A && \
	git commit -m "$(MSG)" && \
	git push origin main && \
	git tag -a "v$$NEW_VERSION" -m "$(MSG)" && \
	git tag -fa "v$(MAJOR)" -m "Update v$(MAJOR) to $$NEW_VERSION" && \
	echo "✅ Created tags: v$$NEW_VERSION and v$(MAJOR)" && \
	echo "Run 'make push-tags' to push to remote"

# Minor version (1.0.x -> 1.1.0)
tag-minor: check-msg
	@echo "Current version: v$(CURRENT_VERSION)"
	@NEW_MINOR=$$(($(MINOR) + 1)); \
	NEW_VERSION="$(MAJOR).$$NEW_MINOR.0"; \
	echo "Creating new minor version: v$$NEW_VERSION"; \
	git add -A && \
	git commit -m "$(MSG)" && \
	git push origin main && \
	git tag -a "v$$NEW_VERSION" -m "$(MSG)" && \
	git tag -fa "v$(MAJOR)" -m "Update v$(MAJOR) to $$NEW_VERSION" && \
	echo "✅ Created tags: v$$NEW_VERSION and v$(MAJOR)" && \
	echo "Run 'make push-tags' to push to remote"

# Major version (1.x.x -> 2.0.0)
tag-major: check-msg
	@echo "Current version: v$(CURRENT_VERSION)"
	@NEW_MAJOR=$$(($(MAJOR) + 1)); \
	NEW_VERSION="$$NEW_MAJOR.0.0"; \
	echo "Creating new major version: v$$NEW_VERSION"; \
	git add -A && \
	git commit -m "$(MSG)" && \
	git push origin main && \
	git tag -a "v$$NEW_VERSION" -m "$(MSG)" && \
	git tag -a "v$$NEW_MAJOR" -m "Create v$$NEW_MAJOR major version" && \
	echo "✅ Created tags: v$$NEW_VERSION and v$$NEW_MAJOR" && \
	echo "⚠️  Major version change! Update README examples if needed" && \
	echo "Run 'make push-tags' to push to remote"

# Push all tags to remote
push-tags:
	@echo "Pushing all tags to remote..."
	@git push origin --tags --force
	@echo "✅ All tags pushed successfully!"
	@echo "Your action is now published at: horlakz/secretenv@v$(MAJOR)"

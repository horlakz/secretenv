.PHONY: help tag-patch tag-minor tag-major release-patch release-minor release-major

# Default target
help:
	@echo "SecretEnv GitHub Action - Release Management"
	@echo ""
	@echo "Usage:"
	@echo "  make release-patch MSG='Your commit message'  - Create patch release with GitHub Release"
	@echo "  make release-minor MSG='Your commit message'  - Create minor release with GitHub Release"
	@echo "  make release-major MSG='Your commit message'  - Create major release with GitHub Release"
	@echo ""
	@echo "Legacy (manual push):"
	@echo "  make tag-patch MSG='Your commit message'     - Create patch version tag only"
	@echo "  make tag-minor MSG='Your commit message'     - Create minor version tag only"
	@echo "  make tag-major MSG='Your commit message'     - Create major version tag only"
	@echo ""
	@echo "Example:"
	@echo "  make release-patch MSG='Fix binary operator error with empty values'"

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

# Push all tags to remote (legacy)
push-tags:
	@echo "Pushing all tags to remote..."
	@git push origin --tags --force
	@echo "✅ All tags pushed successfully!"
	@echo "Your action is now published at: horlakz/secretenv@v$(MAJOR)"

# Create patch release with GitHub CLI
release-patch: check-msg
	@echo "Current version: v$(CURRENT_VERSION)"
	@NEW_PATCH=$$(($(PATCH) + 1)); \
	NEW_VERSION="$(MAJOR).$(MINOR).$$NEW_PATCH"; \
	echo "Creating patch release: v$$NEW_VERSION"; \
	git add -A && \
	git commit -m "$(MSG)" && \
	git push origin main && \
	git tag -a "v$$NEW_VERSION" -m "$(MSG)" && \
	git tag -fa "v$(MAJOR)" -m "Update v$(MAJOR) to $$NEW_VERSION" && \
	git push origin "v$$NEW_VERSION" && \
	git push origin "v$(MAJOR)" --force && \
	gh release create "v$$NEW_VERSION" \
		--title "v$$NEW_VERSION" \
		--notes "$(MSG)" \
		--latest && \
	echo "✅ Release v$$NEW_VERSION published!" && \
	echo "🚀 Action available at: horlakz/secretenv@v$(MAJOR)"

# Create minor release with GitHub CLI
release-minor: check-msg
	@echo "Current version: v$(CURRENT_VERSION)"
	@NEW_MINOR=$$(($(MINOR) + 1)); \
	NEW_VERSION="$(MAJOR).$$NEW_MINOR.0"; \
	echo "Creating minor release: v$$NEW_VERSION"; \
	git add -A && \
	git commit -m "$(MSG)" && \
	git push origin main && \
	git tag -a "v$$NEW_VERSION" -m "$(MSG)" && \
	git tag -fa "v$(MAJOR)" -m "Update v$(MAJOR) to $$NEW_VERSION" && \
	git push origin "v$$NEW_VERSION" && \
	git push origin "v$(MAJOR)" --force && \
	gh release create "v$$NEW_VERSION" \
		--title "v$$NEW_VERSION" \
		--notes "$(MSG)" \
		--latest && \
	echo "✅ Release v$$NEW_VERSION published!" && \
	echo "🚀 Action available at: horlakz/secretenv@v$(MAJOR)"

# Create major release with GitHub CLI
release-major: check-msg
	@echo "Current version: v$(CURRENT_VERSION)"
	@NEW_MAJOR=$$(($(MAJOR) + 1)); \
	NEW_VERSION="$$NEW_MAJOR.0.0"; \
	echo "Creating major release: v$$NEW_VERSION"; \
	git add -A && \
	git commit -m "$(MSG)" && \
	git push origin main && \
	git tag -a "v$$NEW_VERSION" -m "$(MSG)" && \
	git tag -a "v$$NEW_MAJOR" -m "Create v$$NEW_MAJOR major version" && \
	git push origin "v$$NEW_VERSION" && \
	git push origin "v$$NEW_MAJOR" && \
	gh release create "v$$NEW_VERSION" \
		--title "v$$NEW_VERSION - Major Release" \
		--notes "$(MSG)%0A%0A⚠️ **Breaking Changes** - This is a major version update." \
		--latest && \
	echo "✅ Release v$$NEW_VERSION published!" && \
	echo "⚠️  Major version change! Update README examples to use v$$NEW_MAJOR" && \
	echo "🚀 Action available at: horlakz/secretenv@v$$NEW_MAJOR"

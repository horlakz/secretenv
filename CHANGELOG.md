# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- `exclude_vars` input for skipping selected secrets in `secrets_json` auto-dump mode
- `include_github_token` input for explicitly writing GitHub's automatic token when needed
- Safe warnings for whitespace-containing values that may not work with shell-style `.env` loading

### Changed
- GitHub's automatic `GITHUB_TOKEN` is excluded from auto-dump mode by default
- Documented raw output behavior for values with spaces and multiline private keys

## [1.0.0] - 2025-12-02

### Added
- Initial release of SecretEnv Action
- Auto-dump mode: Automatically include all repository secrets using `toJSON(secrets)`
- Explicit mode: Manually specify KEY=VALUE pairs for environment variables
- Hybrid mode: Combine both secrets_json and env_vars in a single action
- Custom file path support: Write .env files to any location
- Secure secret handling without exposing values in logs
- Zero external dependencies (uses jq available on GitHub runners)
- Comprehensive error handling and validation
- Variable count reporting in action output

### Security
- Secrets are never exposed in action logs
- Input validation ensures at least one input method is provided

[1.0.0]: https://github.com/horlakz/secretenv/releases/tag/v1.0.0

#!/bin/bash
set -e

# Script to create .env file from GitHub Actions secrets
# Usage: Called by action.yml with environment variables

echo "🔒 Writing .env file to ${FILE_PATH}..."

# Check if at least one input is provided using GitHub Actions boolean logic
if [ "$SECRETS_PROVIDED" != "true" ] && [ "$ENVVARS_PROVIDED" != "true" ]; then
  echo "❌ Error: Either secrets_json or env_vars (or both) must be provided"
  exit 1
fi

# Create parent directory if it doesn't exist
FILE_DIR=$(dirname "${FILE_PATH}")
if [ "$FILE_DIR" != "." ]; then
  mkdir -p "$FILE_DIR"
  echo "✓ Created directory: $FILE_DIR"
fi

# Create/clear the file
> "${FILE_PATH}"

warn_secret_whitespace() {
  local key="$1"
  echo "⚠️ Warning: ${key} contains whitespace and may not load correctly with shell-style 'source ${FILE_PATH}'. Values are written raw."
}

warn_explicit_space() {
  local key="$1"
  echo "⚠️ Warning: ${key} contains unquoted whitespace and may not load correctly with shell-style 'source ${FILE_PATH}'. Values are written raw."
}

JQ_FILTER='
  def excluded_names:
    (
      $exclude
      | gsub(","; "\n")
      | split("\n")
      | map(gsub("^\\s+|\\s+$"; ""))
      | map(select(length > 0))
    )
    +
    (
      if ($include_github_token | ascii_downcase) == "true" then
        []
      else
        ["GITHUB_TOKEN", "github_token"]
      end
    );

  (excluded_names) as $excluded
  | to_entries[]
  | select((.key as $key | $excluded | index($key)) | not)
'

# Add secrets_json if provided
if [ "$SECRETS_PROVIDED" = "true" ]; then
  echo "✓ Adding secrets from secrets_json (auto-dump mode)"

  echo "$SECRETS_JSON" | jq -r \
    --arg exclude "${EXCLUDE_VARS:-}" \
    --arg include_github_token "${INCLUDE_GITHUB_TOKEN:-false}" \
    "${JQ_FILTER} | select((.value | tostring | test(\"[ \\t\\r\\n]\"))) | .key" |
    while IFS= read -r key; do
      warn_secret_whitespace "$key"
    done

  echo "$SECRETS_JSON" | jq -r \
    --arg exclude "${EXCLUDE_VARS:-}" \
    --arg include_github_token "${INCLUDE_GITHUB_TOKEN:-false}" \
    "${JQ_FILTER} | \"\(.key)=\(.value)\"" >> "${FILE_PATH}"
fi

# Add explicit env_vars if provided (will override any duplicates from secrets_json)
if [ "$ENVVARS_PROVIDED" = "true" ]; then
  echo "✓ Adding explicit env_vars"
  while IFS= read -r line || [ -n "$line" ]; do
    if [[ "$line" == *=* ]]; then
      key="${line%%=*}"
      value="${line#*=}"
      if [[ "$key" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] &&
         [[ "$value" == *[[:space:]]* ]] &&
         [[ "$value" != \"* ]] &&
         [[ "$value" != \'* ]]; then
        warn_explicit_space "$key"
      fi
    fi
  done <<< "$ENV_VARS"

  echo "$ENV_VARS" >> "${FILE_PATH}"
fi

# Count variables
VAR_COUNT=$(grep -c "=" "${FILE_PATH}" || echo "0")
echo "✅ .env file created at ${FILE_PATH} with $VAR_COUNT variables"

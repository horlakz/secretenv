# SecretEnv Action

> A flexible GitHub Action that securely creates `.env` files from your repository secrets or custom environment variables.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## ✨ Features

- 🔐 **Secure**: Handles secrets safely without exposing them in logs
- 🚀 **Auto-dump mode**: Automatically include all repository secrets with one line
- 🎯 **Exclusions**: Skip selected secrets when auto-dumping
- 📝 **Explicit mode**: Manually specify exactly which variables you need
- 🔀 **Hybrid mode**: Combine both secrets and custom variables in one step
- 📁 **Flexible paths**: Write to any file location in your workflow
- ⚡ **Zero dependencies**: Uses tools already available on GitHub runners
- 🔄 **Reusable**: Perfect for CI/CD pipelines and multiple workflows

## 🚀 Quick Start

Add this to your workflow file:

```yaml
- name: Create .env file
  uses: horlakz/secretenv@v1
  with:
    secrets_json: ${{ toJSON(secrets) }}
```

That's it! All your repository secrets are now in a `.env` file.

## 📖 Usage

### Auto-dump All Secrets (Recommended)

The simplest approach - automatically includes all repository secrets:

```yaml
steps:
  - uses: actions/checkout@v4
  
  - name: Generate .env file
    uses: horlakz/secretenv@v1
    with:
      secrets_json: ${{ toJSON(secrets) }}
  
  - name: Run application
    run: npm start
```

### Explicit Environment Variables

Specify exactly which variables to include:

```yaml
- name: Generate .env file
  uses: horlakz/secretenv@v1
  with:
    env_vars: |
      DATABASE_URL=${{ secrets.DATABASE_URL }}
      API_KEY=${{ secrets.API_KEY }}
      NODE_ENV=production
      PORT=3000
```

### Custom File Path

Write to a specific location:

```yaml
- name: Generate production config
  uses: horlakz/secretenv@v1
  with:
    secrets_json: ${{ toJSON(secrets) }}
    file_path: ./config/.env.production
```

### Exclude Secrets from Auto-Dump

Skip selected repository secrets while still using auto-dump mode:

```yaml
- name: Generate .env file without selected secrets
  uses: horlakz/secretenv@v1
  with:
    secrets_json: ${{ toJSON(secrets) }}
    exclude_vars: |
      UNUSED_SECRET
      LEGACY_API_KEY
```

`exclude_vars` applies only to `secrets_json`. Variables listed in `env_vars` are always written because they are explicit.

SecretEnv also excludes GitHub's automatic `GITHUB_TOKEN` from auto-dump mode by default. If you intentionally need it in the generated file, opt in explicitly:

```yaml
- name: Generate .env with GITHUB_TOKEN
  uses: horlakz/secretenv@v1
  with:
    secrets_json: ${{ toJSON(secrets) }}
    include_github_token: true
```

### Hybrid Mode (Secrets + Custom Variables)

Combine repository secrets with additional environment-specific variables:

```yaml
- name: Generate .env with secrets and custom vars
  uses: horlakz/secretenv@v1
  with:
    secrets_json: ${{ toJSON(secrets) }}
    env_vars: |
      NODE_ENV=production
      PORT=8080
      BUILD_NUMBER=${{ github.run_number }}
      DEPLOY_TIME=$(date -u +%Y-%m-%dT%H:%M:%SZ)
```

This creates a `.env` file with all your secrets PLUS the custom variables you specify.

## 📋 Inputs

| Input | Description | Required | Default |
|-------|-------------|----------|---------|
| `secrets_json` | JSON string of all secrets from `toJSON(secrets)` | No* | - |
| `env_vars` | Multiline KEY=VALUE pairs | No* | - |
| `exclude_vars` | Comma- or newline-separated secret names to exclude from `secrets_json` | No | - |
| `include_github_token` | Include GitHub's automatic `GITHUB_TOKEN` from `secrets_json` auto-dump mode | No | `false` |
| `file_path` | Destination path for the .env file | No | `.env` |

\* **Note**: You must provide either `secrets_json` or `env_vars`, or both for hybrid mode.

## 🎯 Common Use Cases

### Multi-stage Deployments

```yaml
jobs:
  deploy-staging:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup staging environment
        uses: horlakz/secretenv@v1
        with:
          env_vars: |
            DATABASE_URL=${{ secrets.STAGING_DB_URL }}
            API_URL=https://api.staging.example.com
            ENVIRONMENT=staging
      
      - name: Deploy to staging
        run: ./deploy.sh

  deploy-production:
    runs-on: ubuntu-latest
    needs: deploy-staging
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup production environment
        uses: horlakz/secretenv@v1
        with:
          secrets_json: ${{ toJSON(secrets) }}
          file_path: .env.production
      
      - name: Deploy to production
        run: ./deploy.sh --production
```

### Docker Builds

```yaml
- name: Create .env for Docker
  uses: horlakz/secretenv@v1
  with:
    secrets_json: ${{ toJSON(secrets) }}

- name: Build Docker image
  run: docker build -t myapp:latest .

- name: Run container
  run: docker run --env-file .env myapp:latest
```

### Testing Workflows

```yaml
- name: Setup test environment
  uses: horlakz/secretenv@v1
  with:
    env_vars: |
      DATABASE_URL=postgresql://localhost:5432/test_db
      REDIS_URL=redis://localhost:6379
      NODE_ENV=test
      API_KEY=${{ secrets.TEST_API_KEY }}

- name: Run tests
  run: npm test
```

### Combining Secrets with Runtime Variables

**Single step (Recommended)**
```yaml
- name: Create .env with secrets and metadata
  uses: horlakz/secretenv@v1
  with:
    secrets_json: ${{ toJSON(secrets) }}
    env_vars: |
      BUILD_TIME=$(date -u +%Y-%m-%dT%H:%M:%SZ)
      GIT_SHA=${{ github.sha }}
      GIT_BRANCH=${{ github.ref_name }}
      ENVIRONMENT=production
```


## ⚠️ Values with Spaces and Private Keys

SecretEnv writes values exactly as received. It does not add quotes, escape newlines, or rewrite private keys. This keeps existing workflows compatible, but different `.env` consumers handle edge cases differently.

Values with spaces can be written:

```env
SMTP_FROM=Name Full
```

Many dotenv parsers accept this, but shell-style `source .env` treats the space as a command separator unless the value is quoted:

```env
SMTP_FROM="Name Full"
```

Multiline private keys are also written raw, but raw multiline `.env` values are not portable across every parser. For better compatibility, store private keys as escaped `\n`, base64, or in the exact format your app/framework dotenv parser expects.

When SecretEnv detects whitespace that may break shell-style loading, it warns with the variable name only and never prints the secret value.

## 🔒 Security Best Practices

- ✅ Never commit `.env` files to your repository
- ✅ Add `.env*` to your `.gitignore`
- ✅ Use GitHub Secrets for sensitive data
- ✅ Limit secret access to necessary workflows only
- ✅ Regularly rotate your secrets

## 🛠️ Requirements

- Works on all GitHub-hosted runners (`ubuntu-latest`, `macos-latest`, `windows-latest`)
- Uses `jq` for JSON parsing (pre-installed on all GitHub runners)

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙋 Support

If you encounter any issues or have questions:

- 🐛 [Report a bug](https://github.com/horlakz/secretenv/issues)
- 💡 [Request a feature](https://github.com/horlakz/secretenv/issues)
- 📖 [Read the documentation](https://github.com/horlakz/secretenv)

---

Made with ❤️ for the GitHub Actions community

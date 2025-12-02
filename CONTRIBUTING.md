# Contributing to SecretEnv Action

Thank you for your interest in contributing to SecretEnv Action! This document provides guidelines and instructions for contributing.

## 🤝 How to Contribute

### Reporting Bugs

If you find a bug, please create an issue with:
- Clear description of the problem
- Steps to reproduce
- Expected vs actual behavior
- Your GitHub Actions runner environment (OS, if relevant)
- Relevant workflow YAML snippet (with secrets redacted)

### Suggesting Features

We welcome feature suggestions! Please:
- Check if the feature has already been requested
- Clearly describe the use case
- Provide examples of how it would work
- Explain why it would be useful to others

### Submitting Pull Requests

1. **Fork the repository** and create a branch from `main`
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes**
   - Keep changes focused and atomic
   - Follow existing code style
   - Test your changes in a real GitHub Actions workflow

3. **Update documentation**
   - Update README.md if adding features
   - Add entry to CHANGELOG.md under "Unreleased" section
   - Update examples if relevant

4. **Commit your changes**
   ```bash
   git commit -m "Add feature: brief description"
   ```
   - Use clear, descriptive commit messages
   - Reference issue numbers when applicable

5. **Push and create Pull Request**
   ```bash
   git push origin feature/your-feature-name
   ```
   - Provide clear description of changes
   - Link related issues
   - Include testing evidence if possible

## 🧪 Testing

Before submitting a PR, test your changes:

1. Create a test repository or use a fork
2. Reference your branch in a workflow:
   ```yaml
   uses: your-username/secretenv@your-branch
   ```
3. Verify it works with all three modes (auto-dump, explicit, hybrid)
4. Test edge cases (empty inputs, special characters, etc.)

## 📝 Code Style

- Use clear, descriptive variable names
- Add comments for complex logic
- Keep bash scripts POSIX-compliant when possible
- Use proper error handling with meaningful messages

## 🔒 Security

- Never commit secrets or sensitive data
- Ensure secrets aren't exposed in logs or error messages
- Test with dummy secrets only
- Report security vulnerabilities privately via GitHub Security Advisories

## 📄 License

By contributing, you agree that your contributions will be licensed under the MIT License.

## ❓ Questions?

Feel free to open an issue with the "question" label if you need help or clarification.

---

Thank you for contributing! 🎉

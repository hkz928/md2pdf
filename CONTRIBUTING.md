# Contributing to md-to-pdf

Thanks for your interest in contributing!

## How to Contribute

### Bug Reports

Open an issue with:
- Your OS version
- pandoc version (`pandoc --version`)
- Chrome version
- The command you ran
- Error output

### Feature Requests

Open an issue describing:
- What problem you're trying to solve
- Your proposed solution (if any)
- Why the current behavior doesn't work for your use case

### Pull Requests

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Test with sample `.md` files containing WebP images
5. Submit a PR with a clear description

### Development

The project is intentionally simple — a single bash script. Guidelines:

- Keep it POSIX-compatible where possible
- Test with filenames containing spaces and Unicode characters
- Ensure `set -euo pipefail` is not broken by your changes
- Add comments for non-obvious logic

## Code Style

- Shell scripts: 2-space indent, lowercase variable names, `[[ ]]` for tests
- Comments in English
- Error messages prefixed with `[ERROR]`

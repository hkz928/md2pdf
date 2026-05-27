# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-05-27

### Added
- Initial release
- `batch_convert.sh` — Core batch conversion script
- `install.sh` — Cross-platform dependency installer (macOS + Linux)
- Two-stage pipeline: pandoc (md→html) + Chrome headless (html→pdf)
- Native WebP image support via Chrome/Chromium rendering
- Cross-platform Chrome/Chromium auto-detection (macOS, Debian, Fedora, Arch)
- Incremental conversion (skips existing PDFs)
- Unicode filename support (Chinese, Japanese, Korean)
- Dependency checking with actionable error messages
- Progress reporting with file sizes
- `--no-pdf-header-footer` for clean output
- Full documentation: README, usage guide, examples, contributing guide

# md-to-pdf

> Batch convert Markdown files to PDF — with first-class WebP image support.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: macOS | Linux](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey)]()

## Why?

Pandoc is great for Markdown-to-PDF conversion — until you hit **WebP images**. Pandoc's native PDF engines (LaTeX, wkhtmltopdf) choke on WebP, leaving your image-heavy documents broken.

**md-to-pdf** solves this with a two-stage pipeline:
1. **Pandoc** converts `.md` → `.html` (preserving relative image paths)
2. **Chrome headless** renders `.html` → `.pdf` (native WebP support)

No WebP conversion needed. No broken images. Just works.

## Installation

```bash
# One command to install all dependencies (pandoc + Chrome/Chromium)
bash install.sh
```

The installer auto-detects your OS and package manager:

| OS | pandoc | Browser |
|----|--------|---------|
| **macOS** | Homebrew | Google Chrome |
| **Ubuntu/Debian** | apt | Chromium |
| **Fedora/RHEL** | dnf | Chromium |
| **Arch** | pacman | Chromium |

If you already have pandoc and Chrome, skip to Quick Start.

## Quick Start

```bash
# Convert all .md files in a directory to PDF
bash batch_convert.sh /path/to/markdown/files

# Output to a custom directory
bash batch_convert.sh /path/to/markdown/files /path/to/output
```

PDFs are saved to `<source-dir>/pdf/` by default. Existing PDFs are skipped (safe for incremental runs).

## Requirements

- **pandoc** ≥ 2.0
- **Google Chrome** or **Chromium** (any recent version with headless support)
- Bash ≥ 4.0

## Features

- **WebP-native**: Chrome headless renders WebP images natively — no pre-conversion
- **Incremental**: Skips files with existing PDFs, safe to re-run
- **Large file support**: Handles 100+ image documents (produces 50-100MB PDFs)
- **Unicode-ready**: Full support for Chinese/Japanese/Korean filenames and content
- **Zero config**: Two dependencies, one script, done

## How It Works

```
┌──────────┐    pandoc     ┌──────────┐   Chrome     ┌──────────┐
│  .md     │ ───────────→ │  .html   │ ──────────→ │  .pdf    │
│ (WebP)   │               │ (interim)│  headless    │ (final)  │
└──────────┘               └──────────┘              └──────────┘
```

1. Pandoc reads the `.md` file and produces a self-contained `.html` file with `<img>` tags
2. Chrome headless loads the `.html` (resolving relative image paths) and prints to `.pdf`
3. The intermediate `.html` is cleaned up

## Use Cases

- Converting exported Obsidian/Notion notes with embedded WebP screenshots
- Archiving image-heavy documentation as searchable PDFs
- Batch processing course materials, slide decks, or tutorial pages
- Replacing disk-heavy `.md` + `assets/` directories with compact PDFs

## Example

```bash
$ ls notes/
  tutorial-01.md
  tutorial-02.md
  assets/
    tutorial-01_01.webp
    tutorial-01_02.webp
    tutorial-02_01.webp

$ bash batch_convert.sh notes/
  [处理] tutorial-01 ...
    [OK] tutorial-01.pdf (12M)
  [处理] tutorial-02 ...
    [OK] tutorial-02.pdf (8.4M)
  ===== 完成 =====
  总数: 2
  成功: 2
  失败: 0

$ ls notes/pdf/
  tutorial-01.pdf
  tutorial-02.pdf
```

## Documentation

- [Usage Guide](docs/usage.md) — Detailed options and troubleshooting
- [Examples](examples/README.md) — Real-world conversion scenarios
- [Changelog](CHANGELOG.md) — Version history

## Contributing

Bug reports and feature requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT — see [LICENSE](LICENSE) for details.

## Related

- [Pandoc](https://pandoc.org/) — Universal document converter
- [Chrome DevTools Protocol](https://chromedevtools.github.io/devtools-protocol/) — Headless browser API
- [Typora](https://typora.io/) — Markdown editor with native WebP export (GUI only)

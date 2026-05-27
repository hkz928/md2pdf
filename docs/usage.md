# Usage Guide

## Installation

### Automatic (recommended)

```bash
git clone <repo-url>
cd md-to-pdf
bash install.sh
```

The installer detects your OS and installs both dependencies:

```bash
$ bash install.sh
[INFO]  Detected OS: macos
[INFO]  Installing pandoc...
[INFO]  pandoc installed: pandoc 3.1
[INFO]  Chrome/Chromium already installed

=========================================
  Verification
=========================================
pandoc:  pandoc 3.1
chrome:  /Applications/Google Chrome.app/Contents/MacOS/Google Chrome

[INFO]  All dependencies installed. Ready to use:
  bash batch_convert.sh <source-dir>
```

### Manual

If you prefer to install dependencies yourself:

| Dependency | macOS | Ubuntu/Debian | Fedora | Arch |
|-----------|-------|---------------|--------|------|
| **pandoc** | `brew install pandoc` | `sudo apt install pandoc` | `sudo dnf install pandoc` | `sudo pacman -S pandoc` |
| **Chrome** | Pre-installed, or `brew install --cask google-chrome` | `sudo apt install chromium-browser` | `sudo dnf install chromium` | `sudo pacman -S chromium` |

> **Note**: On Linux, Chromium (open-source Chrome) works as a drop-in replacement. The script auto-detects both.

## Basic Usage

```bash
bash batch_convert.sh <source-directory> [output-directory]
```

### Arguments

| Argument | Required | Default | Description |
|----------|----------|---------|-------------|
| `source-dir` | Yes | — | Directory containing `.md` files |
| `output-dir` | No | `<source-dir>/pdf` | Where to save generated PDFs |

## Examples

### Convert all .md files in a directory

```bash
bash batch_convert.sh ./my-notes
```

Output: `./my-notes/pdf/*.pdf`

### Custom output directory

```bash
bash batch_convert.sh ./my-notes ./exports
```

Output: `./exports/*.pdf`

### Incremental re-run

The script skips files that already have a corresponding PDF. Safe to re-run:

```bash
# First run — converts 10 files
bash batch_convert.sh ./notes
# Total: 10, Success: 10

# Add 2 new .md files, run again — only converts the 2 new ones
bash batch_convert.sh ./notes
# Total: 12, Success: 12 (10 skipped, 2 converted)
```

## How It Works

### Pipeline

```
Stage 1 (pandoc):         Stage 2 (Chrome headless):
┌──────────────┐          ┌──────────────────────┐
│ tutorial.md  │          │  tutorial.html        │
│ ![](a.webp)  │ pandoc   │  <img src="a.webp">   │  Chrome
│ ![](b.webp)  │ ──────→ │  <img src="b.webp">   │ ──────→ tutorial.pdf
└──────────────┘          └──────────────────────┘
```

1. **Pandoc** reads the markdown, resolves `![alt](path)` to `<img src="path">` tags, and wraps it in a minimal HTML document with default styles
2. **Chrome headless** loads the HTML file, renders all images (including WebP), and prints to PDF via `--print-to-pdf`
3. The intermediate HTML file is deleted

### Why two stages?

Pandoc's built-in PDF engines (LaTeX via `--pdf-engine=xelatex`, `wkhtmltopdf`) cannot render WebP images. Chrome's rendering engine has native WebP support since Chrome 32+, making it the most reliable renderer for modern image formats.

## Image Path Handling

The script runs `pandoc` from the **source directory**, so relative image paths resolve correctly:

```
source-dir/
├── tutorial.md          # references: ![](assets/img.webp)
├── assets/
│   └── img.webp          # ← resolves correctly
└── pdf/
    └── tutorial.pdf      # ← output
```

If images fail to render, check that:
- Image files exist at the paths referenced in the markdown
- Paths are relative (not absolute URLs unless they're web URLs)

## Troubleshooting

### "pandoc not found" / "Google Chrome not found"

Run the installer first — it handles both:

```bash
bash install.sh
```

### Manual Chrome path

If Chrome is installed at a non-standard location, set the `CHROME` variable before running:

```bash
CHROME=/opt/my-custom-chrome bash batch_convert.sh ./notes
```

Or export it for the session:

```bash
export CHROME=/opt/my-custom-chrome
bash batch_convert.sh ./notes
```

### headless: cannot connect to X server (Linux)

On headless Linux servers, install a virtual display:

```bash
# Ubuntu/Debian
sudo apt install xvfb
xvfb-run bash batch_convert.sh ./notes

# Or set DISPLAY to a virtual framebuffer
export DISPLAY=:99
Xvfb :99 -screen 0 1024x768x24 &
bash batch_convert.sh ./notes
```

### Images not rendering in PDF

1. Verify image files exist at the referenced paths
2. Check image format — Chrome supports: PNG, JPEG, WebP, GIF, SVG, BMP
3. For web URLs, ensure network access during conversion

### PDF is too large

Image-heavy documents (100+ high-res images) can produce 50-100MB PDFs. Options:
- Resize source images before conversion
- Use `--print-to-pdf-no-header` (not yet implemented)
- Consider splitting large documents into smaller ones

### "SSL handshake failed" warnings

These are harmless. Chrome attempts OCSP/CRL checks during headless mode and logs warnings when they fail. The PDF still renders correctly.

## Advanced

### Custom Chrome flags

To add Chrome flags (e.g., custom paper size), edit the Chrome invocation in `batch_convert.sh`:

```bash
"$CHROME" \
    --headless \
    --disable-gpu \
    --no-pdf-header-footer \
    --print-to-pdf="$pdf_out" \
    "file://${abs_html}"
```

Common Chrome PDF flags:
- `--no-pdf-header-footer` — Remove default header/footer
- `--print-to-pdf-no-header` — Alternative header removal
- Paper size is auto-detected from content

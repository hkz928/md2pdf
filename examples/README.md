# Examples

Real-world scenarios for using md-to-pdf.

## Example 1: Obsidian Vault Export

**Scenario**: You exported notes from Obsidian. Each `.md` file has embedded WebP screenshots in an `assets/` folder. You want PDFs for sharing.

```bash
$ tree exported-notes/
exported-notes/
├── oil-reservoir-engineering.md     # 233 WebP images
├── reservoir-simulation.md          # 152 WebP images
├── well-test-analysis.md            # 93 WebP images
└── assets/
    ├── oil-reservoir-engineering_01.webp
    ├── oil-reservoir-engineering_02.webp
    ├── ... (3000+ images, 250MB total)
    └── well-test-analysis_93.webp

$ bash batch_convert.sh exported-notes/
=========================================
  md-to-pdf — Batch Markdown to PDF
  Source : exported-notes/
  Output : exported-notes//pdf
=========================================

[ 1] oil-reservoir-engineering ...
      [OK] oil-reservoir-engineering.pdf (47M)
[ 2] reservoir-simulation ...
      [OK] reservoir-simulation.pdf (43M)
[ 3] well-test-analysis ...
      [OK] well-test-analysis.pdf (24M)

=========================================
  Summary
  Total  : 3
  Success: 3
  Failed : 0
=========================================
```

**Result**: 250MB of markdown + assets → 114MB of clean PDFs.

## Example 2: Selective Conversion

**Scenario**: You have 50 `.md` files but only want to convert 10 specific ones. Move them to a temp directory first:

```bash
mkdir /tmp/to-convert
cp tutorial-{01,05,12,18,25}.md /tmp/to-convert/
bash batch_convert.sh /tmp/to-convert ./output
```

## Example 3: Post-Conversion Cleanup

**Scenario**: After converting, replace `.md` files with `.pdf` files and delete orphaned image assets to save disk space.

```bash
# 1. Convert
bash batch_convert.sh ./my-notes

# 2. Move PDFs out of pdf/ subdirectory
mv ./my-notes/pdf/*.pdf ./my-notes/
rmdir ./my-notes/pdf/

# 3. Delete original .md files
rm ./my-notes/*.md

# 4. Optionally clean up orphaned assets
# (Do this ONLY if you're sure no other .md files reference these assets)
rm -rf ./my-notes/assets/
```

**Space saved**: 250MB → ~100MB (60% reduction, depending on content).

## Example 4: CI/CD Pipeline

**Scenario**: Auto-convert documentation markdown to PDF as part of a build pipeline.

```yaml
# .github/workflows/build-docs.yml
name: Build Documentation PDFs

on:
  push:
    paths:
      - 'docs/**/*.md'

jobs:
  pdf:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install dependencies
        run: brew install pandoc
      - name: Convert docs to PDF
        run: bash batch_convert.sh docs/ build/pdf/
      - name: Upload PDFs
        uses: actions/upload-artifact@v4
        with:
          name: documentation-pdfs
          path: build/pdf/
```

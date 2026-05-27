#!/bin/bash
# =============================================================================
# batch_convert.sh — Batch convert Markdown files to PDF (WebP-native)
# =============================================================================
# Version: 1.0.0
# License: MIT
#
# Two-stage pipeline:
#   1. pandoc:  .md → .html  (preserves relative image paths)
#   2. Chrome:  .html → .pdf  (renders WebP images natively)
#
# Usage:
#   bash batch_convert.sh <source-dir> [output-dir]
#
# Dependencies:
#   - pandoc (brew install pandoc)
#   - Google Chrome (macOS default path)
# =============================================================================

set -euo pipefail

# --- Configuration -----------------------------------------------------------
SRC_DIR="${1:-}"
OUT_DIR="${2:-$SRC_DIR/pdf}"

# --- Auto-detect Chrome/Chromium ----------------------------------------------
find_chrome() {
    for candidate in \
        "google-chrome" \
        "google-chrome-stable" \
        "chromium" \
        "chromium-browser" \
        "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"; do
        if command -v "$candidate" &>/dev/null; then
            command -v "$candidate"
            return 0
        elif [ -f "$candidate" ]; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}

CHROME=$(find_chrome 2>/dev/null || echo "")

# --- Usage -------------------------------------------------------------------
if [ -z "$SRC_DIR" ] || [ ! -d "$SRC_DIR" ]; then
    echo "Usage: bash batch_convert.sh <source-dir> [output-dir]"
    echo ""
    echo "Arguments:"
    echo "  source-dir    Directory containing .md files to convert"
    echo "  output-dir    Where to save PDFs (default: <source-dir>/pdf)"
    echo ""
    echo "Examples:"
    echo "  bash batch_convert.sh ./notes"
    echo "  bash batch_convert.sh ./notes ./output"
    exit 1
fi

# --- Dependency checks -------------------------------------------------------
check_dependency() {
    local name="$1"
    local check_cmd="$2"
    local install_cmd="$3"

    if ! eval "$check_cmd" &>/dev/null; then
        echo "[ERROR] $name not found."
        echo "        Install: $install_cmd"
        exit 1
    fi
}

check_dependency "pandoc" "command -v pandoc" "bash install.sh"

if [ -z "$CHROME" ] || [ ! -f "$CHROME" ]; then
    echo "[ERROR] Google Chrome / Chromium not found."
    echo "        Run: bash install.sh"
    echo "        Or set the CHROME variable in this script to your Chrome binary path."
    exit 1
fi

# --- Main --------------------------------------------------------------------
mkdir -p "$OUT_DIR"

SUCCESS=0
FAIL=0
TOTAL=0

echo "========================================="
echo "  md-to-pdf — Batch Markdown to PDF"
echo "  Source : $SRC_DIR"
echo "  Output : $OUT_DIR"
echo "========================================="
echo ""

for md in "$SRC_DIR"/*.md; do
    [ -f "$md" ] || continue
    TOTAL=$((TOTAL + 1))
    base=$(basename "$md" .md)
    pdf_out="$OUT_DIR/${base}.pdf"

    # Skip if PDF already exists (incremental-safe)
    if [ -f "$pdf_out" ]; then
        size=$(ls -lh "$pdf_out" | awk '{print $5}')
        echo "[SKIP] $base.pdf ($size) — already exists"
        SUCCESS=$((SUCCESS + 1))
        continue
    fi

    echo "[$(printf '%2d' $TOTAL)] $base ..."

    # Stage 1: Markdown → HTML
    html_file="${base}.html"
    if ! pandoc "$md" -o "$html_file" -s --metadata title="$base" 2>/dev/null; then
        echo "      [FAIL] pandoc conversion failed"
        FAIL=$((FAIL + 1))
        rm -f "$html_file"
        continue
    fi

    # Stage 2: HTML → PDF (Chrome headless)
    abs_html="$(cd "$SRC_DIR" && pwd)/${html_file}"
    if ! "$CHROME" --headless --disable-gpu --no-pdf-header-footer --print-to-pdf="$pdf_out" "file://${abs_html}" 2>/dev/null; then
        echo "      [FAIL] Chrome rendering failed"
        FAIL=$((FAIL + 1))
        rm -f "$html_file"
        continue
    fi

    # Cleanup intermediate HTML
    rm -f "$html_file"

    if [ -f "$pdf_out" ]; then
        size=$(ls -lh "$pdf_out" | awk '{print $5}')
        echo "      [OK] $base.pdf ($size)"
        SUCCESS=$((SUCCESS + 1))
    else
        echo "      [FAIL] PDF not generated"
        FAIL=$((FAIL + 1))
    fi
done

echo ""
echo "========================================="
echo "  Summary"
echo "  Total  : $TOTAL"
echo "  Success: $SUCCESS"
echo "  Failed : $FAIL"
echo "========================================="

exit $((FAIL > 0 ? 1 : 0))

#!/bin/bash
# =============================================================================
# install.sh — Install dependencies for md-to-pdf
# =============================================================================
# Detects OS and installs:
#   - pandoc (universal document converter)
#   - Google Chrome / Chromium (headless PDF renderer)
#
# Usage:
#   bash install.sh
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

info()    { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*"; }

# --- Detect OS ----------------------------------------------------------------
detect_os() {
    case "$(uname -s)" in
        Darwin)  echo "macos" ;;
        Linux)   echo "linux" ;;
        *)       echo "unknown" ;;
    esac
}

OS=$(detect_os)
info "Detected OS: $OS"

# --- Install pandoc -----------------------------------------------------------
install_pandoc() {
    if command -v pandoc &>/dev/null; then
        info "pandoc already installed: $(pandoc --version | head -1)"
        return 0
    fi

    info "Installing pandoc..."

    case "$OS" in
        macos)
            if command -v brew &>/dev/null; then
                brew install pandoc
            else
                error "Homebrew not found. Install it first: https://brew.sh"
                return 1
            fi
            ;;
        linux)
            if command -v apt-get &>/dev/null; then
                sudo apt-get update -qq
                sudo apt-get install -y -qq pandoc
            elif command -v dnf &>/dev/null; then
                sudo dnf install -y pandoc
            elif command -v pacman &>/dev/null; then
                sudo pacman -S --noconfirm pandoc
            else
                error "Unsupported Linux package manager."
                error "Install pandoc manually: https://pandoc.org/installing.html"
                return 1
            fi
            ;;
        *)
            error "Unsupported OS. Install pandoc manually: https://pandoc.org/installing.html"
            return 1
            ;;
    esac

    if command -v pandoc &>/dev/null; then
        info "pandoc installed: $(pandoc --version | head -1)"
    else
        error "pandoc installation failed"
        return 1
    fi
}

# --- Install Chrome / Chromium ------------------------------------------------
install_chrome() {
    # Check if Chrome or Chromium is already available
    if command -v google-chrome &>/dev/null || \
       command -v google-chrome-stable &>/dev/null || \
       command -v chromium &>/dev/null || \
       command -v chromium-browser &>/dev/null || \
       [ -f "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" ]; then
        info "Chrome/Chromium already installed"
        return 0
    fi

    warn "Chrome not found. Installing..."

    case "$OS" in
        macos)
            if command -v brew &>/dev/null; then
                brew install --cask google-chrome 2>/dev/null || {
                    warn "Could not install Chrome via Homebrew."
                    warn "Download manually: https://www.google.com/chrome/"
                    return 1
                }
            else
                warn "Homebrew not found."
                warn "Download Chrome manually: https://www.google.com/chrome/"
                return 1
            fi
            ;;
        linux)
            if command -v apt-get &>/dev/null; then
                # Debian/Ubuntu — install Chromium (lighter than full Chrome)
                info "Installing Chromium (open-source Chrome)..."
                sudo apt-get update -qq
                sudo apt-get install -y -qq chromium-browser 2>/dev/null || {
                    # Fallback: try Google Chrome
                    warn "Chromium not available, trying Google Chrome..."
                    wget -q -O /tmp/google-chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
                    sudo dpkg -i /tmp/google-chrome.deb 2>/dev/null || sudo apt-get install -f -y
                    rm -f /tmp/google-chrome.deb
                }
            elif command -v dnf &>/dev/null; then
                sudo dnf install -y chromium
            elif command -v pacman &>/dev/null; then
                sudo pacman -S --noconfirm chromium
            else
                warn "Unsupported package manager. Install Chrome/Chromium manually."
                return 1
            fi
            ;;
    esac

    # Verify
    if find_chrome &>/dev/null; then
        info "Chrome/Chromium installed: $(find_chrome)"
    else
        warn "Chrome/Chromium installation may have failed."
        warn "You can still run batch_convert.sh if Chrome is installed at a known path."
    fi
}

# --- Find Chrome binary path --------------------------------------------------
find_chrome() {
    # This function is used by batch_convert.sh too
    # Priority: google-chrome > chromium > macOS path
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

# --- Main ---------------------------------------------------------------------
echo ""
echo "========================================="
echo "  md-to-pdf — Dependency Installer"
echo "========================================="
echo ""

install_pandoc
echo ""
install_chrome
echo ""

# --- Summary ------------------------------------------------------------------
echo "========================================="
echo "  Verification"
echo "========================================="

FAIL=0

echo -n "pandoc:  "
if command -v pandoc &>/dev/null; then
    echo -e "${GREEN}$(pandoc --version | head -1)${NC}"
else
    echo -e "${RED}NOT FOUND${NC}"
    FAIL=1
fi

echo -n "chrome:  "
if CHROME=$(find_chrome 2>/dev/null); then
    echo -e "${GREEN}$CHROME${NC}"
else
    echo -e "${RED}NOT FOUND${NC}"
    FAIL=1
fi

echo ""
if [ "$FAIL" -eq 0 ]; then
    info "All dependencies installed. Ready to use:"
    echo "  bash batch_convert.sh <source-dir>"
else
    error "Some dependencies are missing. Please install them manually."
    exit 1
fi

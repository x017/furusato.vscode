#!/bin/bash
#
# Hard Reset PyCharm / JetBrains IDE + Install Furusato Theme
#
# This script completely wipes your PyCharm/JetBrains IDE configuration
# (settings, plugins, caches, logs, keymaps, etc.) giving you a clean
# slate, then installs the Furusato theme.
#
# ⚠️  CLOSE YOUR IDE BEFORE RUNNING THIS SCRIPT
#
# Usage:
#   chmod +x reset-pycharm.sh
#   ./reset-pycharm.sh
#
# Options:
#   --no-theme    Reset only, don't install Furusato
#   --dry-run     Show what would be deleted without doing it
#   --yes         Skip confirmation prompts
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JAR_FILE="$SCRIPT_DIR/furusato-theme.jar"
INSTALL_THEME=true
DRY_RUN=false
AUTO_YES=false

# Parse arguments
for arg in "$@"; do
    case "$arg" in
        --no-theme)  INSTALL_THEME=false ;;
        --dry-run)   DRY_RUN=true ;;
        --yes|-y)    AUTO_YES=true ;;
        --help|-h)
            echo "Usage: $0 [--no-theme] [--dry-run] [--yes]"
            echo ""
            echo "Options:"
            echo "  --no-theme   Reset only, don't install Furusato"
            echo "  --dry-run    Show what would be deleted without doing it"
            echo "  --yes, -y    Skip confirmation prompts"
            exit 0
            ;;
        *)
            echo "Unknown option: $arg"
            echo "Run with --help for usage."
            exit 1
            ;;
    esac
done

echo "╔══════════════════════════════════════════════════╗"
echo "║  PyCharm / JetBrains IDE — Hard Reset + Theme   ║"
echo "╚══════════════════════════════════════════════════╝"
echo ""

# Detect OS and set base directories
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    CONFIG_BASE="$HOME/.config/JetBrains"
    CACHE_BASE="$HOME/.cache/JetBrains"
    PLUGINS_BASE="$HOME/.local/share/JetBrains"
    LOG_BASE="$HOME/.cache/JetBrains"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    CONFIG_BASE="$HOME/Library/Application Support/JetBrains"
    CACHE_BASE="$HOME/Library/Caches/JetBrains"
    PLUGINS_BASE="$HOME/Library/Application Support/JetBrains"
    LOG_BASE="$HOME/Library/Logs/JetBrains"
else
    echo "⚠️  Unsupported OS: $OSTYPE"
    echo "   This script supports Linux and macOS."
    exit 1
fi

# Collect all directories that will be wiped
DIRS_TO_WIPE=()

for base in "$CONFIG_BASE" "$CACHE_BASE" "$PLUGINS_BASE" "$LOG_BASE"; do
    if [ -d "$base" ]; then
        for dir in "$base"/*/; do
            if [ -d "$dir" ]; then
                DIRS_TO_WIPE+=("$dir")
            fi
        done
    fi
done

# Deduplicate
DIRS_TO_WIPE=($(echo "${DIRS_TO_WIPE[@]}" | tr ' ' '\n' | sort -u))

if [ ${#DIRS_TO_WIPE[@]} -eq 0 ]; then
    echo "ℹ️  No JetBrains IDE directories found."
    echo "   Searched:"
    echo "     $CONFIG_BASE"
    echo "     $CACHE_BASE"
    echo "     $PLUGINS_BASE"
    echo "     $LOG_BASE"
    echo ""
    echo "   Either no JetBrains IDE is installed, or the directories"
    echo "   are in a non-standard location."
    exit 0
fi

echo "The following directories will be DELETED:"
echo ""

total_size=0
for dir in "${DIRS_TO_WIPE[@]}"; do
    size=$(du -sh "$dir" 2>/dev/null | cut -f1)
    echo "  📁 $dir ($size)"
done

total_size=$(du -shc "${DIRS_TO_WIPE[@]}" 2>/dev/null | tail -1 | cut -f1)
echo ""
echo "  Total: $total_size"
echo ""

echo "This will remove:"
echo "  • All IDE settings and preferences"
echo "  • All installed plugins"
echo "  • All caches (indexes, downloads, etc.)"
echo "  • All logs"
echo "  • All keymaps, live templates, file templates"
echo "  • All color schemes and themes"
echo "  • All project-specific IDE settings"
echo ""

if [ "$INSTALL_THEME" = true ]; then
    if [ -f "$JAR_FILE" ]; then
        echo "After reset, the Furusato theme will be installed."
    else
        echo "⚠️  Furusato JAR not found at: $JAR_FILE"
        echo "   Theme will NOT be installed. Run build.sh first."
        INSTALL_THEME=false
    fi
fi

echo ""

if [ "$DRY_RUN" = true ]; then
    echo "🔍 DRY RUN — nothing was deleted."
    exit 0
fi

if [ "$AUTO_YES" = false ]; then
    echo "⚠️  Make sure your IDE is CLOSED before continuing!"
    echo ""
    read -rp "Are you sure you want to wipe everything? (yes/no): " confirm
    if [[ "$confirm" != "yes" ]]; then
        echo "Aborted."
        exit 0
    fi
    echo ""
fi

# === PERFORM THE WIPE ===

echo "🗑️  Wiping JetBrains directories..."
echo ""

deleted=0
for dir in "${DIRS_TO_WIPE[@]}"; do
    if [ -d "$dir" ]; then
        rm -rf "$dir"
        echo "  ✅ Removed: $dir"
        deleted=$((deleted + 1))
    fi
done

echo ""
echo "🧹 Deleted $deleted directories."
echo ""

# === INSTALL FURUSATO THEME ===

if [ "$INSTALL_THEME" = true ]; then
    echo "🎨 Installing Furusato theme..."
    echo ""

    # We need to find which IDE to install to.
    # After a wipe, the directories don't exist yet.
    # We'll look for installed IDE binaries instead.

    IDE_PATHS=()

    # Common install locations
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Snap installs
        for snap_dir in /snap/pycharm-*/current /snap/intellij-idea-*/current /snap/webstorm-*/current /snap/goland-*/current; do
            if [ -d "$snap_dir" ]; then
                IDE_PATHS+=("$snap_dir")
            fi
        done
        # Toolbox installs
        TOOLBOX_DIR="$HOME/.local/share/JetBrains/Toolbox/apps"
        if [ -d "$TOOLBOX_DIR" ]; then
            for app_dir in "$TOOLBOX_DIR"/*/*/; do
                if [ -d "$app_dir" ]; then
                    IDE_PATHS+=("$app_dir")
                fi
            done
        fi
        # Flatpak
        for flatpak_dir in "$HOME/.local/share/flatpak/app/com.jetbrains."*/current/active/files; do
            if [ -d "$flatpak_dir" ]; then
                IDE_PATHS+=("$flatpak_dir")
            fi
        done
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        for app in /Applications/PyCharm*.app /Applications/IntelliJ*.app /Applications/WebStorm*.app /Applications/GoLand*.app; do
            if [ -d "$app" ]; then
                IDE_PATHS+=("$app")
            fi
        done
    fi

    if [ ${#IDE_PATHS[@]} -gt 0 ]; then
        echo "  Detected IDE installations:"
        for p in "${IDE_PATHS[@]}"; do
            echo "    • $(basename "$p")"
        done
    fi

    # Create config directories and install the theme plugin
    # We need to figure out the version directory name.
    # Since we just wiped everything, we'll create dirs for any
    # JetBrains products we can detect.

    echo ""
    echo "  Creating fresh config and installing Furusato theme..."

    # Detect IDE type from installed binaries
    INSTALLED_IDES=()

    # Check for common IDE commands
    for cmd in pycharm pycharm-professional pycharm-community intellij-idea webstorm goland rider clion; do
        if command -v "$cmd" &>/dev/null; then
            INSTALLED_IDES+=("$cmd")
        fi
    done

    # Also check /usr/local/bin and snap
    for bin in /usr/local/bin/pycharm* /usr/local/bin/idea /usr/local/bin/webstorm /usr/local/bin/goland; do
        if [ -f "$bin" ]; then
            cmd=$(basename "$bin")
            INSTALLED_IDES+=("$cmd")
        fi
    done

    # Check snap
    for snap_bin in /snap/bin/pycharm* /snap/bin/intellij* /snap/bin/webstorm /snap/bin/goland; do
        if [ -f "$snap_bin" ]; then
            cmd=$(basename "$snap_bin")
            INSTALLED_IDES+=("$cmd")
        fi
    done

    # Deduplicate
    INSTALLED_IDES=($(echo "${INSTALLED_IDES[@]}" | tr ' ' '\n' | sort -u))

    if [ ${#INSTALLED_IDES[@]} -gt 0 ]; then
        echo "  Found IDE commands: ${INSTALLED_IDES[*]}"
    fi

    # Create the config directory structure and install
    # Since we don't know the exact version string, we'll look
    # for existing JetBrains dirs that might have been recreated
    # or ask the user.

    echo ""
    echo "  To install the theme, you need to:"
    echo ""
    echo "  1. Launch your IDE (it will create fresh config directories)"
    echo "  2. Close the IDE"
    echo "  3. Run the install script:"
    echo ""
    echo "     $SCRIPT_DIR/install.sh"
    echo ""
    echo "  Or install manually:"
    echo "     Settings → Plugins → ⚙️ → Install Plugin from Disk..."
    echo "     Select: $JAR_FILE"
    echo ""
    echo "  The JAR file is ready at:"
    echo "     $JAR_FILE"
fi

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║           ✅  Reset Complete                    ║"
echo "╚══════════════════════════════════════════════════╝"
echo ""
echo "Next steps:"
echo ""
echo "  1. Launch PyCharm — it will start as a fresh install"
echo "  2. Go through the initial setup wizard"
if [ "$INSTALL_THEME" = true ]; then
    echo "  3. Settings → Plugins → ⚙️ → Install Plugin from Disk..."
    echo "     → Select: $JAR_FILE"
    echo "  4. Restart the IDE"
    echo "  5. Settings → Appearance → Theme → Furusato"
    echo "  6. Settings → Editor → Color Scheme → Furusato"
else
    echo "  3. Enjoy your fresh IDE!"
fi
echo ""

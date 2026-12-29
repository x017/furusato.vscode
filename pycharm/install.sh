#!/bin/bash
# Furusato Theme Installer for JetBrains IDEs
# Copies the theme plugin JAR into the IDE's plugins/ directory.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JAR_FILE="$SCRIPT_DIR/furusato-theme.jar"

if [ ! -f "$JAR_FILE" ]; then
    echo "❌ Plugin JAR not found at: $JAR_FILE"
    echo "   Run build.sh first to create it."
    exit 1
fi

# Detect OS and set config base directory
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    CONFIG_BASE="$HOME/.config/JetBrains"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    CONFIG_BASE="$HOME/Library/Application Support/JetBrains"
else
    echo "⚠️  Unsupported OS for automatic installation."
    echo ""
    echo "Manual install:"
    echo "  1. Open your JetBrains IDE"
    echo "  2. Settings → Plugins → ⚙️ → Install Plugin from Disk..."
    echo "  3. Select: $JAR_FILE"
    echo "  4. Restart the IDE"
    echo "  5. Settings → Appearance → Theme → Furusato"
    exit 1
fi

echo "╔══════════════════════════════════════╗"
echo "║  Furusato Theme for JetBrains IDEs  ║"
echo "╚══════════════════════════════════════╝"
echo ""

# Find all JetBrains product directories
IDE_DIRS=()
for dir in "$CONFIG_BASE"/*/; do
    if [ -d "$dir" ]; then
        IDE_DIRS+=("$dir")
    fi
done

if [ ${#IDE_DIRS[@]} -eq 0 ]; then
    echo "❌ No JetBrains IDE configurations found at: $CONFIG_BASE"
    echo ""
    echo "Manual install:"
    echo "  1. Open your JetBrains IDE"
    echo "  2. Settings → Plugins → ⚙️ → Install Plugin from Disk..."
    echo "  3. Select: $JAR_FILE"
    echo "  4. Restart the IDE"
    exit 1
fi

echo "Found the following JetBrains IDE installations:"
echo ""

for i in "${!IDE_DIRS[@]}"; do
    name=$(basename "${IDE_DIRS[$i]}")
    echo "  $((i+1)). $name"
done

echo ""
echo "  a. Install to all"
echo ""

read -rp "Select option: " choice

if [[ "$choice" == "a" || "$choice" == "A" ]]; then
    for target in "${IDE_DIRS[@]}"; do
        plugins_dir="$target/plugins"
        mkdir -p "$plugins_dir"
        # Remove old installations
        rm -f "$plugins_dir/furusato-theme.jar"
        rm -rf "$plugins_dir/furusato-theme"
        cp "$JAR_FILE" "$plugins_dir/"
        echo "  ✅ Installed to $(basename "$target")"
    done
    echo ""
    echo "🎉 Theme plugin installed to all detected IDEs!"
    echo ""
    echo "To activate:"
    echo "  1. Restart your IDE"
    echo "  2. Settings → Appearance & Behavior → Appearance"
    echo "  3. Theme → Furusato"
    echo "  4. Editor → Color Scheme → Furusato"
    exit 0
fi

if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt ${#IDE_DIRS[@]} ]; then
    echo "❌ Invalid selection."
    exit 1
fi

target="${IDE_DIRS[$((choice-1))]}"
ide_name=$(basename "$target")
echo ""
echo "Installing to: $ide_name"

plugins_dir="$target/plugins"
mkdir -p "$plugins_dir"

# Remove old installations
if [ -f "$plugins_dir/furusato-theme.jar" ]; then
    rm -f "$plugins_dir/furusato-theme.jar"
    echo "  (replaced existing JAR installation)"
fi
if [ -d "$plugins_dir/furusato-theme" ]; then
    rm -rf "$plugins_dir/furusato-theme"
    echo "  (replaced existing directory installation)"
fi

cp "$JAR_FILE" "$plugins_dir/"

echo ""
echo "✅ Theme plugin installed successfully!"
echo ""
echo "To activate:"
echo "  1. Restart your IDE (fully — kill the process)"
echo "  2. Settings → Appearance & Behavior → Appearance"
echo "  3. Theme dropdown → select 'Furusato'"
echo "  4. Settings → Editor → Color Scheme → Furusato"
echo ""
echo "Installed to: $plugins_dir/furusato-theme.jar"

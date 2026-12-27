#!/bin/bash
# Furusato Theme Uninstaller for JetBrains IDEs

set -e

if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    CONFIG_BASE="$HOME/.config/JetBrains"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    CONFIG_BASE="$HOME/Library/Application Support/JetBrains"
else
    echo "⚠️  Unsupported OS. Remove the plugin manually:"
    echo "   Settings → Plugins → Installed → Furusato Theme → Uninstall"
    echo "   Or delete furusato-theme.jar from your IDE's plugins/ directory."
    exit 1
fi

echo "╔══════════════════════════════════════════╗"
echo "║  Furusato Theme Uninstaller (JetBrains) ║"
echo "╚══════════════════════════════════════════╝"
echo ""

if [ ! -d "$CONFIG_BASE" ]; then
    echo "❌ JetBrains config directory not found at: $CONFIG_BASE"
    exit 1
fi

removed=0
for dir in "$CONFIG_BASE"/*/; do
    ide_name=$(basename "$dir")
    found=false

    # JAR installation
    if [ -f "$dir/plugins/furusato-theme.jar" ]; then
        rm -f "$dir/plugins/furusato-theme.jar"
        echo "  🗑️  Removed JAR from $ide_name"
        found=true
    fi

    # Directory installation (legacy)
    if [ -d "$dir/plugins/furusato-theme" ]; then
        rm -rf "$dir/plugins/furusato-theme"
        if [ "$found" = true ]; then
            echo "      (also removed directory installation)"
        else
            echo "  🗑️  Removed plugin directory from $ide_name"
        fi
        found=true
    fi

    # Raw theme files (very legacy)
    if [ -f "$dir/themes/Furusato.icls" ] || [ -f "$dir/themes/Furusato.theme.json" ]; then
        rm -f "$dir/themes/Furusato.icls" "$dir/themes/Furusato.theme.json"
        if [ "$found" = true ]; then
            echo "      (also cleaned up legacy theme files)"
        else
            echo "  🗑️  Removed legacy theme files from $ide_name"
        fi
        found=true
    fi

    if [ "$found" = true ]; then
        removed=$((removed + 1))
    fi
done

if [ $removed -eq 0 ]; then
    echo "No Furusato theme installations found."
else
    echo ""
    echo "✅ Removed Furusato theme from $removed IDE(s)."
    echo "   Restart your IDE and switch to a different theme if needed."
fi

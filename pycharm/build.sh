#!/bin/bash
# Builds the Furusato theme plugin JAR from the furusato-theme/ directory.
# Run this after making changes to the theme files.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DIR="$SCRIPT_DIR/furusato-theme"
OUTPUT="$SCRIPT_DIR/furusato-theme.jar"

if [ ! -f "$PLUGIN_DIR/META-INF/plugin.xml" ]; then
    echo "❌ Plugin source not found at: $PLUGIN_DIR"
    exit 1
fi

# Remove old JAR
rm -f "$OUTPUT"

# Build new JAR (ZIP with .jar extension)
cd "$PLUGIN_DIR"
zip -r "$OUTPUT" META-INF/ themes/ -x "*.DS_Store"

echo "✅ Built: $OUTPUT ($(du -h "$OUTPUT" | cut -f1))"

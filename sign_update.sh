#!/bin/bash

# Sparkle Update Signing Script
# Signs a DMG file for Sparkle automatic updates

set -e

DMG_FILE="$1"
PRIVATE_KEY="${2:-sparkle_keys/appcast_private.pem}"

if [ -z "$DMG_FILE" ]; then
    echo "❌ Usage: $0 <dmg_file> [private_key_path]"
    echo ""
    echo "Example:"
    echo "  $0 build/ClipBridge-1.0.0.dmg"
    echo "  $0 build/ClipBridge-1.0.0.dmg sparkle_keys/appcast_private.pem"
    exit 1
fi

if [ ! -f "$DMG_FILE" ]; then
    echo "❌ Error: DMG file not found: $DMG_FILE"
    exit 1
fi

if [ ! -f "$PRIVATE_KEY" ]; then
    echo "❌ Error: Private key not found: $PRIVATE_KEY"
    echo ""
    echo "Generate keys first:"
    echo "  ./setup_sparkle.sh"
    exit 1
fi

echo "🔐 Signing DMG for Sparkle update..."
echo "   File: $DMG_FILE"
echo "   Key:  $PRIVATE_KEY"
echo ""

# Sign the DMG
SIGNATURE=$(bin/sign_update "$DMG_FILE" "$PRIVATE_KEY" 2>&1)

if [ $? -eq 0 ]; then
    echo "✅ DMG signed successfully!"
    echo ""
    echo "📝 Signature:"
    echo "$SIGNATURE"
    echo ""

    # Get file info
    FILE_SIZE=$(stat -f%z "$DMG_FILE" 2>/dev/null || stat -c%s "$DMG_FILE")
    FILE_NAME=$(basename "$DMG_FILE")
    VERSION=$(echo "$FILE_NAME" | sed -n 's/ClipBridge-\(.*\)\.dmg/\1/p')
    DATE=$(date -u +"%a, %d %b %Y %H:%M:%S GMT")

    echo ""
    echo "📋 Add this to your appcast.xml:"
    echo ""
    echo "<item>"
    echo "  <title>Version $VERSION</title>"
    echo "  <sparkle:version>$VERSION</sparkle:version>"
    echo "  <sparkle:shortVersionString>$VERSION</sparkle:shortVersionString>"
    echo "  <sparkle:minimumSystemVersion>11.0</sparkle:minimumSystemVersion>"
    echo "  <description>"
    echo "    <![CDATA["
    echo "      <h2>ClipBridge $VERSION</h2>"
    echo "      <p>Release notes here...</p>"
    echo "    ]]>"
    echo "  </description>"
    echo "  <pubDate>$DATE</pubDate>"
    echo "  <enclosure"
    echo "    url=\"https://yourdomain.com/releases/$FILE_NAME\""
    echo "    sparkle:edSignature=\"$SIGNATURE\""
    echo "    sparkle:version=\"$VERSION\""
    echo "    sparkle:shortVersionString=\"$VERSION\""
    echo "    length=\"$FILE_SIZE\""
    echo "    type=\"application/octet-stream\""
    echo "  />"
    echo "</item>"
    echo ""

else
    echo "❌ Failed to sign DMG"
    echo "   Error: $SIGNATURE"
    exit 1
fi

#!/bin/bash

# Sparkle Setup Script for ClipBridge
# This script helps set up Sparkle for automatic updates

set -e

SPARKLE_VERSION="2.5.2"
SPARKLE_DIR="Sparkle"
KEYS_DIR="sparkle_keys"

echo "🚀 Sparkle Setup for ClipBridge"
echo "================================"
echo ""

# Check if Homebrew is installed
if ! command -v brew &> /dev/null; then
    echo "❌ Homebrew not found. Installing..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Install Sparkle if not already installed
if ! command -v generate_keys &> /dev/null; then
    echo "📦 Installing Sparkle..."
    brew install sparkle
else
    echo "✓ Sparkle already installed"
fi

echo ""
echo "🔑 Generating Ed25519 signing keys..."
echo ""

# Create keys directory
mkdir -p "$KEYS_DIR"

# Generate keys
generate_keys

# Move keys to our directory
if [ -f "appcast.pem" ] && [ -f "appcast_private.pem" ]; then
    mv appcast.pem "$KEYS_DIR/"
    mv appcast_private.pem "$KEYS_DIR/"

    echo ""
    echo "✅ Keys generated successfully!"
    echo ""
    echo "📁 Keys saved to: $KEYS_DIR/"
    echo "  - appcast.pem (public key) - Add this to Info.plist"
    echo "  - appcast_private.pem (private key) - Keep this secret!"
    echo ""
    echo "⚠️  IMPORTANT:"
    echo "   1. Never commit appcast_private.pem to git"
    echo "   2. Keep appcast_private.pem in a secure location"
    echo "   3. Backup appcast_private.pem to a safe place"
    echo "   4. Add $KEYS_DIR/ to .gitignore"
    echo ""

    # Extract public key for Info.plist
    PUBLIC_KEY=$(grep -v "BEGIN PUBLIC KEY" "$KEYS_DIR/appcast.pem" | grep -v "END PUBLIC KEY" | tr -d '\n')

    echo "📝 Add this to your Info.plist:"
    echo ""
    echo "<key>SUPublicEDKey</key>"
    echo "<string>$PUBLIC_KEY</string>"
    echo ""

    # Add to .gitignore if not already there
    if ! grep -q "sparkle_keys" .gitignore 2>/dev/null; then
        echo "" >> .gitignore
        echo "# Sparkle keys (NEVER commit these)" >> .gitignore
        echo "sparkle_keys/" >> .gitignore
        echo "appcast*.pem" >> .gitignore
        echo "✓ Added sparkle_keys/ to .gitignore"
    fi

else
    echo "❌ Failed to generate keys"
    echo "   Please check that Sparkle is properly installed"
    exit 1
fi

echo ""
echo "🎯 Next Steps:"
echo ""
echo "1. Update Package.swift to include Sparkle dependency:"
echo ""
echo "   .package(url: \"https://github.com/sparkle-project/Sparkle.git\", from: \"2.0.0\")"
echo ""
echo "2. Add UpdateManager.swift to your project"
echo ""
echo "3. Configure Info.plist with:"
echo "   - SUFeedURL (your appcast.xml URL)"
echo "   - SUPublicEDKey (from above)"
echo "   - Other SU keys"
echo ""
echo "4. Sign your first release:"
echo "   ./sign_update.sh build/ClipBridge-1.0.0.dmg"
echo ""
echo "5. Create appcast.xml with the signature"
echo ""
echo "For detailed instructions, see AUTO_UPDATE_SETUP.md"
echo ""
echo "✨ Setup complete!"

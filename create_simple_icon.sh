#!/bin/bash

# ClipBridge Simple Icon Generator
# Creates a basic app icon using macOS built-in tools

set -e

ICON_DIR="ClipBridge/Assets.xcassets/AppIcon.appiconset"
BASE_SIZE=1024

echo "🎨 Creating ClipBridge app icons..."
echo ""

# Create a temporary directory
TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

# Create base icon using ImageMagick (if available) or sips
if command -v convert &> /dev/null; then
    echo "✓ Using ImageMagick..."

    # Create a clipboard icon with ImageMagick
    convert -size ${BASE_SIZE}x${BASE_SIZE} xc:none \
        -fill "#3498db" \
        -draw "roundRectangle 256,150 768,850 40,40" \
        -fill "#95a5a6" \
        -draw "roundRectangle 412,70 612,250 30,30" \
        -fill "#3498db" \
        -draw "roundRectangle 446,130 578,250 20,20" \
        -fill "white" \
        -draw "roundRectangle 276,290 764,840 20,20" \
        -fill "#bdc3c7" \
        -draw "roundRectangle 326,370 714,410 10,10" \
        -draw "roundRectangle 326,440 714,480 10,10" \
        -draw "roundRectangle 326,510 714,550 10,10" \
        -draw "roundRectangle 326,580 714,620 10,10" \
        -fill "#3498db" \
        -draw "roundRectangle 326,650 586,690 10,10" \
        "$TEMP_DIR/icon_${BASE_SIZE}.png"

elif command -v sips &> /dev/null; then
    echo "✓ Using sips (fallback)..."

    # Create a simple colored square as fallback
    # You can replace this with your own icon file
    convert -size ${BASE_SIZE}x${BASE_SIZE} xc:#3498db \
        -font Arial-Bold -pointsize 200 -fill white -gravity center \
        -annotate 0 "CB" \
        "$TEMP_DIR/icon_${BASE_SIZE}.png" 2>/dev/null || {
        echo "⚠️  Warning: Could not create icon automatically"
        echo "   Please place a 1024x1024 PNG icon at:"
        echo "   $TEMP_DIR/icon_1024.png"
        echo ""
        echo "   Press Enter to continue with placeholder icon..."
        read

        # Create minimal placeholder
        mkdir -p "$ICON_DIR"
        touch "$ICON_DIR/icon_16x16.png"
        touch "$ICON_DIR/icon_16x16@2x.png"
        touch "$ICON_DIR/icon_32x32.png"
        touch "$ICON_DIR/icon_32x32@2x.png"
        touch "$ICON_DIR/icon_128x128.png"
        touch "$ICON_DIR/icon_128x128@2x.png"
        touch "$ICON_DIR/icon_256x256.png"
        touch "$ICON_DIR/icon_256x256@2x.png"
        touch "$ICON_DIR/icon_512x512.png"
        touch "$ICON_DIR/icon_512x512@2x.png"

        echo "✓ Placeholder icons created"
        exit 0
    }
else
    echo "❌ Error: Neither ImageMagick nor sips is available"
    echo "   Install ImageMagick: brew install imagemagick"
    exit 1
fi

# Generate all required sizes from the base icon
declare -A sizes=(
    ["icon_16x16.png"]="16"
    ["icon_16x16@2x.png"]="32"
    ["icon_32x32.png"]="32"
    ["icon_32x32@2x.png"]="64"
    ["icon_128x128.png"]="128"
    ["icon_128x128@2x.png"]="256"
    ["icon_256x256.png"]="256"
    ["icon_256x256@2x.png"]="512"
    ["icon_512x512.png"]="512"
    ["icon_512x512@2x.png"]="1024"
)

echo "📦 Generating icon sizes..."

for filename in "${!sizes[@]}"; do
    size=${sizes[$filename]}
    output="$ICON_DIR/$filename"

    if command -v sips &> /dev/null; then
        sips -z $size $size "$TEMP_DIR/icon_${BASE_SIZE}.png" --out "$output" > /dev/null 2>&1
    else
        cp "$TEMP_DIR/icon_${BASE_SIZE}.png" "$output"
    fi

    echo "  ✓ $filename (${size}x${size})"
done

echo ""
echo "✅ All icons generated successfully!"
echo "📁 Icons saved to: $ICON_DIR"
echo ""
echo "💡 Tip: You can replace these with custom icons by:"
echo "   1. Create a 1024x1024 PNG icon"
echo "   2. Run: sips -z 16 16 your_icon.png --out $ICON_DIR/icon_16x16.png"
echo "   3. Repeat for all sizes (16, 32, 128, 256, 512, 1024)"

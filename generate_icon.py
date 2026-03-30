#!/usr/bin/env python3
"""
ClipBridge App Icon Generator

Generates a clipboard icon for the ClipBridge macOS app.
Requires: Python 3 with PIL/Pillow (pip install Pillow)
"""

from PIL import Image, ImageDraw
import os

def create_clipboard_icon(size):
    """Create a clipboard icon at the specified size."""
    # Create image with transparent background
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Colors
    clipboard_color = (52, 152, 219, 255)  # Blue
    clip_color = (149, 165, 166, 255)      # Gray
    paper_color = (255, 255, 255, 255)     # White
    accent_color = (52, 152, 219, 200)     # Semi-transparent blue

    # Scale factors
    scale = size / 1024

    # Clipboard board (rounded rectangle)
    board_width = int(512 * scale)
    board_height = int(700 * scale)
    board_x = (size - board_width) // 2
    board_y = int(150 * scale)
    corner_radius = int(40 * scale)

    # Draw clipboard board
    draw.rounded_rectangle(
        [board_x, board_y, board_x + board_width, board_y + board_height],
        radius=corner_radius,
        fill=clipboard_color
    )

    # Metal clip at top
    clip_width = int(200 * scale)
    clip_height = int(180 * scale)
    clip_x = (size - clip_width) // 2
    clip_y = board_y - int(80 * scale)
    clip_radius = int(30 * scale)

    # Draw clip (U-shape)
    draw.rounded_rectangle(
        [clip_x, clip_y, clip_x + clip_width, clip_y + clip_height],
        radius=clip_radius,
        fill=clip_color
    )

    # Inner cutout for clip
    inner_width = int(120 * scale)
    inner_x = (size - inner_width) // 2
    inner_y = clip_y + int(60 * scale)
    draw.rounded_rectangle(
        [inner_x, inner_y, inner_x + inner_width, clip_y + clip_height],
        radius=int(20 * scale),
        fill=(52, 152, 219, 255)  # Same as clipboard
    )

    # Paper area (slightly smaller than board)
    paper_width = board_width - int(40 * scale)
    paper_height = int(550 * scale)
    paper_x = (size - paper_width) // 2
    paper_y = board_y + int(140 * scale)

    # Draw paper
    draw.rounded_rectangle(
        [paper_x, paper_y, paper_x + paper_width, paper_y + paper_height],
        radius=int(20 * scale),
        fill=paper_color
    )

    # Draw text lines on paper
    line_count = 5
    line_height = int(40 * scale)
    line_spacing = int(70 * scale)
    start_y = paper_y + int(80 * scale)

    for i in range(line_count):
        line_y = start_y + (i * line_spacing)
        line_width_var = paper_width - int(100 * scale) if i < 4 else int(150 * scale)
        line_x = (size - line_width_var) // 2

        # Last line is accent color
        color = accent_color if i == line_count - 1 else (189, 195, 199, 255)

        draw.rounded_rectangle(
            [line_x, line_y, line_x + line_width_var, line_y + line_height],
            radius=int(10 * scale),
            fill=color
        )

    return img

def generate_all_icons():
    """Generate all required icon sizes."""
    # Required sizes for macOS app icon
    sizes = [
        (16, "icon_16x16.png"),
        (32, "icon_16x16@2x.png"),
        (32, "icon_32x32.png"),
        (64, "icon_32x32@2x.png"),
        (128, "icon_128x128.png"),
        (256, "icon_128x128@2x.png"),
        (256, "icon_256x256.png"),
        (512, "icon_256x256@2x.png"),
        (512, "icon_512x512.png"),
        (1024, "icon_512x512@2x.png"),
    ]

    # Output directory
    output_dir = "ClipBridge/Assets.xcassets/AppIcon.appiconset"

    print("🎨 Generating ClipBridge app icons...")

    for size, filename in sizes:
        icon = create_clipboard_icon(size)

        output_path = os.path.join(output_dir, filename)
        icon.save(output_path, "PNG")
        print(f"  ✓ Generated {filename} ({size}x{size})")

    print("\n✅ All icons generated successfully!")
    print(f"📁 Icons saved to: {output_dir}")

if __name__ == "__main__":
    try:
        generate_all_icons()
    except ImportError:
        print("❌ Error: Pillow module not found.")
        print("   Install with: pip3 install Pillow")
    except Exception as e:
        print(f"❌ Error: {e}")

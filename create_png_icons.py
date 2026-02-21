#!/usr/bin/env python3
"""
Simple script to create PNG icons from SVG
Requires: pip install cairosvg
"""

import cairosvg
import os

def create_png_from_svg(svg_path, png_path, size):
    """Convert SVG to PNG with specified size"""
    try:
        cairosvg.svg2png(
            url=svg_path,
            write_to=png_path,
            output_width=size,
            output_height=size
        )
        print(f"Created {png_path} ({size}x{size})")
    except Exception as e:
        print(f"Error creating {png_path}: {e}")

def main():
    svg_file = "assets/images/app_icon.svg"
    
    # Create different sizes
    sizes = [
        (512, "assets/images/app_icon.png"),
        (192, "web/icons/Icon-192.png"),
        (512, "web/icons/Icon-512.png"),
        (192, "web/icons/Icon-maskable-192.png"),
        (512, "web/icons/Icon-maskable-512.png"),
        (48, "web/favicon.png"),
    ]
    
    for size, output_path in sizes:
        create_png_from_svg(svg_file, output_path, size)

if __name__ == "__main__":
    main()
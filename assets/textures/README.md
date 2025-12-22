# Premium Notebook Textures

This folder contains texture assets for the luxury diary-style MOM edit screen.

## Optional Texture Assets (for enhanced visual experience)

You can add the following texture images to further enhance the notebook aesthetic:

1. **notebook_lines.png** (Subtle ruled lines background)
   - Size: 1920x1080 or tileable
   - Style: Soft gray horizontal lines on transparent background
   - Opacity: Will be applied at ~12% in code

2. **paper_soft_grain.png** (Paper texture overlay)
   - Size: 1920x1080 or tileable
   - Style: Subtle paper grain/fiber texture
   - Opacity: Will be applied at ~40% in code

3. **edge_vignette.png** (Depth effect overlay)
   - Size: 1920x1080
   - Style: Radial gradient vignette (dark edges, transparent center)
   - Opacity: Will be applied at ~35% in code

## Current Implementation

The current screen uses **CustomPaint** to draw:
- Horizontal notebook lines programmatically
- Left red margin line (like premium stationery)
- Subtle paper grain effect using random dots

## Notes

- All textures are **optional** - the screen works beautifully without them
- The code includes fallback CustomPainter implementations
- If you add texture files, ensure they match the naming above
- Recommended format: PNG with transparency where applicable
- For best results, use warm, cream-toned paper textures matching the #FAF7EF base color








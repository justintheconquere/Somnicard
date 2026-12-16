# Somnicard sleepy-card logo assets

Measured vector redraw of Somnicard-sleepy-card-refined.png. Card silhouette, spade and both eyelids follow the large reference mark; the wordmark letters are traced outlines, not a substituted font. Raster edge antialiasing and generated-image texture are intentionally replaced with clean curves and exact colors. This is a close vector reconstruction, not the unavailable original vector master.

Colors: midnight #07111B, ivory #F5EEDF, green #227865.

Eight deliverables: logo-mark.svg, wordmark.svg, icon-1024.png, adaptive-foreground.png, adaptive-background.png, adaptive-monochrome.png, splash.png, favicon.svg.

All SVGs contain only geometry, no embedded raster images or external fonts. sources/ contains the exact SVG sources for the PNG files. Run build_assets.py to regenerate SVGs, then export-assets.gd using Godot to regenerate PNGs. An Inkscape export option is also supported by build_assets.py --inkscape.

Adaptive foreground and monochrome are centered at (216,216) and fitted within radius 130px, leaving 2px antialiasing tolerance inside the required 132px radius. Monochrome uses even-odd path holes for eyes and spade. Favicon thickens the eye and spade shapes only for 32px clarity. Icon rounded corners are transparent outside the green rounded square. No game configuration was changed.

## Integration points

The brand source directory is excluded from Godot import and game packaging by an empty `.gdignore`, keeping the source SVGs, scripts, previews and notes; runtime files are copied from this directory, and only the 192-pixel Android icon needs scaling.

- `icon-1024.png` → `assets/icon.png` (`config/icon` in `project.godot`), and scaled to `assets/android/icon-192.png` with Pillow LANCZOS.
- `splash.png` → `assets/boot.png` (512×512 splash screen); the boot background in `project.godot` is #07111B.
- `adaptive-foreground.png`, `adaptive-background.png`, `adaptive-monochrome.png` → files with the same names under `assets/android/`.
- `launcher_icons/main_192x192`, `launcher_icons/adaptive_foreground_432x432`, `launcher_icons/adaptive_background_432x432` and `launcher_icons/adaptive_monochrome_432x432` in `export_presets.cfg` use those four Android icon files respectively.
- `logo-mark.svg`, `wordmark.svg` → files with the same names under `assets/`, loaded by `scripts/ui/home.gd` and `scripts/ui/table_screen.gd`; the text watermark in the center of the table stays as is.
- `logo-mark.svg`, `favicon.svg` → files with the same names under `site/images/`, used by `site/index.html` navigation and the browser icon; `site/style.css` sets the navigation icon size. This directory and `tools/prepare-site.py` are kept for the existing packaging tests; the live website is generated on the server side.

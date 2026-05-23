# LiquidTimer App Icon

Icon design D · **Clock Face** — chosen from the 8 explorations.

## Files

```
icon/
├── README.md                     ← you are here
├── LiquidTimer-1024.png          ← master 1024×1024 PNG (use for App Store)
├── LiquidTimer-source.svg.html   ← editable SVG source (open in browser to view)
└── LiquidTimer.iconset/          ← macOS iconset bundle — convert to .icns
    ├── icon_16x16.png
    ├── icon_16x16@2x.png         (32×32)
    ├── icon_32x32.png
    ├── icon_32x32@2x.png         (64×64)
    ├── icon_128x128.png
    ├── icon_128x128@2x.png       (256×256)
    ├── icon_256x256.png
    ├── icon_256x256@2x.png       (512×512)
    ├── icon_512x512.png
    └── icon_512x512@2x.png       (1024×1024)
```

## Building `.icns` (one command on macOS)

```bash
cd design_handoff_liquid_timer/icon
iconutil -c icns LiquidTimer.iconset -o AppIcon.icns
```

This produces `AppIcon.icns` — drop it into Xcode's `Assets.xcassets/AppIcon`
or set it as the app's bundle icon.

## Building the Xcode Asset Catalog (alternative)

For SwiftUI / Xcode 14+ you can skip `.icns` entirely:

1. In Xcode, select `Assets.xcassets` → `AppIcon`.
2. Drag each PNG from `LiquidTimer.iconset/` into the matching slot
   (16×16 1x, 16×16 2x, 32×32 1x, … 512×512 2x).
3. Done. Xcode generates the icns at build time.

## Design notes

- **Shape**: macOS continuous-corner squircle (NOT a plain rounded rect).
  Already clipped in the source SVG.
- **Background**: warm off-white (`#ffffff → #fff5f0`) so the icon looks
  warm even on the white App Store background.
- **Liquid face**: solid orange→pink gradient sphere with:
  - inset specular highlight (top-center, soft white)
  - inset bottom warm glow (deep pink)
  - thin white rim hairline near the top edge
- **Tick marks**: four pink marks at 12 / 3 / 6 / 9 — minimal clock-face
  reference without becoming a literal clock.
- **Hand**: white minute hand pointing to ~1 o'clock (≈5 minutes, the
  default `totalSeconds`).
- **Progress arc**: short white arc on the rim from 12 to the hand,
  showing "5 of 60 minutes used."
- **Drop shadow**: layered pink shadows under the sphere (never black),
  matching the app's visual identity.

## Editing

The icon is pure SVG — open `LiquidTimer-source.svg.html` in any editor,
edit the SVG block, then re-export the PNG sizes. The 1024 master is what
you screenshot.

If you need to tweak it further, ask the designer.

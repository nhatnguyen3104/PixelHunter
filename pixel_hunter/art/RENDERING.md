# Rendering conventions

Minimum view 640x360 on screens at least that large. Integer scale.
Wider or taller screens see more world. `core/display.gd` sizes the view.

## Assets
- Author at 1x. Never upscale a sprite in an image editor.
- PNG with transparency. Import as Lossless, mipmaps off (project default).
- One pixel density everywhere: 1 art pixel = 1 game unit.
- Suggested tile size: 16x16. Characters: about 16x16 to 32x32.
- Pad sprite sheets and tilesets if neighboring frames bleed.

## Scenes
- Leave `scale` at 1. Mirror with `flip_h`, not fractional or uneven scale.
- Leave Texture Filter on "Inherit".
- Place nodes on whole-pixel positions.
- Free rotation distorts pixels. Prefer drawn direction frames for characters.
- Use `Camera2D` zoom of 1. Zoom in whole numbers only.

## UI
- Gameplay goes in the world; HUD goes in a `CanvasLayer`.
- Anchor HUD to edges or corners, never to fixed coordinates.
- Keep essential content readable in 640x360.
- Use a pixel font at its native size, or whole multiples of it.

## Aspect ratios
- Never assume the view is 640x360. Use `get_viewport_rect().size`.
- Wide phones see more, so spawn enemies relative to the actual view.

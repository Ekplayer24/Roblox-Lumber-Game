# Tools, Wave 3: enchanted and modern saws

December 26, 2026. These six were added because Harry asked for "some enchanted looking saws" and for modern saws, "something like a circular saw". All are built, rendered and checked. Each folder in `Assets/Tools/` holds the `.blend`, `.fbx`, `palette.png` and one preview render.

| Tool | Kind | Triangles | Largest mesh | Size in studs (wide x long x tall) | Grip (y, z) | Meshes |
|---|---|---|---|---|---|---|
| Emberjaw Saw | Enchanted, fire | 2,488 | 840 | 0.43 x 4.42 x 1.21 | -1.87, 0.64 | Handle, Blade, Trim, Glow |
| Grovekeeper Saw | Enchanted, forest | 2,486 | 1,234 | 0.56 x 4.07 x 2.05 | -1.87, 0.90 | Frame, Blade, Trim, Glow |
| Stormtooth Saw | Enchanted, storm | 2,480 | 1,000 | 0.34 x 4.66 x 1.02 | -1.61, 0.52 | Handle, Blade, Trim, Glow |
| Kerf Runner | Modern, spinning round blade | 4,376 | 1,992 | 1.08 x 2.62 x 1.78 | -0.45, 1.52 | Body, Trim, Blade |
| Limb Shuttle | Modern, back-and-forth blade | 2,724 | 1,776 | 0.65 x 3.60 x 1.33 | -1.65, 0.72 | Body, Trim, Blade |
| High Reach Saw | Modern, chainsaw on a pole | 4,472 | 2,076 | 0.86 x 6.42 x 0.92 | -2.27, 0.66 | Body, Trim, Bar, Chain |

Previews: `Assets/Tools/<ToolName>/previews/<ToolName>_preview.png`

## Names
The names are new and were chosen by Claude. Checked against the tool and vehicle names in `Assets/reference/vehicles-tools.md`: none is copied or a close synonym. They were not checked for trademarks elsewhere. Harry can rename any of them.

## Checks
- Every mesh is closed, with no empty faces, and far below the 20,000 triangle limit.
- Each `.fbx` was imported again and matched the model in size and face count.
- All 15 tools use the identical `palette.png`.
- Not tested in Roblox Studio.

## For the Studio phase
- Kerf Runner: the blade is its own round mesh. Spin it around the X axis at (0.22, 0.45, 0.65) in Blender coordinates.
- Limb Shuttle: slide the blade back and forth along Y by up to about 0.3 studs; about 0.36 is hidden inside the nose.
- High Reach Saw: bar and chain are tilted 10 degrees down. The chain is one solid mesh, like the Timber Chainsaw's.
- `Glow` meshes are separate so they can be made Neon.

## Push
Committed locally only; push from GitHub Desktop (see the Wave 1 report).

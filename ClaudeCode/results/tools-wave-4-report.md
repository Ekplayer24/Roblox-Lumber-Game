# Tools, Wave 4: four reworked tools, two more saws, one more axe

December 27, 2026. Each folder in `Assets/Tools/` holds the `.blend`, `.fbx`, `palette.png` and one preview render. Reworked tools replaced their original files.

| Tool | What changed | Triangles | Size in studs (wide x long x tall) | Grip (y, z) | Meshes |
|---|---|---|---|---|---|
| Dynamite | Rebuilt: longer stick, cord grip, two bands, short fuse | 2,004 | 0.47 x 0.47 x 2.15 | 0, 0.88 | Stick, Fuse, Glow |
| Arctic Axe | Redesigned: one-piece double head | 2,192 | 0.46 x 1.88 x 4.43 | -0.11, 1.05 | Handle, Trim, Head, Glow |
| Stormtooth Saw | Redesigned: curved blade, lightning cracks, pistol grip | 2,456 | 0.43 x 4.89 x 1.53 | -1.93, 0.74 | Handle, Blade, Trim, Glow |
| Scrap Saw | Rust removed, shape unchanged | 2,232 | 0.44 x 3.47 x 1.05 | unchanged | Handle, Blade, Trim |
| Ridgeline Axe | New: axe blade in front, digging blade behind | 2,260 | 0.92 x 2.00 x 4.45 | -0.06, 1.07 | Handle, Trim, Head |
| Old Growth Crosscut | New: long two-person saw | 2,468 | 0.41 x 5.39 x 2.08 | -2.50, 1.46 | Blade, Handle, Trim |
| Riverbend Band Saw | New: modern saw with a looped blade | 4,478 | 0.84 x 3.17 x 1.48 | -0.74, 1.33 | Blade, Body, Trim, WheelRear, WheelFront |

There are now 18 tools in the folder.

## Twig Axe
The "Test Axe" model in Roblox Studio is the Twig Axe used in the game. `Assets/Tools/TwigAxe` is a spare. The object in Studio has not been renamed.

## Names
The three new names were checked against `Assets/reference/vehicles-tools.md`: none is copied or a close synonym. They were not checked for trademarks elsewhere and can be changed.

## Checks
- Every mesh is closed, with no empty faces, and far below the 20,000 triangle limit.
- Each `.fbx` was imported again and matched the model in size and face count.
- All 18 tools use the identical `palette.png`.
- None of these has been tested in Roblox Studio.

## For the Studio and animation work
- Mesh names of the reworked tools are unchanged, and every origin is still at the base centre.
- Grips moved: Dynamite is now held at 0.88 up the stick. Stormtooth Saw moved from (-1.61, 0.52) to (-1.93, 0.74) and is held by a steep pistol grip, so its hand rotation needs redoing. Arctic Axe moved slightly.
- Dynamite lies on its two bands when dropped, with its centre line 0.236 studs above the ground. Its collision shape has to follow the mesh, or be a box about 0.47 studs wide, for it to rest that way.
- Riverbend Band Saw: spin the wheels around the X axis at (y, z) = (-0.61, 0.525) for the rear and (1.12, 0.525) for the front. The blade is a loop, so it cannot simply be rotated; slide it back and forth by up to one tooth (about 0.15 studs) or move its texture.
- `Glow` meshes are separate so they can be made Neon.

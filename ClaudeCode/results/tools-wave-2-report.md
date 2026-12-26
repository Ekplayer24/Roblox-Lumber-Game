# Tools, Wave 2: saws, chainsaw and dynamite

December 26, 2026. All four are built, rendered and checked. Each folder in `Assets/Tools/` holds the `.blend`, `.fbx`, `palette.png` and one preview render.

| Tool | Tier | Triangles | Largest mesh | Size in studs (wide x long x tall) | Grip (y, z) | Meshes |
|---|---|---|---|---|---|---|
| Scrap Saw | Basic | 2,232 | 1,312 | 0.44 x 3.47 x 1.05 | -1.41, 0.35 | Handle, Blade, Trim |
| Ripsaw | High | 2,144 | 1,012 | 0.40 x 4.27 x 1.22 | -1.80, 0.60 | Handle, Blade, Trim |
| Timber Chainsaw | High / gamepass | 4,966 | 1,802 | 1.07 x 4.39 x 1.50 | -1.58, 0.78 | Body, Trim, Bar, Chain |
| Dynamite | One use | 984 | 716 | 0.44 x 0.45 x 1.50 | 0, 0.50 | Stick, Fuse, Glow |

Previews: `Assets/Tools/<ToolName>/previews/<ToolName>_preview.png`

## Checks
- Every mesh is closed, with no empty faces, and far below the 20,000 triangle limit.
- Each `.fbx` was imported again and matched the model in size and face count.
- Not tested in Roblox Studio.

## Worth knowing
- The Timber Chainsaw is about twice the 2,500 triangle aim. The extra went into the engine and the separate cutter teeth on the chain.
- The chain is one solid mesh. In Studio it can shake or step along by one tooth; running smoothly round the bar would need separate links or bones.
- Saws are modelled as held: blade forward along +Y, teeth down. The origin is at the base, under the middle of the saw; use the grip positions above for the hand.
- The billboard line and all prices were left out of the models.
- Same `palette.png` as Wave 1.

## Push
Committed locally only. Pushing from the command line failed on credentials in Wave 1, so it was not tried again; push from GitHub Desktop.

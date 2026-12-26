# Tools, Wave 1: axes

December 26, 2026. All five axes are built, rendered and checked. Each folder in `Assets/Tools/` holds the `.blend`, `.fbx`, `palette.png` and one preview render.

| Tool | Tier | Triangles | Largest mesh | Size in studs (thick x deep x tall) | Grip height | Meshes |
|---|---|---|---|---|---|---|
| Twig Axe | Starter | 1,524 | 728 | 0.41 x 1.21 x 3.39 | 0.84 | Handle, Head, Wrap |
| Ironwood Axe | Mid | 1,908 | 756 | 0.45 x 1.31 x 3.83 | 1.22 | Handle, Head, Trim |
| Heavy Axe | High | 1,260 | 616 | 0.64 x 1.56 x 4.50 | 0.81 | Handle, Head, Trim |
| Frostbite Axe | Premium | 1,786 | 1,032 | 0.43 x 1.75 x 4.17 | 1.27 | Handle, Head, Ice, Glow |
| Arctic Axe | Premium | 2,500 | 1,604 | 0.47 x 1.57 x 4.36 | 1.03 | Handle, Head, Trim, Glow |

Previews: `Assets/Tools/<ToolName>/previews/<ToolName>_preview.png`

## Checks
- Every mesh is closed, with no empty faces, and far below the 20,000 triangle limit.
- Each `.fbx` was imported again and matched the model in size and face count.
- Not tested in Roblox Studio.

## For the Studio phase
- The origin is at the base centre, as the tool brief asks. The README says grip origin for tools, so use the grip heights above to place the hand.
- Upright, the blade points along +Y in Blender, which should be the front (-Z) in Roblox.
- `Glow` meshes are separate so they can be made Neon.
- All tools share one `palette.png`, so upload it once. It has the 32 shared colours on top and strips of wood grain, worn steel and ice below. The strips were added after the feedback that things looked too cartoonish. It is not the same file as `Assets/Trees/palette.png`.

## Notes
- Twig Axe: Studio was not open, so the 'Test Axe' model itself was not inspected. The Twig Axe is a rebuild based on the picture of it: same flared head, red-brown handle and wrapped grip, now with a crooked branch handle.
- Tools are saved in `Assets/Tools`, not `Assets/Props`. Two leftover palette files from the first try were removed from `Assets/Props/TwigAxe` and `Assets/Props/HeavyAxe`.
- The progress sheet was not updated, as agreed.

## Push failed
`git push` from the command line failed on credentials ("could not read Username for 'https://github.com'"). As the brief says, no other account or the GitHub integration was tried. The work is committed locally on `main` and needs a push from GitHub Desktop.

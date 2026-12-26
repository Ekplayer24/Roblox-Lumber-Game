# Buildings report, 26 Dec 2026

Five buildings, all under `Assets/Props/<Name>/` with `.blend`, `.fbx`, `palette.png` and `previews/<Name>_preview.png`.

| Building | Sign | Triangles | Meshes | Biggest mesh | Overall size (W x D x H, studs) |
|---|---|---|---|---|---|
| Dealership [201] | DEALERSHIP | 19,991 | 34 | 3,144 | 81.8 x 41.7 x 19.9 (building 40 x 28, rest is the lot) |
| TimberlineTools [202] | TIMBERLINE TOOLS | 17,860 | 20 | 2,384 | 28.1 x 29.5 x 17.9 (shop 24 x 20 plus porch) |
| Refinery [231] | REFINERY | 19,886 | 25 | 2,977 | 56.3 x 39.7 x 27.9 (shed 30 x 26 plus log deck, platform, chimney) |
| DrawbarTrailers (new, trailer shop) | DRAWBAR TRAILERS | 19,066 | 28 | 3,780 | 78.5 x 42.0 x 22.4 (office, spawn canopy, lot) |
| WhetstoneShack (new, axe shack) | THE WHETSTONE, AXES | 11,117 | 25 | 1,632 | 24.7 x 19.2 x 13.7 |

The new names were checked against `Assets/reference/vehicles-tools.md`.

**Checked:** every render by eye; every FBX re-imported into an empty Blender file (mesh count, triangles, pivots, one material per mesh, lowest point z = 0); real vehicles and trailers placed in the lots and spawn bay for scale.
**Not checked:** nothing has been imported into Roblox Studio yet.

## Doors and moving parts
Coordinates are Blender studs: X right, front is -Y, Z up, measured from the building origin. Move a door and its `_Glass` part together.

| Building | Part | Pivot | Movement |
|---|---|---|---|
| Dealership | Door_Front_L, Door_Front_R (+ _Glass) | (-38.22, -7.95, 0.3), (-31.48, -7.95, 0.3) | hinge |
| Dealership | RollerDoor_1 (front, 13.2 x 12.6 clear) | (-7.85, -7.5, 12.9) | rolls up |
| Dealership | RollerDoor_2 (back, 9.6 x 10.5) | (-6.95, 19.6, 10.8) | rolls up |
| TimberlineTools | Door_Front_L, Door_Front_R (+ _Glass) | (-3, -7.12, 0.86), (3, -7.12, 0.86) | hinge, outwards; open R first or both |
| Refinery | Door_LogsIn_L, Door_LogsIn_R | (-15.62, 7.55, 12.97), (-15.62, -7.55, 12.97) | slide along Y, modelled about 65% open; 4.25 to close |
| Refinery | Door_PlanksOut_L, Door_PlanksOut_R | (15.62, -7.55, 12.97), (15.62, 7.55, 12.97) | same |
| Refinery | Door_Front | (1.08, -13.0, 0.32) | hinge, outwards |
| Refinery | SawBlade | (1.0, 1.5, 3.45) | spins around Y |
| Refinery | LogCarriage | (-5.6, 2.75, 1.08) | slides along X (travel not tested) |
| DrawbarTrailers | Door_Office (+ _Glass) | (-36.2, -9.06, 0.62) | hinge, outwards |
| DrawbarTrailers | HatchFlap | (-25.2, -9.2, 8.48) | top hinge, modelled open; its prop rods are part of Metalwork |
| WhetstoneShack | Door_Front | (-6.3, -6.62, 0.42) | hinge, outwards |
| WhetstoneShack | Shutter (hide ShutterProps when closed) | (2.7, -6.74, 6.84) | top hinge, modelled open |
| WhetstoneShack | Grindstone | (11.0, -6.9, 2.55) | spins around Y |

## Useful spots
- **Dealership:** seller (-34, 12.5), customer (-34.5, 6). Parking and spawn spots at x 7.65, 20.05 and 32.45, y about 1, z 0.3.
- **TimberlineTools:** John stands at (0, 9.1, 0.8), customer at (0, 2.5, 0.8).
- **Refinery:** saw operator at (-3.6, -4, 0.3). Logs enter on the left, planks leave on the right.
- **DrawbarTrailers:** trailer spawn (-10, 0, 0.3). Display bays at x 7.15, 19.25 and 31.35, y 0.6, z 0.3. Seller (-25.2, -5, 0.5).
- **WhetstoneShack:** seller (2.7, -3.6, 0.35), customer (2.7, -9, 0).
- The buildings face -Y but the vehicles and trailers were modelled facing +Y, so turn a vehicle 180 degrees when it spawns to make it face out of the lot.

## Texture
All five share one `palette.png` (1024 x 1024): the 32 shared colours unchanged in the top row, plus muted wood grain, brick, metal and log ends. Upload it once and use it for all five. It is not the same file as the vehicles' palette.

## Guesses (no reference picture in the repo)
- The refinery, trailer shop and axe shack are original designs with no Lumber INC picture to compare to. The dealership follows the one exterior shot (`map-spawn.png`) and the interior shots; the tool shop follows the shop interior shots.
- The dealership's indoor bay 1 is 26 studs long, so a truck longer than that does not fit inside.
- The racks and shops are empty on purpose; tools and vehicles are separate models.

## Push failed
`git push` from the command line failed on credentials ("could not read Username for 'https://github.com'"). As the brief says, no other account or the GitHub integration was tried. The work is committed locally on `main` and needs a push from GitHub Desktop.

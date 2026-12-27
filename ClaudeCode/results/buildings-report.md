# Buildings report, 27 Dec 2026 (modern rework)

All five buildings were rebuilt from scratch in a modern, slightly more realistic style: charcoal standing-seam metal, cast concrete, clean timber cladding, steel frames, large dark-framed glass, LED strips. They replace the old versions and now live in `Assets/Buildings/<Name>/` (`.blend`, `.fbx`, `palette.png`, `previews/<Name>_preview.png`). The old folders under `Assets/Props` are gone.

| Building | Sign | Triangles | Meshes | Biggest mesh | Overall size (W x D x H, studs) |
|---|---|---|---|---|---|
| Dealership [201] | DEALERSHIP, SERVICE | 16,123 | 32 | 3,749 | 82.7 x 41.5 x 20.2 (building 40 x 28, rest is the lot) |
| TimberlineTools [202] | TIMBERLINE TOOLS | 10,792 | 22 | 2,214 | 28.0 x 29.2 x 16.0 (shop 24 x 20) |
| Refinery [231] | REFINERY, LOGS IN, PALLETS OUT | 17,744 | 32 | 3,198 | 56.0 x 33.5 x 27.4 (hall 30 x 26) |
| DrawbarTrailers (trailer shop) | DRAWBAR TRAILERS | 10,993 | 26 | 1,822 | 78.0 x 42.0 x 18.2 |
| WhetstoneShack (axe shop) | THE WHETSTONE, AXES | 6,788 | 21 | 1,128 | 25.0 x 17.6 x 12.7 |

**Logs:** every decorative log is cut from the felled tree models in `Assets/Trees` (Ash, PineLarge, Redwood, Oak, ShumardOak). Shape and colours are unchanged; side twigs were trimmed and the cut ends got a sawn face.

**Checked:** renders of every building by eye, outside and inside; each FBX re-imported into an empty Blender file (mesh count, triangles, pivots, one material per mesh, lowest point z = 0); RanchPickup, FlatbedRunner and MammothHauler parked in the dealership lot; four trailers in the trailer shop; two loaded pallets in the refinery's pallet slots.
**Not checked:** nothing has been imported into Roblox Studio, and no door has been animated.

## Doors and moving parts
Coordinates are Blender studs: X right, front is -Y, Z up, measured from the building origin. Move a door and its `_Glass` part together.

| Building | Part | Pivot | Movement |
|---|---|---|---|
| Dealership | Door_Front_L, Door_Front_R | (-38.23, -7.95, 0.35), (-31.47, -7.95, 0.35) | hinge |
| Dealership | RollerDoor_1 (front, 11.2 x 12.3) | (-6.75, -7.75, 12.6) | sectional door, goes up |
| Dealership | RollerDoor_2 (back, 9.6 x 10.5) | (-6.95, 19.75, 10.8) | sectional door, goes up |
| TimberlineTools | Door_Front_L, Door_Front_R | (-2.98, -6.9, 0.54), (2.98, -6.9, 0.54) | hinge |
| Refinery | Door_LogsIn_L, Door_LogsIn_R | (-15.62, 4.6, 13.1), (-15.62, -4.6, 13.1) | slide along Y, modelled part open; move each 4.6 towards y = 0 to close |
| Refinery | Door_PlanksOut_L, Door_PlanksOut_R | (15.62, -4.6, 13.1), (15.62, 4.6, 13.1) | same |
| Refinery | Door_Front | (-7.6, -12.72, 0.35) | hinge on the right |
| Refinery | SawBlade | (0.6, 0, 3.2) | spins around Y |
| Refinery | LogCarriage | (-8.6, 0, 3.1) | slides along X |
| DrawbarTrailers | Door_Office | (-36.2, -8.72, 0.54) | hinge |
| DrawbarTrailers | ServiceWindow | (-28.2, -8.7, 3.75) | sliding pane, modelled open; slides along +X |
| WhetstoneShack | Door_Front | (-6.3, -6.3, 0.39) | hinge |
| WhetstoneShack | Shutter (hide ShutterProps when closed) | (2.3, -6.72, 8.4) | top hinge, modelled open |
| WhetstoneShack | Grindstone | (9.8, -5.2, 3.3) | spins around Y |

## Useful spots
- **Dealership:** seller (-33.6, 12.9, 0.3), customer (-33.6, 7.4, 0.3). Parking and spawn spots at x 7.65, 20.05 and 32.45, y 0, z 0.3. MammothHauler (34 studs long) only just fits front to back.
- **TimberlineTools:** John stands at (0, 9.2, 0.5), customer at (0, 3, 0.5).
- **Refinery:** saw operator at (-5.3, -7.6, 0.3). Logs enter on the left, pallets leave on the right. Pallet slots, each 7.8 x 6.6, are centred at (21.5, -11.3, 0.25) and (21.5, -4.5, 0.25).
- **DrawbarTrailers:** trailer spawn (-10, 0, 0.3). Display bays at x 7.15, 19.25 and 31.35, y 1, z 0.3. Seller (-25.1, -5.5, 0.5), customer (-25.1, -11.5, 0.3).
- **WhetstoneShack:** seller (2.3, -3.8, 0.35), customer (2.3, -9, 0.35).
- The buildings face -Y but the vehicles and trailers face +Y, so turn them 180 degrees when they spawn.

## Texture
All five share one `palette.png` (1024 x 1024): the 32 shared colours in the top row, the tree-log colours below it, then timber, metal, concrete, asphalt and brick. Upload it once and use it for all five. It is not the vehicles' palette.

## Guesses
- The refinery, trailer shop and axe shop are original designs with no reference picture. The dealership takes its raked frame and diagonal window bars from the mood of `map-spawn.png`.
- "Drawbar Trailers" and "The Whetstone" are names I chose; Harry has not confirmed them.
- The dealership's service bay is about 26 studs deep, so the longest trucks do not fit inside.

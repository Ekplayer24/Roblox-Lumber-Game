# Pallet, cargo ship and port

Built 2026-12-27 in Blender, 1 unit = 1 stud. Models only: no scripts, values or prices. Harry's verdict is pending.
All three use the same `palette.png` as the buildings. The FBX files were re-imported and kept their sizes, pivots and triangle counts.

| Model | Folder | Size (X x Y x Z) | Triangles | Largest mesh |
|---|---|---|---|---|
| Pallet | `Assets/Props/Pallet` | 6.65 x 5.7 x 4.1 | 3,752 | 1,584 |
| Cargo ship "Cedar Tide" | `Assets/Vehicles/CargoShip` | 41.5 x 135.1 x 49.1, gangway included | 35,321 in 18 meshes | 9,021 |
| Port | `Assets/Buildings/Port` | 153.3 x 90.6 x 56.7, crane jib included | 54,950 in 19 meshes | 9,142 |

## Pallet
- Origin at the base centre. `Pallet_Base` (6.6 x 5.4 x 1.1), `Pallet_Planks`, `Pallet_Straps` are separate, so an empty pallet is just the base.
- Fork openings on all four sides, from z 0.16 to 0.78. Along Y: two openings 1.8 wide, centred at x -1.4 and 1.4. Along X: two openings 1.4 wide, centred at y -1.1 and 1.1.
- Allow about 7 x 6 studs per pallet.

## Cargo ship
- Bow faces +Y. **The origin is on the waterline**, midships, not at the bottom of the hull: put z = 0 at the water surface. The hull goes 7 below it. Main deck is at z 7.
- 30 pallet slots, one layer. Slot centres: x = -7, 0, 7; y = -32, -26, -20, -14, -8 (aft bay) and 6, 12, 18, 24, 30 (forward bay); z = 5.5. Pallets keep their own rotation.
- 30 matches the 30/30 counter in the reference pictures. It is not a number Harry chose.
- Walkable: main deck, bow deck, two outside stairs, and a bridge room with helm and seat. The doors on the lower house and under the bow are decoration and do not open.
- Boarding gaps in the side at y -36.7 and y 34.9, on both sides.

| Moving mesh | Pivot | Motion |
|---|---|---|
| `CargoShip_CraneTurret` | 0, -1, 17.2 | turns around Z; jib, cables and hook go with it |
| `CargoShip_CraneJib` | 0, 1, 19 | tilts around X |
| `CargoShip_CraneCables` | 0, 1, 19 | follows the jib, needs stretching if the jib tilts |
| `CargoShip_CraneHook` | 0, 26.3, 30.6 | hangs from the jib tip |
| `CargoShip_Gangway` | -15.7, -36.7, 7.1 | folds up around Y |
| `CargoShip_Radar` | 0, -44.9, 36.7 | spins around Z |
| `CargoShip_Helm` | 0, -42.75, 27.7 | turns around Y |
| `CargoShip_Propeller` | 0, -59.5, -4.2 | spins around Y |
| `CargoShip_Rudder` | 0, -61.5, -3 | turns around Z |

`CargoShip_CaptainSeat` (0, -45.6, 24.4) and `CargoShip_Lifeboat` (11.2, -45, 18) are separate as well.

## Port
- Front faces -Y (land side), water on +Y. z = 0 is the ground and quay surface. **Water surface belongs at z -6.** Quay edge at y 30.
- Docked ship: position x 0, y 48.4, z -6, turned 90 degrees around Z, so the bow points to -X. The gangway then lands on the quay near x 36.7, y 23.4.
- `Port_DropArea`: painted zone x -22 to 26, y 5 to 23, its own mesh with its pivot at the centre (2, 14, 0).
- Lane from the entrance to the drop area is 16 wide between the dashed lines (x -6 to 10).
- Warehouse doorways are 16 wide and 12.6 high (front and quay side), and 14 wide and 12.6 high (side, under the canopy).
- Decoration logs (`Port_Logs`) are Harry's own `PineLargeFelled` and `PineMediumFelled` trunks. Shape unchanged; colours moved onto the shared texture.

| Moving mesh | Pivot | Motion |
|---|---|---|
| `Port_RollerDoorFront`, `Port_RollerDoorQuay` | top centre | saved 6.6 up (half open): move down 6.6 to close. Do not lift it further, it would go through the roof: shrink it upwards or hide it to open the full 12.6 |
| `Port_OfficeDoor` | 54.45, -40.6, 0 | hinge, turns around Z |
| `Port_CraneTurret` | -54, 13, 17.4 | turns around Z; jib, cables and hook go with it |
| `Port_CraneJib` | -54, 15.2, 19.4 | tilts around X |
| `Port_CraneCables` | -54, 15.2, 19.4 | follows the jib |
| `Port_CraneHook` | -54, 44.1, 42.4 | hangs from the jib tip |

## Needed before the loading is scripted
`README.md` and `Studio/DESIGN_NOTES.md` already describe the flow: drop area, automatic placing on the ship, pay per unit shared equally, a bonus when full, then a new empty ship. They still say crates instead of pallets.
Still open: pallets per ship, pay per pallet and departure bonus, the ship's route and how long it is away, and what happens to players on board when it leaves.

## Not checked
Nothing was imported into Roblox Studio, so collisions and climbing the stairs are untested there. No forklift model exists yet, so the fork openings are untested against one.

# Vehicles wave 1 report

Five trucks and six trailers, all in `Assets/Vehicles/<Name>/`. Each folder holds `<Name>.blend`, `<Name>.fbx`, `palette.png` and `previews/<Name>_preview.png`. 1 unit = 1 stud, front faces +Y in Blender, origin at the base centre.

Updated 27 December: every load space is now sized to the logs cut from the tree models (about 2.4-3.6 studs long and 1.2-1.7 thick), and the loads in the previews are those logs. The files replace the first versions.

## Trucks

| Name | Category role | Hitch | Load space (width x length) | Load in the preview | Tris | Width / length / height |
|---|---|---|---|---|---|---|
| Pup Pickup [142] (`PupPickup`) | Pickup, speed (starter, 2 seats) | HitchBall | 4.55 x 3.8 | 5 logs | 32,131 | 7.54 / 17.16 / 7.47 |
| Ranch Pickup [143] (`RanchPickup`) | Pickup, capacity (4 doors, dual rear wheels) | HitchBall | 5.9 x 7.4 | 14 logs | 33,431 | 9.56 / 24.16 / 7.80 |
| Flatbed Runner [153] (`FlatbedRunner`) | Medium hauler, capacity, carries pallets | MidHitch | 7.36 x 12.0 | 2 pallets | 33,466 | 8.46 / 23.96 / 8.56 |
| Big Hauler [151] (`BigHauler`) | Medium hauler, speed | MidHitch | 7.1 x 11.1 | 21 logs | 32,828 | 10.04 / 22.29 / 11.01 |
| Mammoth Hauler [165] (`MammothHauler`) | Biggest hauler, capacity | FifthWheel | 7.1 x 11.1 | 33 logs | 39,874 | 9.62 / 30.49 / 12.55 |

The Flatbed Runner was planned for up to 4 packages. Two of the new pallets fill its deck in one layer.

## Trailers

| Name | Coupler | Fits | Logs | Load space (width x length) | Tris | Width / length / height |
|---|---|---|---|---|---|---|
| `ShortTrailer` | HitchBall | Pickups | 4 | 3.6 x 3.8 | 12,654 | 6.01 / 8.47 / 5.95 |
| `BigShortTrailer` | HitchBall | Pickups | 5 | 3.6 x 7.4 | 19,635 | 5.92 / 12.42 / 5.73 |
| `LongTrailer` | MidHitch | Medium haulers | 7 | 3.6 x 11.1 | 19,048 | 5.98 / 16.28 / 5.98 |
| `BigLongTrailer` | MidHitch | Medium haulers | 8 | 3.6 x 14.8 | 26,053 | 5.92 / 19.83 / 5.62 |
| `LogTrailer` [168] | FifthWheel | Biggest haulers | 10 | 3.7 x 7.4 | 19,638 | 5.19 / 13.72 / 7.86 |
| `BigLogTrailer` | FifthWheel | Biggest haulers | 12 | 3.8 x 11.1 | 26,488 | 5.37 / 17.52 / 8.26 |

- The stakes stand above the load on the log trailers and both big trucks, so there is room to overload.
- Two of the thickest pine logs do not fit side by side in a 3.6 bed. Redwood logs (about 6.4 long, 3.4 thick) do not fit the short trailer.
- The largest single mesh is 4,853 tris, well under the 20,000 cap.
## Moving parts

Pivots sit on the hinge or axle. Angles are Blender degrees, so check the direction in Studio.

| Part | Where | Opens |
|---|---|---|
| `Door_L` / `Door_R` | all trucks | z -65 / +65 |
| `Door_RL` / `Door_RR` | Ranch Pickup | z -65 / +65 |
| `Hood` | Pup, Ranch, Flatbed | x +50 |
| `Hood` (whole nose tilts forward) | Mammoth | x -62 |
| `Hood` (front service flap) | Big Hauler | x +80 |
| `GrilleGuard` | Mammoth, Big Hauler | x -90, folds down together with the hood |
| `ToolboxLid` | Pup, Ranch | x -80 (Pup: stop at -55) |
| `Wiper_L` / `Wiper_R` | all trucks | 88 degrees about the windscreen normal, see below |
| `Tailgate` | Pup, Ranch, short and long trailers | x +90 |
| `ToolboxDoor_R1` / `ToolboxDoor_L1`, `L2` | Flatbed | y +90 / -90 |

- Meshes that share a hinge must turn together: `Door_*`, `Door_*_Accent`, `Door_*_Trim` and `Glass_Door_*`; also `Hood_*` and `Tailgate_*`.
- `SteeringWheel`, `Wheel_*`, `Knuckle_*`, `Arms_*`, `Spring_*`, `ShockBody_*`, `ShockRod_*` are separate meshes. Limit steering to about 25 degrees. `Knuckle_F*` turns with the wheel, and `SteeringLinkage_F` should slide sideways.
- `Strap_*` are shaped around the preview load. Hide them when the bed is empty. The preview logs and pallets are not in the FBX files.

- Wipers turn about the outward normal of the windscreen (Blender axes; the haulers sweep -88, so check the direction): Pup (-/+.024, .879, .477), Ranch (0, .675, .738), Flatbed (0, .876, .482), Big Hauler L (-.040, .964, .261) and R (.029, .965, .260), Mammoth (0, .958, .287).
- Mammoth air suspension: `AirSpring_*`, `TrailingArm_*` and shocks on both rear axles, tank and lines in `AirSystem`.
- Repainting: `Body_Paint`, `Hood`, `Tailgate` and `Door_*` hold only the main paint colour. Second colours are in `*_Accent`, unpainted pieces in `*_Trim`.
- `Tailgate_Trim` and `Tailgate_Chains` move with the trailer `Tailgate`, `Drawbar_Trim` with `Drawbar`.

## Checked

- Every FBX was imported again: files, tri counts, hitch positions, one material per mesh, no preview objects inside.
- Every truck was joined to both trailers of its class: hitch heights match exactly, and nothing collides in turns of 0, 15, 30, 45 and 60 degrees.
- Doors, hoods and tailgates were checked in renders with the parts open. Most were also tested for collisions; a few left-side doors were not, because they mirror the tested side.

- A Roblox-sized block character fits in every driver's seat with its head below the roof, and through the doors.

## Good to know

- In the Pup, Ranch, Flatbed and Mammoth, driver and passenger overlap a little in the middle, because block characters are 4 studs wide.
- Above about 15 degrees (Ranch) or 25 degrees (the others), front tyres brush their own steering rods.
- `palette.png` here is a muted version of the shared 32-colour palette, with the same slot layout, for a less cartoonish look.
- Keep the Pup's tailgate shut while towing, it probably touches the trailer coupler.
- Doors brush their seals slightly in the first 20-30 degrees of opening.
- The Big Hauler has radiator, fluids and hoses behind its front flap, but no full engine.
- Not tested: import into Studio and suspension travel.

## Push

The commits are saved locally, but `git push` failed: the command line has no saved GitHub login on this PC (`could not read Username for 'https://github.com'`). No other account or integration was tried. "Push origin" in GitHub Desktop will upload them.

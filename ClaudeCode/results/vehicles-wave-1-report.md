# Vehicles wave 1 report

Five trucks and six trailers, all in `Assets/Vehicles/<Name>/`. Each folder holds `<Name>.blend`, `<Name>.fbx`, `palette.png` and `previews/<Name>_preview.png`. 1 unit = 1 stud, front faces +Y in Blender, origin at the base centre.

## Trucks

| Name | Category role | Hitch | Tris | Meshes | Width / length / height |
|---|---|---|---|---|---|
| Pup Pickup [142] (`PupPickup`) | Pickup, speed (starter, 2 seats) | HitchBall | 30,841 | 53 | 7.18 / 18.56 / 7.47 |
| Ranch Pickup [143] (`RanchPickup`) | Pickup, capacity (4 doors, dual rear wheels) | HitchBall | 31,533 | 54 | 9.56 / 24.16 / 7.80 |
| Flatbed Runner [153] (`FlatbedRunner`) | Medium hauler, capacity (up to 4 packages) | MidHitch | 31,658 | 56 | 8.46 / 23.56 / 8.56 |
| Big Hauler [151] (`BigHauler`) | Medium hauler, speed | MidHitch | 31,958 | 53 | 10.04 / 25.62 / 11.01 |
| Mammoth Hauler [165] (`MammothHauler`) | Biggest hauler, capacity | FifthWheel | 37,349 | 71 | 9.62 / 33.87 / 12.55 |

## Trailers

| Name | Coupler | Fits | Tris | Meshes | Width / length / height |
|---|---|---|---|---|---|
| `ShortTrailer` | HitchBall | Pickups | 18,566 | 30 | 6.40 / 11.50 / 4.67 |
| `BigShortTrailer` | HitchBall | Pickups | 24,961 | 41 | 7.20 / 14.49 / 4.97 |
| `LongTrailer` | MidHitch | Medium haulers | 24,381 | 42 | 7.57 / 19.98 / 5.77 |
| `BigLongTrailer` | MidHitch | Medium haulers | 27,953 | 52 | 8.18 / 24.99 / 6.71 |
| `LogTrailer` [168] | FifthWheel | Biggest haulers | 24,254 | 40 | 7.40 / 17.51 / 6.58 |
| `BigLogTrailer` | FifthWheel | Biggest haulers | 27,639 | 66 | 8.39 / 23.99 / 8.81 |

The largest single mesh is 4,923 tris, well under the 20,000 cap. Totals are above the original 15-25k aim because of the engines, door insides and other opening parts.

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
| `Tailgate` | Pup, Ranch, short and long trailers | x +90 |
| `ToolboxDoor_R1` / `ToolboxDoor_L1`, `L2` | Flatbed | y +90 / -90 |

- Meshes that share a hinge must turn together: `Door_*`, `Door_*_Accent`, `Door_*_Trim` and `Glass_Door_*`; also `Hood_*` and `Tailgate_*`.
- `SteeringWheel`, `Wheel_*`, `Knuckle_*`, `Arms_*`, `Spring_*`, `ShockBody_*`, `ShockRod_*` are separate meshes. Limit steering to about 25 degrees. `Knuckle_F*` turns with the wheel, and `SteeringLinkage_F` should slide sideways.
- `Strap_*` are shaped around the preview load. Hide them when the bed is empty. The preview logs and crates are not in the FBX files.

## Checked

- Every FBX was imported again: files, tri counts, hitch positions, one material per mesh, no preview objects inside.
- Every truck was joined to both trailers of its class: hitch heights match exactly, and nothing collides in turns of 0, 15, 30, 45 and 60 degrees.
- Doors, hoods and tailgates were checked in renders with the parts open. Most were also tested for collisions; a few left-side doors were not, because they mirror the tested side.

## Good to know

- `palette.png` here is a muted version of the shared 32-colour palette, with the same slot layout, for a less cartoonish look.
- Keep the Pup's tailgate shut while towing, it probably touches the trailer coupler.
- Doors brush their seals slightly in the first 20-30 degrees of opening.
- The Big Hauler has radiator, fluids and hoses behind its front flap, but no full engine.
- Not tested: import into Studio and suspension travel.

## Push

The commits are saved locally, but `git push` failed: the command line has no saved GitHub login on this PC (`could not read Username for 'https://github.com'`). No other account or integration was tried. "Push origin" in GitHub Desktop will upload them.

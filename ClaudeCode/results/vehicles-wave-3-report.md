# Vehicles wave 3 report: work machines

In progress: rows are added as each machine passes its checks. Files are in `Assets/Vehicles/<Name>/`, set up like waves 1 and 2. The FBX files are in the rest pose (forks or claw low). Logs and pallets in the previews are not exported. Angles are Blender degrees, +Y is the front.

| Name | Category role | Tris | Meshes | Width / length / height |
|---|---|---|---|---|
| `BantamForklift` | Forklift, 1 pallet, small and agile | 21,702 | 33 | 6.4 / 12.0 / 8.2 |
| `Twinfork` | Forklift, 2 pallets stacked | 27,622 | 37 | 7.2 / 14.1 / 9.4 |
| `Trifork` | Forklift, 3 pallets stacked, fastest and strongest | 33,934 | 54 | 8.6 / 17.7 / 12.6 |

## Forklifts

The fork spacing fits the pallet model in `Assets/Props/Pallet`. All three lift a pallet higher than the Flatbed Runner's deck.

| | Tilt pin | Mast stages | Highest pallet underside | Rear steering | Openings | Wipers |
|---|---|---|---|---|---|---|
| `BantamForklift` | (0, -.38, 1.05) | 2, lift 0-9.6 | 9.4 | 40 | `Hood` and `Seat` together x +58 | none, no windscreen |
| `Twinfork` | (0, .19, 1.25) | 2, lift 0-12 | 11.8 | 38 | `Hood` x -58 | `Wiper_L` -88 about (0, 1, .1145) |
| `Trifork` | (0, 1.25, 1.75) | 3, lift 0-18 | 17.8 | 28 | `Door_L/R` z -55/+55, `Hood` x -55 | -85 about (0, 1, .135) |

- Tilt: turn `Mast_Outer`, `Mast_Mid`, `Mast_Inner`, `Carriage` and `Forks` together about x, +10 back and -6 forward. Then slide them along the tilted mast.
- Lift by h, two stages: `Mast_Inner` h/2, `Carriage` and `Forks` h. Three stages: `Mast_Mid` h/3, `Mast_Inner` 2h/3, `Carriage` and `Forks` h.
- `Cyl_Lift_*_Body` moves with `Mast_Outer`, `Cyl_Lift_*_Rod` with the first moving stage. `Cyl_Tilt_*_Body` turns on its chassis pin toward the mast, and the rod takes the same angle at the mast end.
- Steering: turn `Wheel_RL/RR` about the origin of `Knuckle_RL/RR`, not about the wheel centre.
- Tilt forward only with the forks raised 0.6 or more.
- With a full stack the driver cannot see over the load, so carry it low and reverse, or raise the camera.

## Good to know

- Not tested: import into Studio.
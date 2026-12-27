# Vehicles wave 2 report

In progress: rows are added as each vehicle passes its checks. Files are in `Assets/Vehicles/<Name>/`, set up like wave 1. The previews are loaded with logs cut from the tree models. Those logs are not in the FBX files.

| Name | Category role | Hitch | Load space (width x length) | Load in the preview | Tris | Width / length / height |
|---|---|---|---|---|---|---|
| `MuleTruck` | Medium hauler, capacity | MidHitch | 5.44 x 7.4 | 18 logs | 32,413 | 8.60 / 20.39 / 9.04 |
| `CrewHauler` | Medium hauler, speed, 5 seats | MidHitch | 5.4 x 7.4 | 12 logs | 33,049 | 8.84 / 25.89 / 9.15 |
| `ShadowHauler` | Biggest hauler, speed | FifthWheel | 7.1 x 7.4 | 18 logs | 39,901 | 9.42 / 28.04 / 11.01 |
| `YetiHauler` | Biggest hauler, capacity, arctic 8x8 | FifthWheel | 7.1 x 11.1 | 33 logs | 41,944 | 10.0 / 30.62 / 12.42 |

## Moving parts

Blender degrees. Pivots sit on the hinge or axle. Wipers turn about the outward normal of the windscreen.

| Vehicle | Doors | Hood | Tailgate | Wipers | Other |
|---|---|---|---|---|---|
| `MuleTruck` | 70 | 60 | 90 | -85 about (0, .994, .109) | `ToolboxDoor_L1/L2` y -90 |
| `CrewHauler` | 68 (four doors) | stop at 44, the wiper is in the way after that | 90 | -85 about (0, .757, .653) | `ToolboxDoor_L1/L2` y -90, `ToolboxLid` 50 |
| `ShadowHauler` | 65 | whole nose tilts forward, x -58 | none | 88 on the glass | air suspension on the rear axles |
| `YetiHauler` | 65 | x +55 | none | 88 about (0, 1, .20) | `Plough` has its pivot at the push-arm pin (moving it was not tested) |

## Good to know

- Yeti Hauler: `Wheel_M2L/M2R` is the second front axle and steers too (up to 20 degrees). `SnowChain_ML/MR/RL/RR` must spin with their wheels.
- Every truck was joined to both trailers of its class: nothing collides in turns of 0 to 60 degrees.
- At 25 degrees of steering the front tyres brush their own steering parts, as in wave 1.
- Driver and passenger overlap by 0.5 to 0.75 studs in the middle (Mule, Crew).
- Not tested: import into Studio and suspension travel.
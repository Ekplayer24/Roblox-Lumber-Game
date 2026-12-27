# Vehicles wave 2 report

Eleven vehicles, all finished. Files are in `Assets/Vehicles/<Name>/`, set up like wave 1. The previews are loaded with logs cut from the tree models. Those logs are not in the FBX files.

| Name | Category role | Hitch | Load space (width x length) | Load in the preview | Tris | Width / length / height |
|---|---|---|---|---|---|---|
| `MuleTruck` | Medium hauler, capacity | MidHitch | 5.44 x 7.4 | 18 logs | 32,413 | 8.60 / 20.39 / 9.04 |
| `CrewHauler` | Medium hauler, speed, 5 seats | MidHitch | 5.4 x 7.4 | 12 logs | 33,049 | 8.84 / 25.89 / 9.15 |
| `DesertHauler` | Medium hauler, speed, desert | MidHitch | 5.4 x 7.4 | 12 logs | 34,648 | 9.22 / 20.95 / 10.25 |
| `OffRoadHauler` | Medium hauler, capacity, 6x6 | MidHitch | 5.4 x 11.1 | 27 logs | 36,007 | 9.06 / 26.52 / 10.35 |
| `ShadowHauler` | Biggest hauler, speed | FifthWheel | 7.1 x 7.4 | 18 logs | 39,901 | 9.42 / 28.04 / 11.01 |
| `YetiHauler` | Biggest hauler, capacity, arctic 8x8 | FifthWheel | 7.1 x 11.1 | 33 logs | 41,944 | 10.0 / 30.62 / 12.42 |
| `SwampRunner` | Scout truck, 4 seats | HitchBall | 5.4 x 3.8 | 5 logs | 31,847 | 8.02 / 18.90 / 8.78 |
| `RidgeRunner` | Scout SUV, speed, 4 seats | none | boot 3.6 x 3.8 | fits 2 logs or more | 33,298 | 8.46 / 18.56 / 7.79 |
| `IronMule` | Scout SUV, capacity, 4 seats | none | boot 5.48 x 3.8, about 4 high | fits 5 logs, 6 at most | 35,899 | 8.32 / 19.44 / 9.29 |
| `DuneBuggy` | Scout, speed, 2 seats | none | front trunk 3.8 x 1.9 | fits 1 log | 29,510 | 8.86 / 14.94 / 7.14 |
| `TrailRiderATV` | Scout, 1 rider plus passenger step | none | racks only | none | 23,890 | 5.44 / 9.57 / 4.92 |

## Moving parts

Blender degrees. Pivots sit on the hinge or axle. Wipers turn about the outward normal of the windscreen.

| Vehicle | Doors | Hood | Tailgate | Wipers | Other |
|---|---|---|---|---|---|
| `MuleTruck` | 70 | 60 | 90 | -85 about (0, .994, .109) | `ToolboxDoor_L1/L2` y -90 |
| `CrewHauler` | 68 (four doors) | stop at 44, the wiper is in the way after that | 90 | -85 about (0, .757, .653) | `ToolboxDoor_L1/L2` y -90, `ToolboxLid` 50 |
| `DesertHauler` | 70 | front service flap, x +75 | 90 | 88 about (0, .979, .203) | `ToolboxDoor_R1` 90 |
| `OffRoadHauler` | 70 | 60 | 90 | 88 about (0, .965, .261) | `DropSide_L1-3` y -90, `DropSide_R1-3` y +90, toolbox doors 90 |
| `ShadowHauler` | 65 | whole nose tilts forward, x -58 | none | 88 on the glass | air suspension on the rear axles |
| `YetiHauler` | 65 | x +55 | none | 88 about (0, 1, .20) | `Plough` has its pivot at the push-arm pin (moving it was not tested) |
| `SwampRunner` | 65 (four half doors) | 50 | 90 | -88, L (-.035, .921, .387), R (.007, .922, .386) | |
| `RidgeRunner` | 65 (four doors) | 48 | x -70, swings up | -88, L (-.039, .724, .689), R (.012, .726, .687) | `Glass_Tailgate`, `Tailgate_Trim` and `Tailgate_Lamps` move with the tailgate |
| `IronMule` | 65 (four doors) | 50 | barn doors `Door_BL` z -95, `Door_BR` z +95 | -88, L (-.032, .976, .214), R (.005, .977, .214) | spare wheel and ladder turn with the barn doors |
| `DuneBuggy` | none | rear engine cover, x +95 | `Trunk` x +60 | none (no windscreen) | front wheels up to 28, `SteeringWheel` axis (0, -.883, .469) |
| `TrailRiderATV` | none | none | none | none | handlebar = `SteeringWheel`, axis (0, -.342, .940), 30 each way, `Display` turns with it |

## Good to know

- Yeti Hauler: `Wheel_M2L/M2R` is the second front axle and steers too (up to 20 degrees). `SnowChain_ML/MR/RL/RR` must spin with their wheels.
- Off-Road Hauler: the painted `DropSide_*` panels belong to the recolourable paint. Hide the straps before dropping the sides. The rear axles hang on a walking beam (`BogieSpring_L/R`, pivot at the centre pin).
- Every truck was joined to both trailers of its class: nothing collides in turns of 0 to 60 degrees.
- At 25 degrees of steering the front tyres brush their own steering parts, as in wave 1.
- Driver and passenger overlap by 0.5 to 0.75 studs in the middle in the Mule and Crew, and a little in the Desert and Off-Road. In the Swamp Runner and Ridge Runner it is about 1.3 studs.
- ATV: a seated character's legs sink a little into the saddle in the standard sitting pose. A riding pose with the legs 20 degrees outward and 30 degrees down puts the feet in the footwells.
- All textures use the same `palette.png` as wave 1, so one texture in Studio is enough.
- Not tested: import into Studio and suspension travel.
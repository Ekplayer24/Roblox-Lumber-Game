TimberWorks (Low-Poly Roblox Lumber Game)
A low-poly Roblox logging, sawmill, and tycoon game inspired by Lumber Inc, combining automated sawmill production lines with hands-on driving, tree felling, and articulated heavy machinery (opening doors, tailgates, hoods, and working crane booms).
1. Core Game Loop (Lumber Inc Style)
1. Harvest: Drive or walk into the forest, fell trees (pine, oak, birch, redwood) with axes or chainsaws, and cut trunks into logs.
2. Haul: Load logs into a pickup bed, flatbed log truck, or grapple skidder using a loader crane or manual pickup.
3. Process (Sawmill Line): Drop raw logs at the Debarker → conveyor feeds Canter / Headrig → Resaw → Sanding / Planing → Sorting & Palletizing.
4. Sell & Expand: Accept orders from the Order Board (local pickups, delivery trucks, bulk freight), load finished pallets into trucks, earn cash, and unlock faster machines, hired AI workers, new tree biomes, and bigger vehicles.
5. Progression: Upgrade mill tiers, vehicle storage/torque, tool cut speed, and automated yard forklifts/skidders.
2. Art Direction & Blender Pipeline
￼ Style: Crisp, flat-shaded low-poly similar to Lumber Inc — chunky silhouettes, clean bevels, bright earthy greens, warm bark browns, hazard yellows, and muted industrial grays.
￼ Scale: ⁠1 Blender unit = 1 Roblox stud⁠.
￼ Shading: Flat-shaded faces using a single shared 32-color palette PNG (⁠blender/palette.png⁠) so all assets share 1 material per pack for optimal Roblox performance.
￼ Origin & Pivot Rules:
￼ Trees/Props: Base center (⁠Z = 0⁠ in Blender).
￼ Tools: Player grip handle.
￼ Doors: Front vertical hinge edge.
￼ Hood: Rear edge closest to windshield.
￼ Tailgate/Trunk: Bottom horizontal hinge edge.
￼ Crane Booms / Grapples: Main rotational pivot pin.
￼ Wheels: Exact geometric center of axle.
3. Repository Structure
4. Complete Asset List
A. Trees, Logs & Lumber
￼ Trees: Pine (small/med/large), Oak, Birch, Cedar, Dead Snag, Redwood (late-game biome).
￼ Wood Stages: Tree Stump, Raw Unbarked Log, Debarked Log, Rough Cant, Cut Planks, Sanded Planks, Finished Lumber Pallet (wrapped/strapped).
￼ Environment Props: Rocks, boulders, bushes, wild grass tufts, dirt tire tracks, wooden fences, warning cones, floodlights, fuel barrels.
B. Tools (Player-Equipped)
￼ Felling Axe: Starter tool (slow, low damage).
￼ Heavy Splitting Maul: Better for breaking logs/stumps.
￼ Hand Saw: Precision cut, mid-tier speed.
￼ Chainsaw: Fast felling & bucking, fuel/upgradeable blade.
￼ Cant Hook / Peavey: Rolling and nudging loose logs into trailers.
C. Articulated Vehicles & Heavy Machinery
All vehicles must export moving parts as separate child meshes with exact hinge pivots and hollow interiors (dashboard, seats, floor, hollow bed walls).
￼ Utility Pickup Truck:
￼ ⁠Pickup_Body⁠, ⁠Pickup_DoorL⁠, ⁠Pickup_DoorR⁠, ⁠Pickup_Hood⁠, ⁠Pickup_Tailgate⁠, ⁠Pickup_SteeringWheel⁠, ⁠Pickup_WheelFL/FR/RL/RR⁠
￼ Flatbed Log Truck:
￼ Separate doors, hood, stakes/gates, hydraulic crane boom segments, grapple claw, and wheels.
￼ Yard Forklift:
￼ Separate mast, sliding fork carriage, steering wheel, and rear-steer wheels.
￼ Grapple Skidder:
￼ Articulated center frame pivot, rear winch/boom, and claw.
￼ Mobile Log Crane:
￼ Rotating cab turret, primary boom, secondary stick boom, telescoping tip, hook/grapple.
D. Sawmill & Tycoon Machines (Lumber Inc Style)
￼ Log Delivery Bay: Drop zone with steel ramp & conveyor intake.
￼ Debarker (Tier 1–3): Spinning drum that converts raw bark logs → debarked logs.
￼ Canter / Headrig Saw (Tier 1–3): Converts debarked logs → squared cants.
￼ Resaw Machine (Tier 1–3): Slices cants → rough planks.
￼ Sander / Planer (Tier 1–3): Polishes rough planks → finished planks.
￼ Sorting & Palletizer: Stacks planks onto wooden pallets for truck pickup.
￼ Conveyor Belts: Straight, curved, angled inclines, and diverter gates.
￼ Order Board & Truck Loading Dock: Visual parking stalls with glowing zone indicators.
5. Map Layout
￼ Central Yard: Flat, wide turning radii so long log trucks don’t get stuck.
￼ Sawmill Floor: Modular concrete pads that visually expand/upgrade as players buy new machines.
￼ Forests: Gradually increase in elevation and tree value as you drive farther from the yard, connected by winding low-poly dirt logging roads.
6. Technical Implementation Guide (Roblox Studio)
Opening Doors, Hoods & Tailgates
￼ Use ⁠Motor6D⁠ or welded ⁠Part⁠ pivots inside the vehicle ⁠Model⁠.
￼ Trigger with a ⁠ProximityPrompt⁠ attached to the door handle or tailgate edge.
￼ Use ⁠TweenService⁠ on the ⁠C0⁠/⁠C1⁠ CFrame (rotating around the Blender-placed hinge origin).
￼ Important: Set ⁠CanCollide = false⁠ on doors while animating so players don’t get clipped or flung out of the cab.
Automated Sawmill Pipeline
￼ Each machine checks its input zone/conveyor for a valid wood stage (⁠RawLog⁠, ⁠DebarkedLog⁠, ⁠Cant⁠, etc.).
￼ Wait for ⁠MachineSpeed⁠ seconds (scalable by upgrades and hired worker level).
￼ Tween or spawn the next wood stage on the machine’s output conveyor.
￼ Use ⁠CollectionService⁠ tags (e.g., ⁠Tree⁠, ⁠Log⁠, ⁠SellablePallet⁠, ⁠DoorHinge⁠) to keep scripts decoupled and clean.
Data Persistence (⁠DataStoreService⁠)
Save a single versioned player table:
￼ ⁠Cash⁠, ⁠MillTier⁠, ⁠UnlockedBiomes⁠
￼ ⁠MachineLevels⁠ (Debarker, Canter, Resaw, Sander, Forklift)
￼ ⁠OwnedTools⁠, ⁠OwnedVehicles⁠
7. Blender → Roblox Studio Import Checklist
￼ [ ] Apply Transforms in Blender (⁠Ctrl + A⁠ → Scale & Rotation) before exporting.
￼ [ ] Check Face Normals (no inside-out blue/red faces when viewing Face Orientation).
￼ [ ] Keep Origins on Hinges for doors, hoods, tailgates, and crane booms.
￼ [ ] Export as ⁠.fbx⁠ with ⁠Selected Objects⁠, ⁠Apply Scalings: FBX Units Scale⁠, and ⁠Forward: -Z / Up: Y⁠.
￼ [ ] Studio Collision Fidelity: Set ⁠Box⁠ or ⁠Hull⁠ on logs/pallets; ⁠PreciseConvexDecomposition⁠ only on hollow truck beds if needed (or build invisible welded collision walls for the bed floor/sides).
￼ [ ] Separate Texture: Upload ⁠palette.png⁠ once and reuse its ⁠rbxassetid://⁠ across all mesh parts.
8. Development Roadmap (MVP → Full Game)
￼ Phase 1 (MVP): Pine tree chopping, raw log pickup, single-line sawmill (Debarker → Saw → Sell Zone), starter pickup truck with opening doors & tailgate.
￼ Phase 2 (Articulation & Hauling): Flatbed log truck with crane boom, forklift pallet loading, Order Board with timed payouts.
￼ Phase 3 (Lumber Inc Automation): AI workers/managers for each machine, conveyor upgrades, multiple forest biomes (Oak, Birch, Redwood).
￼ Phase 4 (Polish & Retention): Sound effects (chainsaw rev, door slam, saw whine), particle woodchips, day/night cycle with truck headlights, rebirth/prestige mill system.

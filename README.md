# TimberWorks (Low-Poly Roblox Lumber Game)

A low-poly Roblox logging, sawmill, and tycoon game inspired by Lumber Inc, combining automated sawmill production lines with hands-on driving, tree felling, and articulated heavy machinery (opening doors, tailgates, hoods, and working crane booms).

## 1. Core Game Loop (Lumber Inc Style)

1. Harvest: Drive or walk into the forest, fell trees (pine, oak, birch, redwood) with axes or chainsaws, and cut trunks into logs.
2. Haul: Load logs into a pickup bed, flatbed log truck, or grapple skidder using a loader crane or manual pickup.
3. Process (Sawmill Line): Drop raw logs at the Debarker → conveyor feeds Canter / Headrig → Resaw → Sanding / Planing → Sorting & Palletizing.
4. Sell & Expand: Accept orders from the Order Board (local pickups, delivery trucks, bulk freight), load finished pallets into trucks, earn cash, and unlock faster machines, hired AI workers, new tree biomes, and bigger vehicles.
5. Progression: Upgrade mill tiers, vehicle storage/torque, tool cut speed, and automated yard forklifts/skidders.

## 2. Art Direction & Blender Pipeline

- Style: Crisp, flat-shaded low-poly similar to Lumber Inc — chunky silhouettes, clean bevels, bright earthy greens, warm bark browns, hazard yellows, and muted industrial grays.
- Reference style: the tree pack images in `Assets/reference/` plus the in-game screenshot (`tree-ingame.png`) — **slightly low-poly, not hard low-poly**. Soft, detailed canopies with gentle facets and dense leaf clusters like the in-game trees, not chunky faceted blobs or cubes. Trunks are tapered cylinders, slightly bent, with a few small branches. Muted greens for leaves, warm browns for bark. Seasonal variants just swap the leaf colour (green, orange, red, yellow, snowy white). Match this look for every tree.
- Scale: 1 Blender unit = 1 Roblox stud.
- Shading: Flat-shaded faces using a single shared 32-color palette PNG (`blender/palette.png`) so all assets share 1 material per pack for optimal Roblox performance.
- Origin & Pivot Rules:
  - Trees/Props: Base center (Z = 0 in Blender).
  - Tools: Player grip handle.
  - Doors: Front vertical hinge edge.
  - Hood: Rear edge closest to windshield.
  - Tailgate/Trunk: Bottom horizontal hinge edge.
  - Crane Booms / Grapples: Main rotational pivot pin.
  - Wheels: Exact geometric center of axle.

## 3. Repository Structure

- `README.md` — this file: game design, asset list, build process, and Claude prompts.
- `Assets/` — imported tree/vehicle/machine models and `.fbx` files.
- `Assets/Trees/` — tree models, one subfolder per tree type (e.g. `PineSmall/`, `Oak/`, `Birch/`), each holding that type's base model, its shape variants, its Winter seasonal version, and its `previews/` (including `previews/small/` JPEGs). The shared 32-color `palette.png` stays at the top of `Assets/Trees/` — nothing loose at the top level.
- `Assets/reference/` — tree reference images (style target for every tree, including `tree-ingame.png`, the main style reference) and Studio screenshots.
- `blender/` — `.blend` source files and the shared `palette.png`.
- `src/` — Luau scripts (chop system, sawmill machines, saving).

## 4. Complete Asset List

### A. Trees, Logs & Lumber

Trees — prices and hit counts are **placeholders** for tuning, not final.

| # | Tree | Price | Hits | Where it grows | Look |
|---|---|---|---|---|---|
| 1 | Pine (small) | $120 | 8 | Forest near the yard | Small conifer, dark green |
| 2 | Oak | $145 | 12 | All around the map | Brown trunk, round green canopy |
| 3 | Birch | $193 | 22 | All around the map | White bark, black stripes, light leaves |
| 4 | Dead Snag | $90 | 6 | Scattered dead patches | Bare grey dead trunk, no leaves |
| 5 | Pine (medium) | $200 | 15 | Deeper forest | Medium conifer, dark green |
| 6 | Cedar | $260 | 30 | Mid forest | Tall straight trunk, blue-green foliage |
| 7 | Sakura | $286 | 38 | All around the map | Pink blossom leaves |
| 8 | Ash | $352 | 45 | Deep forest | Tall straight trunk, grey-green leaves |
| 9 | Shumard Oak | $237 | 23 | Meadow past the bridge | Darker oak, big canopy |
| 10 | Pine (large) | $320 | 25 | Far forest | Large conifer, dark green |
| 11 | Amur Cork | $370 | 49 | Rare spawn, anywhere | Corky brown bark, sparse leaves |
| 12 | Osakazuki | $429 | 65 | Red dirt, high ground | Red/orange maple-like leaves |
| 13 | Hardwood | $440 | 68 | Cave after the bridge | Thick dark trunk, dense canopy |
| 14 | Jacaranda | $578 | 42 | Uncommon, anywhere | Purple flowers |
| 15 | Redwood | $1,500 | 150 | Late-game biome, far forest | Giant reddish trunk, huge canopy |
| 16 | Golden | $1,999 | 240 | Rare spawn, anywhere | Gold trunk and gold leaves |
| 17 | Overwood | $3,300 | 455 | Cave after the bridge | Huge dark endgame tree |

Build order — one at a time, in this order: Pine (small), Oak, Birch, Dead Snag, Pine (medium), Cedar, Sakura, Ash, Shumard Oak, Pine (large), Amur Cork, Osakazuki, Hardwood, Jacaranda, Redwood, Golden, Overwood.

#### Tree variants

**Lightning Struck (storm event):** any tree can be struck by lightning during a storm. Same tree with a charred blackened look and a slight glow, worth **~1.5x** its normal price, same hits. (Struck Oak $217, Struck Birch $289, Struck Ash $528, and so on.)

**Event trees (seasonal, limited-time):**

| Tree | Price | Hits | Event | Look |
|---|---|---|---|---|
| Ghost Tree | $420 | 30 | Halloween | Pale glowing white, see-through leaves |
| Bonewood | $340 | 87 | Halloween | Bare white branches, no leaves |
| Veinwood | $720 | 205 | Halloween | Dark trunk with glowing red veins |

Wood Stages: Tree Stump, Raw Unbarked Log, Debarked Log, Rough Cant, Cut Planks, Sanded Planks, Finished Lumber Pallet (wrapped/strapped).

#### Seasonal trees

Trees change with the real-world seasons.

- **Modeling phase:** build a Winter version (snow on the canopy and branches) for each tree type, as a seasonal variant of the base shape — one per type, not per shape-variant. Do NOT multiply the 7 shape variants by seasons.
- **Studio-phase system (not built yet):** the game reads the real date and swaps the trees — winter shows the snowy Winter versions, spring/summer/fall recolor the leaves (spring = fresh light green, blossoms on some types; summer = lush green; fall = orange/red/yellow). Wire this up in the Studio phase.
- **Map:** the map is built to look right in winter too — snow on the ground and trees when the season changes.

#### Shape variants (per tree type)

Every tree type gets 7 variants total (base = variant 1): Standard, Small, Tall, Curved (leaning/bent trunk), Wide (broad canopy — the slightly-wider version), Sparse (thin canopy), Twin (forked/double trunk). Dead Snag adapts to: Standard, Short, Tall, Leaning, Broken Top, Forked, Burnt. Base/Standard trees keep their current width — wider is only the Wide variant. All variants use the shared 32-color palette, 1 unit = 1 stud, origin at base center, separate trunk/canopy meshes. Style rules carried through every variant: vibrant saturated greens and browns, clean natural birch bark lines (thin, short, irregular dashes), and visible wood (trunk/branch structure showing through) on big-canopy trees.

Environment Props: Rocks, boulders, bushes, wild grass tufts, dirt tire tracks, wooden fences, warning cones, floodlights, fuel barrels.

### B. Tools (Player-Equipped)

- Felling Axe: Starter tool (slow, low damage).
- Heavy Splitting Maul: Better for breaking logs/stumps.
- Hand Saw: Precision cut, mid-tier speed.
- Chainsaw: Fast felling & bucking, fuel/upgradeable blade.
- Cant Hook / Peavey: Rolling and nudging loose logs into trailers.

### C. Articulated Vehicles & Heavy Machinery

All vehicles must export moving parts as separate child meshes with exact hinge pivots and hollow interiors (dashboard, seats, floor, hollow bed walls).

- Utility Pickup Truck: `Pickup_Body`, `Pickup_DoorL`, `Pickup_DoorR`, `Pickup_Hood`, `Pickup_Tailgate`, `Pickup_SteeringWheel`, `Pickup_WheelFL/FR/RL/RR`
- Flatbed Log Truck: Separate doors, hood, stakes/gates, hydraulic crane boom segments, grapple claw, and wheels.
- Yard Forklift: Separate mast, sliding fork carriage, steering wheel, and rear-steer wheels.
- Grapple Skidder: Articulated center frame pivot, rear winch/boom, and claw.
- Mobile Log Crane: Rotating cab turret, primary boom, secondary stick boom, telescoping tip, hook/grapple.

### D. Sawmill & Tycoon Machines (Lumber Inc Style)

- Log Delivery Bay: Drop zone with steel ramp & conveyor intake.
- Debarker (Tier 1–3): Spinning drum that converts raw bark logs → debarked logs.
- Canter / Headrig Saw (Tier 1–3): Converts debarked logs → squared cants.
- Resaw Machine (Tier 1–3): Slices cants → rough planks.
- Sander / Planer (Tier 1–3): Polishes rough planks → finished planks.
- Sorting & Palletizer: Stacks planks onto wooden pallets for truck pickup.
- Conveyor Belts: Straight, curved, angled inclines, and diverter gates.
- Order Board & Truck Loading Dock: Visual parking stalls with glowing zone indicators.

## 5. Map Layout

- Central Yard: Flat, wide turning radii so long log trucks don’t get stuck.
- Sawmill Floor: Modular concrete pads that visually expand/upgrade as players buy new machines.
- Forests: Gradually increase in elevation and tree value as you drive farther from the yard, connected by winding low-poly dirt logging roads.

## 6. Technical Implementation Guide (Roblox Studio)

Opening Doors, Hoods & Tailgates
- Use `Motor6D` or welded `Part` pivots inside the vehicle `Model`.
- Trigger with a `ProximityPrompt` attached to the door handle or tailgate edge.
- Use `TweenService` on the `C0`/`C1` CFrame (rotating around the Blender-placed hinge origin).
- Important: Set `CanCollide = false` on doors while animating so players don’t get clipped or flung out of the cab.

Automated Sawmill Pipeline
- Each machine checks its input zone/conveyor for a valid wood stage (`RawLog`, `DebarkedLog`, `Cant`, etc.).
- Wait for `MachineSpeed` seconds (scalable by upgrades and hired worker level).
- Tween or spawn the next wood stage on the machine’s output conveyor.
- Use `CollectionService` tags (e.g., `Tree`, `Log`, `SellablePallet`, `DoorHinge`) to keep scripts decoupled and clean.

Data Persistence (`DataStoreService`)
Save a single versioned player table:
- `Cash`, `MillTier`, `UnlockedBiomes`
- `MachineLevels` (Debarker, Canter, Resaw, Sander, Forklift)
- `OwnedTools`, `OwnedVehicles`

## 7. Blender → Roblox Studio Import Checklist

- [ ] Apply Transforms in Blender (`Ctrl + A` → Scale & Rotation) before exporting.
- [ ] Check Face Normals (no inside-out blue/red faces when viewing Face Orientation).
- [ ] Keep Origins on Hinges for doors, hoods, tailgates, and crane booms.
- [ ] Export as `.fbx` with `Selected Objects`, `Apply Scalings: FBX Units Scale`, and `Forward: -Z / Up: Y`.
- [ ] Studio Collision Fidelity: Set `Box` or `Hull` on logs/pallets; `PreciseConvexDecomposition` only on hollow truck beds if needed (or build invisible welded collision walls for the bed floor/sides).
- [ ] Separate Texture: Upload `palette.png` once and reuse its `rbxassetid://` across all mesh parts.

## 8. Development Roadmap (MVP → Full Game)

- Phase 1 (MVP): Pine tree chopping, raw log pickup, single-line sawmill (Debarker → Saw → Sell Zone), starter pickup truck with opening doors & tailgate.
- Phase 2 (Articulation & Hauling): Flatbed log truck with crane boom, forklift pallet loading, Order Board with timed payouts.
- Phase 3 (Lumber Inc Automation): AI workers/managers for each machine, conveyor upgrades, multiple forest biomes (Oak, Birch, Redwood).
- Phase 4 (Polish & Retention): Sound effects (chainsaw rev, door slam, saw whine), particle woodchips, day/night cycle with truck headlights, rebirth/prestige mill system.

## 9. Tree Build Process — One Tree at a Time

Every tree goes through the same 5 steps. Do one tree fully, test it, commit it, then move to the next. Don't start the next tree until the current one works in-game.

1. **Model** — model the tree in Blender following the art rules in section 2 (slightly low-poly like the in-game screenshot, shared 32-color palette, origin at base center, 1 unit = 1 stud). Export as FBX and import it into Studio. If Blender stalls on a tree, build that tree in Studio with parts as a placeholder and replace it later.
2. **Wire it up** — health, price, and spawn location as attributes on the model. The first tree (Pine small) also builds the shared chop system; later trees reuse it, they don't rebuild it.
3. **Place it** — put copies in the right area of the map (near spawn for now if that area doesn't exist yet).
4. **Test it** — chop it down in Play mode. It should shake on hits, fall at 0 health, split into log pieces, and respawn after 60 seconds.
5. **Commit it** — save the place, commit the scripts/models to this repo with the tree name in the commit message (e.g. `Add Pine small tree + chop system`).

### The shared chop system (built with Pine small, reused by all)
- An Axe tool in StarterPack. Clicking a tree removes 1 health.
- Tree shakes a little on each hit.
- At 0 health: tree falls over and splits into 3-4 log pieces the player can pick up and load onto a truck — pieces sized to fit a truck bed, each worth its share of the tree's price. Tree respawns after 60 seconds.
- Health and price live in attributes on each tree model, so a new tree is just a new model with different numbers.
- Wind sway: leaves and branches sway gently in the wind — a shared sway script built with Pine (small) that every tree reuses (subtle sine-based movement on the canopy, never still).

## 10. Tools — What to Use to Make the Trees

| Tool | What it's for | When to use it |
|---|---|---|
| **Claude Desktop + Roblox Studio MCP** | Build trees, place them, and write the chop scripts directly in the open Studio place | **Every tree — this is the main tool.** Paste the prompts in section 11 into Claude Desktop (it's the one connected to Studio). |
| **Blender MCP (blender-mcp)** | Model trees in Blender, export FBX, import to Studio | Every tree, for the low-poly look in section 2. Falls back to Studio parts if it stalls. |
| **GitHub (this repo)** | README, docs, and version control for scripts and models | After each tree is tested and working. |
| **roblox-dev plugin (in Claude Desktop)** | Luau best practices, remotes, DataStores | Later, when adding saving, trucks, and the sawmill. Not needed for trees. |

## 11. Claude Prompts — One Per Tree

Paste these into **Claude Desktop** (the one connected to Roblox Studio). Do one prompt, test the tree in Play mode, then do the next. Each prompt says "do ONLY this tree" on purpose.

### 1 — Pine (small) — builds the chop system too

```
In my open Roblox Studio place (Lumber Game), build the Pine (small) tree and the shared tree-chopping system. Do ONLY this tree, nothing else.

Tree: Pine (small) — the starter tree.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Small conifer of stacked soft cones, dark green, about 6 studs tall. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 8 hits to chop down. Sale price (placeholder): $120 for the whole tree, split across its log pieces.
- Place 5 small Pines in the forest near the yard. Name each model "PineSmallTree" and put them in a folder called "Trees" in Workspace.

Chop system (build this once, every later tree will reuse it):
- Give me an Axe tool in StarterPack. Clicking a tree with the axe removes 1 health.
- Show the tree shaking a little on each hit.
- At 0 health the tree falls over and splits into 3-4 log pieces the player can pick up and load onto a truck — pieces sized to fit a truck bed, each worth its share of the tree's price. The tree respawns after 60 seconds.
- Store each tree's health and price in attributes on the model, so later trees just change the numbers.
- Wind sway: build the shared wind sway with this tree too — leaves and branches sway gently in the wind (subtle sine-based movement on the canopy). Every later tree reuses it.

Model it in Blender with the palette if you can; if Blender stalls, build it in Studio with parts as a placeholder and we'll replace it later.
```

### 2 — Oak

```
In my open Roblox Studio place (Lumber Game), build the Oak tree. Do ONLY this tree, nothing else.

Tree: Oak.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Brown trunk, about 8 studs tall, with a round green leaf canopy. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 12 hits to chop down. Sale price (placeholder): $145 for the whole tree, split across its log pieces.
- Place 5 Oak trees near the spawn area. Name each model "OakTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 3 — Birch

```
In my open Roblox Studio place (Lumber Game), build the Birch tree. Do ONLY this tree, nothing else.

Tree: Birch.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. White trunk with thin black stripes, about 10 studs tall, with a light green leaf canopy. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 22 hits to chop down. Sale price (placeholder): $193 for the whole tree, split across its log pieces.
- Place 5 Birch trees near the spawn area. Name each model "BirchTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 4 — Dead Snag

```
In my open Roblox Studio place (Lumber Game), build the Dead Snag tree. Do ONLY this tree, nothing else.

Tree: Dead Snag.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Bare grey dead trunk with a few bare branches and no leaves, about 8 studs tall. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 6 hits to chop down. Sale price (placeholder): $90 for the whole tree, split across its log pieces.
- Place 4 Dead Snags in scattered dead patches around the map. Name each model "DeadSnagTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 5 — Pine (medium)

```
In my open Roblox Studio place (Lumber Game), build the Pine (medium) tree. Do ONLY this tree, nothing else.

Tree: Pine (medium).
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Medium conifer of stacked soft cones, dark green, about 10 studs tall. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 15 hits to chop down. Sale price (placeholder): $200 for the whole tree, split across its log pieces.
- Place 5 medium Pines in the deeper forest. Name each model "PineMediumTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 6 — Cedar

```
In my open Roblox Studio place (Lumber Game), build the Cedar tree. Do ONLY this tree, nothing else.

Tree: Cedar.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Tall straight brown trunk, about 13 studs tall, with blue-green foliage. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 30 hits to chop down. Sale price (placeholder): $260 for the whole tree, split across its log pieces.
- Place 4 Cedar trees in the mid forest area (near spawn for now if that area doesn't exist yet). Name each model "CedarTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 7 — Sakura

```
In my open Roblox Studio place (Lumber Game), build the Sakura tree. Do ONLY this tree, nothing else.

Tree: Sakura.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Brown trunk, about 9 studs tall, with a pink blossom canopy. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 38 hits to chop down. Sale price (placeholder): $286 for the whole tree, split across its log pieces.
- Place 4 Sakura trees around the map. Name each model "SakuraTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 8 — Ash

```
In my open Roblox Studio place (Lumber Game), build the Ash tree. Do ONLY this tree, nothing else.

Tree: Ash — a deep forest tree.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Tall, straight brown-grey trunk, about 14 studs tall, with a grey-green leaf canopy. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 45 hits to chop down. Sale price (placeholder): $352 for the whole tree, split across its log pieces.
- Place 4 Ash trees in the deep forest area (near spawn for now if that area doesn't exist yet). Name each model "AshTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 9 — Shumard Oak

```
In my open Roblox Studio place (Lumber Game), build the Shumard Oak tree. Do ONLY this tree, nothing else.

Tree: Shumard Oak.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Darker brown trunk than Oak, about 10 studs tall, with a big dark-green canopy. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 23 hits to chop down. Sale price (placeholder): $237 for the whole tree, split across its log pieces.
- Place 4 Shumard Oak trees in the meadow area (near spawn for now if that area doesn't exist yet). Name each model "ShumardOakTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 10 — Pine (large)

```
In my open Roblox Studio place (Lumber Game), build the Pine (large) tree. Do ONLY this tree, nothing else.

Tree: Pine (large).
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Large conifer of stacked soft cones, dark green, about 15 studs tall. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 25 hits to chop down. Sale price (placeholder): $320 for the whole tree, split across its log pieces.
- Place 4 large Pines in the far forest. Name each model "PineLargeTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 11 — Amur Cork

```
In my open Roblox Studio place (Lumber Game), build the Amur Cork tree. Do ONLY this tree, nothing else.

Tree: Amur Cork — a rare spawn.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Thick corky brown bark trunk, about 9 studs tall, with sparse light-green leaves. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 49 hits to chop down. Sale price (placeholder): $370 for the whole tree, split across its log pieces.
- Place only 2 Amur Cork trees, spread out around the map. Name each model "AmurCorkTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 12 — Osakazuki

```
In my open Roblox Studio place (Lumber Game), build the Osakazuki tree. Do ONLY this tree, nothing else.

Tree: Osakazuki — a high-ground maple.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Brown trunk, about 9 studs tall, with a red/orange maple-like leaf canopy. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 65 hits to chop down. Sale price (placeholder): $429 for the whole tree, split across its log pieces.
- Place 4 Osakazuki trees on high ground (near spawn for now if that area doesn't exist yet). Name each model "OsakazukiTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 13 — Hardwood

```
In my open Roblox Studio place (Lumber Game), build the Hardwood tree. Do ONLY this tree, nothing else.

Tree: Hardwood — a cave tree.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Very thick dark-brown trunk, about 12 studs tall, with a dense dark-green canopy. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 68 hits to chop down. Sale price (placeholder): $440 for the whole tree, split across its log pieces.
- Place 4 Hardwood trees in the cave area (near spawn for now if that area doesn't exist yet). Name each model "HardwoodTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 14 — Jacaranda

```
In my open Roblox Studio place (Lumber Game), build the Jacaranda tree. Do ONLY this tree, nothing else.

Tree: Jacaranda — the rare purple tree.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Brown trunk, about 10 studs tall, with a purple flower canopy. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 42 hits to chop down. Sale price (placeholder): $578 for the whole tree, split across its log pieces.
- Place 3 Jacaranda trees spread out around the map. Name each model "JacarandaTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 15 — Redwood

```
In my open Roblox Studio place (Lumber Game), build the Redwood tree. Do ONLY this tree, nothing else.

Tree: Redwood — a late-game biome tree.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Giant reddish-brown trunk, about 20 studs tall and 3 studs thick, with a huge green canopy. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 150 hits to chop down. Sale price (placeholder): $1,500 for the whole tree, split across its log pieces.
- Place 3 Redwood trees in the far forest late-game biome (near spawn for now if that area doesn't exist yet). Name each model "RedwoodTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 16 — Golden

```
In my open Roblox Studio place (Lumber Game), build the Golden tree. Do ONLY this tree, nothing else.

Tree: Golden — a rare tree.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Gold trunk and gold leaf canopy, about 10 studs tall. Add a small sparkle/glow effect if it's easy. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 240 hits to chop down. Sale price (placeholder): $1,999 for the whole tree, split across its log pieces.
- Place only 1 Golden tree, far from spawn. Name the model "GoldenTree" and put it in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### 17 — Overwood

```
In my open Roblox Studio place (Lumber Game), build the Overwood tree. Do ONLY this tree, nothing else.

Tree: Overwood — the endgame tree.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Huge dark trunk, about 18 studs tall and 3 studs thick, with a massive dark-green canopy. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 455 hits to chop down. Sale price (placeholder): $3,300 for the whole tree, split across its log pieces.
- Place only 1 Overwood tree, in the cave area (near spawn for now if that area doesn't exist yet). Name the model "OverwoodTree" and put it in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

### Variants — Lightning Struck (after the normal trees)

```
In my open Roblox Studio place (Lumber Game), add the Lightning Struck variant. Do ONLY this, nothing else.

- Add a simple storm event: every few minutes a storm starts for a short time, and one random tree on the map gets struck by lightning.
- A struck tree turns charred black with a slight glow, keeps the same hits, but is worth 1.5x its normal price (Oak $217, Birch $289, Ash $528, and so on for every tree).
- When a struck tree is chopped down it drops a "Struck Log" worth the higher price.
- The tree respawns as a normal tree.
```

### Variants — Event trees (Halloween set)

```
In my open Roblox Studio place (Lumber Game), build the Ghost Tree. Do ONLY this tree, nothing else.

Tree: Ghost Tree — Halloween event tree.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Pale white trunk and see-through white leaves, about 10 studs tall, with a soft glow. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 30 hits to chop down. Sale price (placeholder): $420 for the whole tree, split across its log pieces.
- Place 3 Ghost Trees around the map. Name each model "GhostTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

```
In my open Roblox Studio place (Lumber Game), build the Bonewood tree. Do ONLY this tree, nothing else.

Tree: Bonewood — Halloween event tree.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. White trunk with bare white branches and no leaves, about 9 studs tall. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 87 hits to chop down. Sale price (placeholder): $340 for the whole tree, split across its log pieces.
- Place 3 Bonewood trees around the map. Name each model "BonewoodTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

```
In my open Roblox Studio place (Lumber Game), build the Veinwood tree. Do ONLY this tree, nothing else.

Tree: Veinwood — Halloween event tree.
- Look: slightly low-poly, like the in-game screenshot in Assets/reference/tree-ingame.png — soft detailed canopy with gentle facets and dense leaf clusters, not hard chunky low-poly; tapered slightly-bent trunk. Dark trunk with glowing red veins, about 12 studs tall, with dark-red leaves. Use the shared 32-color palette. Origin at the base center, 1 Blender unit = 1 stud.
- Health: 205 hits to chop down. Sale price (placeholder): $720 for the whole tree, split across its log pieces.
- Place 2 Veinwood trees around the map. Name each model "VeinwoodTree" and put them in the "Trees" folder in Workspace.

Use the chop system we already built for Pine (small). Do NOT rebuild it — just set this tree's health and price attributes and make sure it shakes, falls, splits into log pieces, respawns, and sways in the wind like Pine does.
```

## Progress Tracker

Live progress for the whole build — every tree type and variant, the map, tools, vehicles, gamepass items, and Studio work, with statuses, files, preview screenshots, and a daily log of what was done each day:

[TimberWorks — Progress Tracker](https://docs.google.com/spreadsheets/d/1zfxownzgDeIkkztmsnqzKwDPSC8aGUYaX0APtB4FTi4/edit)

The sheet is link-only (anyone with the link can view). It is updated with the 12pm and 9pm daily progress reports.

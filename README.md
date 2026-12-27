# TimberWorks — Roblox lumber game

A slightly low-poly Roblox logging / sawmill / tycoon game in the style of
Lumber INC. **Chop. Haul. Mill. Sell.**

- **Game name:** TimberWorks (lives in `Config.GameName` only — do not
  rename it anywhere else).
- **Repo:** [Ekplayer24/Roblox-Lumber-Game](https://github.com/Ekplayer24/Roblox-Lumber-Game)
  (public since Dec 21, 2026), branch `main`.
- **Owner / decision-maker:** ekplayer. His call is final on look, names,
  and scope. When his words could mean more than one thing, his reference
  screenshots are the definition — not a guess.
- **Progress tracker (live source of truth):**
  [TimberWorks — Progress Tracker](https://docs.google.com/spreadsheets/d/1zfxownzgDeIkkztmsnqzKwDPSC8aGUYaX0APtB4FTi4/edit)
  — Dashboard tab up front, every item with a status, file/preview links,
  and a daily log. Sheet totals and row numbers shift after deletes and
  with every run; **the sheet is the live source, not this file.** Do not
  restyle the sheet — its design is locked.

> **If you are a fresh Claude reading this with zero prior context:** read
> this whole file first, then check the progress sheet and the repo's recent
> commits before starting anything. Never redo a finished model. The
> standing worker brief (run queue, accounts, work rules) lives outside the
> repo at `hidden_files/worker_brief.md` in the goal workspace; the
> Studio-phase system specs live in `Studio/DESIGN_NOTES.md` and
> `Studio/LeaderboardBoard_SPEC.md`.

## Current status — Dec 26, 2026

- **Sheet: 299 total / 198 Done / 66.2%.** Repo HEAD `510d459`.
  Laptop and origin are in sync (pulled + pushed in GitHub Desktop Dec 26).
- **Trees are fully done — 157/157.** All 17 tree types, each with base +
  6 shape variants + snowy Winter version + Felled version, plus all 17
  felled-leaves ground batches. No tree work remains except Studio-phase
  wiring (chop system, respawn, seasons).
- **Also done:** map props batch 1 (Pallet, Crate, Biome Signpost, Billboard, Tree Price Board, Rainbow Tree), both lamps (Street Lamp, Placeable Lamp). **Leaderboard board rebuilt Dec 24 ~9:47pm** to ekplayer's new exact reference (see §10) — 8.26 × 6.36 × 1.15 studs, 14,545 tris; the X-brace design is dead. Donation board rebuilt to the same reference (14,494 tris) and Billboard rebuilt industrial (42 × 43 × 7.39 studs, 4,820 tris).
- **Done Dec 26 (Pro, overnight):** all 15 tools — 9 from the prompt plus
  6 extra wave-3 saws Pro added on its own (Emberjaw, Grovekeeper,
  Stormtooth, Kerf Runner, Limb Shuttle, High Reach); vehicles wave 1
  (Pup, Ranch, Flatbed Runner, Big Hauler, Mammoth Hauler + 6 trailer
  variants); buildings (Dealership, TimberlineTools, Refinery +
  Drawbar Trailers + Whetstone shack); Lamp v3/v4; Tree Price Board refresh.
- **Done Dec 26 (laptop, free plan):** Biome Signpost rework, Street Lamp
  modern-LED rework + tripod variant, full 17-type tree audit (0 loose
  pieces), RainbowTree loose pieces fixed (30 → 0).
- **Open gap:** tri counts were not stated in Pro's vehicle/building
  commits — check in Blender before import.
- **Next up:** islands/terrain — the map prompt is written, Pro builds
  the map (both islands, bridge, harbor + cargo ship). Then vehicles
  waves 2–4, then the Studio phase.
- **Studio starts only once every model ekplayer wants right now is done.**
  No scripts, wiring, or placement until then. Sound design is the free
  accounts' job (laptop), not Pro's.

## 1. Core game loop

1. **Chop:** fell trees with axes (health bar, e.g. "Oak 9/15") and cut
   felled logs further with saws.
2. **Haul:** drag straight logs into a truck bed (F = Load log, E/Q rotate)
   and drive them to the sawmill.
3. **Process (sawmill line):** Debarker → Canter → Resaw → Sander →
   Palletizer. Logs become planks *of that tree type*.
4. **Ship:** planks load onto crates; forklifts carry crates to the
   **cargo ship** at the harbor/dock. **Crates go on a cargo ship, NOT a
   train** — there is no train station in this game.
5. **Sell & expand:** earn cash, unlock faster machines, hired workers,
   new biomes, bigger vehicles.

Key mechanics that shape everything else:

- **Logs have NO inventory.** Logs are placed onto the vehicle and dumped
  into the sawmill. That is why there is no player trading or auction
  house (rejected — see §8).
- **The sawmill is shared/server-wide.** Everyone in a server uses the
  same sawmill; upgrades apply to the whole server.
- **The cargo ship is shared too.** Payouts are shared equally among
  contributors; idle players get nothing (see §7).

## 2. Art direction — the hard rules

Style: **slightly low-poly, NOT hard low-poly.** Soft, detailed canopies
with gentle facets and dense leaf clusters, like
`Assets/reference/tree-ingame.png`. Trunks are tapered cylinders, slightly
bent, with a few small branches. Muted greens for leaves, warm browns for
bark. Leaves and branches sway gently in the wind (a Studio-phase system).

These rules came from ekplayer's direct feedback and are not negotiable:

- **Breakpoint = ONLY a subtle step where the trunk gets slightly
  thinner at each log-split height. NO dark notch, NO light lip/ring, NO
  groove, NO visible band.** An earlier run built thick pale rings and
  ekplayer said they look horrible — that style is dead, never repeat it.
  The reference is the Lumber INC trunk in his screenshots: stacked
  tapered segments with just a seam at each joint.
- **NO stump.** When a tree is cut down, nothing stays behind — the tree
  just disappears once felled.
- **Felled trunks keep a broken/jagged base end** (like the top end, not a
  flat clean-cut face). **Straight logs keep flat sawn ends with wood
  rings** (those are sawn, not broken).
- **Colours:** leaves and trunks just slightly darker than the earliest
  versions, on ALL trees.
- **Every render gets checked against his reference screenshots in
  `Assets/reference/` BEFORE committing.** A render that doesn't match the
  reference look gets fixed first — never committed hoping he won't notice.
- **Game icon + thumbnails are Blender renders from the actual game
  models — never AI-generated images.** Done when the game is ready for
  its page.

## 3. Blender pipeline & optimization

Assets are made in **Blender and Spline outside Roblox Studio** and
imported later as FBX — **never built from Studio parts**. Studio is only
for scripts, wiring, and placement. Trees are built in Blender (not
Spline) because the deliverable is `.blend` + `.fbx`, which Spline cannot
produce.

- **Scale:** 1 Blender unit = 1 Roblox stud.
- **Shading:** flat-shaded, using a single shared **32-colour palette**
  (`palette.png`) so all assets share 1 material per pack. One material
  per mesh — no extra materials or textures.
- **Origin:** base centre (Z = 0 in Blender) for trees and props; player
  grip handle for tools; hinge edges for doors/hood/tailgate; main pivot
  pin for crane booms/grapples; exact axle centre for wheels.
- **Per-model deliverables:** `.blend` + `.fbx` + exactly **one** preview
  render (`<Model>_preview.png`) in the model's `previews/` folder.
  No progress screenshots, no `small/` subfolders, no extra files in
  `previews/`. `palette.png` is a tracked per-model artifact — commit it
  with the model. `.blend1` files are ignored repo-wide.
- **Tri counts (hard rules):**
  - **Hard cap: 20,000 triangles per MeshPart** (Roblox's limit — one
    mesh, one material). Never ship a mesh over 20k tris.
  - **Trees target ~10k tris or less per whole model.**
  - **Repeated scatter props** (leaf batches, bushes, rocks, lamps) aim
    low — a few hundred to ~2.5k tris each.
  - **Check the tri count in Blender before exporting every model** and
    record it in the commit note / sheet row. If over target, decimate or
    split along natural seams.
- **Export:** apply transforms first (`Ctrl + A` → Scale & Rotation),
  check face normals, export `.fbx` with Selected Objects, Apply Scalings:
  FBX Units Scale, Forward `-Z` / Up `Y`.
- **Studio import:** Collision Fidelity `Box` or `Hull` on logs/pallets;
  `PreciseConvexDecomposition` only on hollow truck beds if needed (or
  build invisible welded collision walls for the bed floor/sides).
  Upload `palette.png` once and reuse its `rbxassetid://` across mesh parts.

### Blender MCP — known gotchas (learned Dec 24)

- The official Blender MCP extension **refuses to start its server unless
  System → Allow Online Access is ON**, and auto-start only fires at
  launch. If the server won't start after a crash: turn online access on,
  fully restart Blender, and check the add-on is still enabled
  (Preferences → Add-ons; a crash can reset preferences and disable it).
- Open Blender Preferences via the **Edit menu only** — Ctrl+, opened
  Preferences windows refuse input. The Python Console does not accept
  typed text. A timed-out paste may not have landed — always verify the
  field before assuming it sent.

## 4. Trees — roster, variants, chop flow

Build order (all 17 done): Pine (small), Oak, Birch, Dead Snag, Pine
(medium), Cedar, Sakura, Ash, Shumard Oak, Pine (large), Amur Cork,
Osakazuki, Hardwood, Jacaranda, Redwood, Golden, Overwood.

| # | Tree | Price* | Hits* | Height | Look |
|---|---|---|---|---|---|
| 1 | Pine (small) | $120 | 8 | ~6 studs | Small conifer, dark green |
| 2 | Oak | $145 | 12 | ~8 studs | Brown trunk, round green canopy |
| 3 | Birch | $193 | 22 | ~10 studs | White bark, black stripes, light leaves |
| 4 | Dead Snag | $90 | 6 | ~8 studs | Bare grey dead trunk, no leaves |
| 5 | Pine (medium) | $200 | 15 | ~10 studs | Medium conifer, dark green |
| 6 | Cedar | $260 | 30 | ~13 studs | Tall straight trunk, blue-green foliage |
| 7 | Sakura | $286 | 38 | ~9 studs | Pink blossom leaves |
| 8 | Ash | $352 | 45 | ~14 studs | Tall straight trunk, grey-green leaves |
| 9 | Shumard Oak | $237 | 23 | ~10 studs | Darker oak, big canopy |
| 10 | Pine (large) | $320 | 25 | ~15 studs | Large conifer, dark green |
| 11 | Amur Cork | $370 | 49 | ~9 studs | Corky brown bark, sparse leaves |
| 12 | Osakazuki | $429 | 65 | ~9 studs | Red/orange maple-like leaves |
| 13 | Hardwood | $440 | 68 | ~12 studs | Thick dark trunk, dense canopy |
| 14 | Jacaranda | $578 | 42 | ~10 studs | Purple flowers |
| 15 | Redwood | $1,500 | 150 | ~20 studs | Giant reddish trunk, huge canopy |
| 16 | Golden | $1,999 | 240 | ~10 studs | Gold trunk and gold leaves |
| 17 | Overwood | $3,300 | 455 | ~18 studs | Huge dark endgame tree |

\* Prices and hit counts are **Lumber INC placeholders for tuning, not
final**. Do not put values/prices in modeling prompts — those come later.

**ekplayer's favourite tree: Birch.**

### Variants — 6 per type

**Standard, Small, Tall, Curved** (leaning/bent trunk), **Wide** (broad
canopy — the slightly-wider version; bases keep their current width),
**Sparse** (thin canopy). **Twin is REMOVED from all trees** — no Twin
variant for any tree. Dead Snag adapts to 7 variants instead: Standard,
Short, Tall, Leaning, Broken Top, Forked, Burnt — with a colour split:
Standard, Tall, Forked are all brown; Short, Leaning, Broken Top are all
gray; Burnt is charred dark (no mixed brown+gray patches on one trunk).

Plus, per type:

- **Winter version** — a snowy version of the type's Standard shape (snow
  on the canopy tiers), one per type, not per shape-variant. All 17 exist.
- **Felled version** — the whole tree lying down, trunk + canopy
  horizontal, following the type's Standard shape, with ~9–10 loose
  leaves scattered on the ground, canopy resting naturally with no
  clipping. All 17 exist.
- **Felled-leaves batch** — one standalone prop per tree type, ~20 loose
  leaves lying on the ground, walk-through and uninteractable (no
  collision). All 17 exist.

### Chop flow (Studio-phase system)

Saw the standing tree (health bar) → it falls → splits into **3–4
straight uniform logs** (flat cut ends with wood rings) + **2–4 branch
pieces max** (debris only — cannot be picked up, stay on the ground).
Fallen logs can be sawn further (red cut line). Only straight logs are
hauled, and they must fit the truck bed. Felled logs roll with collision
physics. **Tree respawn: ~2 minutes** (tunable in Config) — each respawn
picks a **random variant** of that spot's tree type, growing in (scale-up
or fade-in, not a pop-in). Rocks are permanent and never move or respawn.

### Seasons (Studio-phase system)

Trees change with the real-world seasons — winter shows the snowy Winter
versions, spring = fresh light green, summer = lush green, fall =
orange/red/yellow. Date-based seasonal swapping is wired up in the Studio
phase; the map is built to look right in winter too.

### Planned event variants (not built yet)

- **Lightning Struck (storm event):** any tree can be struck during a
  storm — charred blackened look with a slight glow, worth ~1.5x its
  normal price, same hits.
- **Halloween event trees:** Ghost Tree ($420, 30 hits — pale glowing
  white, see-through leaves), Bonewood ($340, 87 hits — bare white
  branches, no leaves), Veinwood ($720, 205 hits — dark trunk with
  glowing red veins).

Wood stages: Tree Stump, Raw Unbarked Log, Debarked Log, Rough Cant, Cut
Planks, Sanded Planks, Finished Lumber Pallet (wrapped/strapped).

## 5. Map — two islands, 7 biomes

**TWO ISLANDS.** The spawn island holds the dock + cargo ship and the
dealership. A big long bridge connects it to a second island holding ALL
the trees in different biomes, with dirt paths, paved paths, and roads
connecting everything, plus tunnels and bridges on that island too.

| Biome | Trees | Notes |
|---|---|---|
| Needlewood Forest | Pine small, Pine medium, Pine large | Conifer forest |
| Acorn Woods | Oak, Shumard Oak | Meadow past the bridge |
| Silverwood | Birch, Ash | — |
| Misty Highlands | Cedar, Redwood | High ground |
| Blossom Grove | Sakura, Osakazuki, Jacaranda | Flowering trees |
| Ironwood Forest | Hardwood, Amur Cork | — |
| Eldwood | Golden, Overwood, Dead Snag | Endgame / rare trees |

Biome names are deliberately slightly different from the tree names in
that biome. Max 7 biomes right now. A future third island (volcano/desert
biome) is planned but not started.

**Map contents:**

- **Spawn island:** harbor/dock + cargo ship, dealership (vehicle shop,
  showroom + open lot), leaderboard + donation boards with the money
  podium, spawn area.
- **Tree island:** the 7 biomes, dirt/paved paths, roads with markings,
  tunnels, bridges, waterfalls with moving water (model as geometry with
  a water material now; flow animation is Studio-phase), a river/pond,
  rocks, bushes, spawn area, vehicle area, terrain with hills.
- **Buildings (map-phase Blender builds):** **Timberline Tools** (tool
  shop — wooden shop with NPC John counter and tool displays),
  **Dealership** (showroom + open lot, D-&-N style from
  `Assets/reference/vehicles/`), **Refinery / plankifier** (the building
  that turns logs into planks — big doors, chimney, saw-blade details,
  log pile).
- **Decor:** decorative bushes, rocks, street lamps/lights, placeable
  item lamps (a placeable lamp is also a buyable consumable — see §7).
- **Biome signposts:** tall wooden posts with directional planks, one per
  biome name + arrow, TimberWorks wooden style (reference:
  `Assets/reference/signs/biome-signpost-street-signs.png`).
- **Billboards:** advertising billboards around the map promoting
  gamepasses and shop items — changeable ad face (Studio swaps the ad).
- **Tree price board:** a BIG board on the route (bridge) to the tree
  island showing the current price of each tree type — same board style
  as the leaderboard board. Model is done (17 rows, "$000" placeholders);
  the hourly variable prices are a Studio system (see §7).
- **Rainbow Tree spawn areas:** 5 designated spawn areas anywhere on the
  map (see §7).

Map scale is the same size as the Lumber INC game map.

## 6. Sawmill & production

- **Sawmill line:** Debarker → Canter / Headrig → Resaw → Sander /
  Planer → Sorting & Palletizer. Each machine has tiers 1–3.
- **Pallet:** the sawmill's finished product — a low-poly wooden pallet
  (slatted base) with a neat stack of sawn planks on top, warm wood
  tones, optionally strapped. Model is done (2,214 tris).
- **Crate:** the shipping unit — a wooden crate loaded with stacked
  planks of the tree type. Model is done (3,170 tris).
- **Refiner → planks → crates → cargo ship:** logs put into the refiner
  become planks OF THAT TREE TYPE; planks load onto crates; forklifts
  (capacity 1–4 by model) move crates to the **drop zone on the cargo
  ship** — just drive the crate to the drop zone, no complex loading
  step, and it auto-places onto the best spot. No forklift loading
  animation.
- **Ship cycle:** you get paid every time a crate is loaded. Once the
  ship is FULL it leaves AUTOMATICALLY and everyone in the server gets a
  bonus (paycheck); a new empty one arrives shortly. A progress bar at
  the top of the screen shows how full the ship is. Payouts are shared
  equally across the server — but only players who actually contributed
  (broke down logs or transported logs to the sawmill) get paid; idle
  players get nothing.
- **Order Board & Truck Loading Dock:** visual parking stalls with glowing
  zone indicators; local pickups, delivery trucks, bulk freight.
- **Sawmill upgrades (approved):** faster machines, auto-sorter, more
  planks per log — server-wide, since the sawmill is shared.

## 7. Economy & systems (Studio phase)

All of these are Studio-phase systems (Claude-written) unless marked as a
done model. Full specs in `Studio/DESIGN_NOTES.md`.

- **Tree price board:** a leaderboard-style board showing the CURRENT
  price of each tree type. Prices change slightly every hour
  (server-side, same for all players in the server); sell payouts follow
  the board's current price. Base prices are the roster prices (§4).
- **Market events:** random price surges/crashes on the price board
  (e.g. Pine 2x for 1 hour, or Birch crashes to half price), announced
  to the server so players rush to chop/sell that type.
- **Prestige / rebirth — LOCKED:** rebirth 1 at $100k, 2 at $250k, 3 at
  $500k, 4 at $1M, 5 at $2.5M (max 5). Each rebirth resets cash, loses
  all vehicles, and adds +10% earnings, stacking to +50%.
- **Rainbow Tree — rare spawn:** changes colours, shines very bright,
  spawns with a **1/10000 chance** in one of **5 designated spawn
  areas** (only one at a time), gives the **MOST MONEY** in the game —
  **$500,000** (fixed payout, not on the price board; a simple car costs
  ~$7,000, so the Rainbow Tree is worth ~70 cars). Chopping it grants an
  achievement (proposed name "Chase the Rainbow"). Separate from the
  roster Golden tree, which stays as-is. Model is done (9,616 tris);
  spawn system + colour-cycle animation + achievement are Studio-phase.
- **Contracts — daily + weekly, MONEY + XP (not coins):** daily 3 per
  day (Easy/Medium/Hard, tasks rotate — e.g. Easy "Morning Shift" chop 5
  trees, $400 + 100 XP; Medium "Full Load" deliver 3 crates, $1,200 +
  250 XP; Hard "Big Timber" chop 1 Redwood, $2,500 + 500 XP); weekly 3
  per week ("Lumber Baron" earn $25,000 from selling, $8,000 + 2,000 XP;
  "Ship It" deliver 25 crates, $6,000 + 1,500 XP; "Master Logger" chop
  100 trees, $5,000 + 1,500 XP); rare bonus "Rainbow Hunter" chop the
  Rainbow Tree, $10,000 + 3,000 XP. All values proposed/tunable.
- **Storms:** sky turns dark, a hurricane/tornado sweeps through a random
  area and knocks over trees there — free logs to grab. You see a
  SPINNING tornado funnel with leaves swirling inside it; the leaves
  match the real-life season (green spring/summer, orange autumn, white
  winter). Warning first (sky darkens, wind picks up, leaves sway
  harder). Players are not damaged — the storm only knocks over trees.
  Wind sway is always on (gentle, stronger before a storm).
- **Seasons:** the map changes with the seasons; winter makes some trees
  worth more.
- **Day/night cycle:** lighting changes through the day; at night the
  street lamps and vehicle lights matter.
- **Daily login streak:** cash + XP, reward grows with the streak;
  missing a day resets it.
- **Truck customization:** paint, wheels, decals, bought with in-game
  money.
- **Photo / drone camera:** in-game free-fly camera with screenshot
  capture.
- **Minimap:** shows biome names; **fog of war** — an area is greyed out
  until the player drives/walks there, then it unlocks per-biome with a
  reveal animation. Spawn island is unlocked from the start.
- **Hidden treasure chests, co-op logging crews, NPC quests from John**
  (at Timberline Tools, beyond contracts), **daily spin wheel** — all
  approved, Studio-phase.
- **One-time-use items (in-game currency ONLY, never Robux):** dynamite
  (place at a tree's base or a rock — explodes and fells/clears it, one
  stick = one use, proposed $500) and placeable lamps (buy, place
  anywhere to light your work area, stays there, proposed $250). Sold at
  Timberline Tools.
- **In-game currency packs (Robux → cash):** proposed 10,000 cash / 99
  Robux, 50,000 / 399, 150,000 / 999. Tunable.
- **Roblox Premium member benefits:** 5 free dynamite per month
  (confirmed), plus proposed extras (monthly cash stipend ~$2,000,
  exclusive Premium-only truck paint/decal).
- **Asset packs (3, each in BOTH forms — Roblox Creator Marketplace
  model pack AND downloadable zip of .blend/.fbx files), built once the
  assets are done:** asset pack (all non-vehicle assets — no vehicles),
  vehicle pack (all vehicles), tool pack (all tools).

**Rejected — do not build:** furniture crafting, player trading + auction
house, fishing, truck races, weekly photo contest, pet dog, emotes,
dynamite run-away animation, loading-logs-into-truck animation, forklift
crate-loading animation. (Not picked yet, may come later: server-wide
Rainbow Tree alert + light beacon, hire workers/NPC lumberjacks, build
your own lumberyard HQ, weekend chop-a-thon, tree planting, mystery
crate from the ship.)

## 8. Tools & vehicles

Tools and vehicles are built AFTER the map, BEFORE the Studio phase.
Modeling only throughout — functionality is wired up in the Studio phase.

### Tool progression

Start with a low-level axe (**Twig Axe**) and a low-level saw (**Scrap
Saw**) — only good enough for low-level small trees. Better equipment
unlocks better trees; tool tiers gate by tree tier (the roster hit counts
encode difficulty). **Axe = chop the tree down. Saw = cut the felled
tree/logs further down.** The two tools have distinct jobs; the saw never
fells a standing tree.

ekplayer's own old Wooden Axe is in the Studio place as **'Test Axe'** (a
Model, not a Tool yet) — converting it into the Twig Axe Tool is
Studio-phase work for Claude.

Other tools (planned): Heavy Splitting Maul, Hand Saw, Chainsaw (fast
felling & bucking, fuel/upgradeable blade), Cant Hook / Peavey (rolling
and nudging loose logs), dynamite. Vehicle-mounted tools are late-game
unlocks: Tree harvester (vehicle-mounted saw/axe) and Crane truck (lifts
trees/logs onto trucks).

### Vehicle look

Rugged off-roaders: bull bars, roof racks with light bars, snorkels, big
knobbly off-road tires, roof tents/awnings, chunky and capable, in the
slightly low-poly style. The reference is mainly for the **suspension +
undercarriage** detail
(`Assets/reference/vehicles/offroad-suspension-reference.png`): working
arms, shocks, coil springs, differential, tow hooks.

- **Detailed interiors for EVERY vehicle** — seats, dashboard, steering
  wheel, pedals, door panels.
- **Vehicle realism:** the steering wheel actually turns, the wheels
  rotate and steer, working suspension on every vehicle.
- All vehicles export moving parts as separate child meshes with exact
  hinge pivots and hollow interiors: doors, hood, tailgate, steering
  wheel, wheels (FL/FR/RL/RR), crane boom segments, grapple claw,
  forklift mast + sliding fork carriage, skidder articulation pivot.
- Planned vehicles include: starter pickup, flatbed log truck (with log
  harnesses/straps + hydraulic crane boom), yard forklift, grapple
  skidder, mobile log crane, ATV, log trailer, helicopters. Gamepass
  ideas: Golden Axe, 2x Cash, VIP Flatbed.

### Truck weight limits (starting numbers, to tune after play-testing)

Logs weigh by tree type (per log piece, proposed): Pine small 40, Dead
Snag 50, Oak 60, Birch 70, Pine medium 80, Shumard Oak 90, Cedar 100,
Sakura 110, Pine large 120, Ash 130, Amur Cork 140, Osakazuki 160,
Hardwood 170, Jacaranda 200, Redwood 300, Golden 350, Overwood 500.
A felled tree splits into 3–4 pieces, so a whole tree is 3–4x its piece
weight.

Truck capacity (MaxLoad, proposed): starter pickup **300**, mid pickups
**500**, flatbeds **900**, big haulers **1200**; a log trailer adds **+400**.
Rules: can't load a log if it would push the total over MaxLoad (the drag
drops it, prompt says "Truck full"); top speed scales down with load (a
full load ≈ **60% top speed**); the driving UI shows weight used/max
(e.g. "140/300").

### Log handling (Studio phase)

Click + hold a log, drag with the mouse, drop in the truck; logs roll in
the bed. Upgraded trucks auto-harness while driving (locked) and release
when stopped (logs roll again). **Saw cutting system:** the player gets
locked onto the tree, the saw goes back and forth (handsaws) or the blade
spins (circular saw / chainsaw); HOLD left click to cut, release PAUSES,
cancel with a keyboard key (PC) or a button (mobile).

## 9. Code authorship — read this before writing any code

**ALL final Studio code is written by Claude — NOT by Baxter.**
Baxter's draft scripts were deleted Dec 22, 2026, and his prototype
animations and UI were scrapped Dec 23, 2026 ("for now scrap the
animations, claude will make them not you" / "same as the UI"). Claude
makes ALL animations and ALL UI in the Studio phase. Baxter does models,
renders, and design notes only. Do not re-create Baxter prototype code.

## 10. Leaderboards & boards

**Three leaderboards:** Hours Played, Money (current cash — richest
player), Trees Chopped. **Plus a donation board:** Most Donated, same
board style, in the spawn area. The leaderboard server tracks a fourth
stat, Donations, alongside the other three.

- **The podium is MONEY ONLY.** Three pedestals next to the board (1st
  tallest centre in gold, 2nd and 3rd shorter in silver and bronze) with
  the top-3 richest players' avatars on them. No podium for Hours Played,
  Trees Chopped, or Most Donated.
- **Board design (current, Dec 24 ~9:20pm — ekplayer's exact reference, "make the leaderboard look like this Exactly this make no mistakes no differences"):** a wooden sign board — two thick log posts with rope coils top and bottom and silver bolts, a top log beam, a rounded wooden header plaque with a trophy icon + "Leaderboard" title + All Time / This Week / This Month pill tabs, a cream panel with top-10 rows (#, avatar, player name, Total Value; row 1 gold-highlighted with a crown), a bottom log beam, grey stones + grass tufts at the post bases. **NO X brace — the X-brace design (thumbnail look + Dec 24 wrap revision) is dead.** Reference: `Assets/reference/leaderboard/leaderboard-exact-reference.png`. The render must be verified against that image BEFORE committing; if it doesn't match exactly, re-run it. The podium is approved as-is and was not touched. Full spec: `Studio/LeaderboardBoard_SPEC.md`. (Earlier revisions — rev #1 log beams, rev #2 reference copies, rev #3 narrower/rounder, thumbnail X-brace — are superseded; do not rebuild them. And do NOT copy Lumber INC's in-game dark boards — ekplayer rejected that look.)
- The leaderboard board is rebuilt to the new exact reference (Dec 24 ~9:47pm: 8.26 wide × 6.36 tall × 1.15 deep studs, 14,545 tris across 8 meshes, largest the rope at 8,408); the donation board is rebuilt to the same look (14,494 tris). The old X-brace numbers (board ~7.09 studs, 18,869 tris; donation board 18,947 tris) are dead. The podium is 11.10 studs, 4,012 tris. The leaderboard UI
  itself lives in the Studio phase as a SurfaceGui on the board's front
  face (top-10 rows per category, four tabs, gold/silver/bronze for ranks
  1–3, the local player's own rank pinned at the bottom even outside the
  top 10, auto-refresh while open).
- Data: one OrderedDataStore per stat + one regular DataStore per
  player's totals; write ordered stores every 5 minutes and on player
  leave — never on every change; pcall-guard every DataStore call.

## 11. Studio phase — what Claude builds (after models are done)

The Studio place is **"Lumber Game"** (Team Create), saved, never
published. ekplayer play-tested it himself Dec 23, 2026 — the Home Page
UI showed up in-game. Studio access goes through Claude's MCP or the
direct gateway on the laptop (does not survive reboot/logout). Studio UIA
does not work for Studio specifically.

**Scripts to write (all fresh, from `Studio/DESIGN_NOTES.md`):** Config
(GameName "TimberWorks", palette, text sizes — one source of truth),
LoadingScreen, HUD, leaderboard server + client, chop system, saw
system, tree respawn, sawmill machines, selling/pallets, crate + ship
cycle, price board, contracts, market events, storms, seasons, day/night,
login streak, customization, photo/drone camera, minimap, log drag +
harness, truck weight limits, player animations, cross-platform support
(VR, PC, Mobile, PlayStation/Xbox).

**UI direction (approved, must match exactly):** every UI in the game
uses the same look as ekplayer's two approved screenshots
(`Assets/reference/ui/home-ui-approved-light.png` and
`home-ui-approved-dark.png`) — big rounded cards, soft light/dark themes,
blue accent #3B82F6, clean geometric sans. Settings has a Dark/Light mode
toggle that switches ALL UIs at once (default: Dark). **The Close button
is RED.** Single source of truth: the `UITheme` ModuleScript holds the
Light/Dark colour tables + a Changed event; UI scripts must NOT hard-code
colours. The approved screenshots go to Claude with the Studio work.

**Known outstanding bug:** the repo's `Studio/UITheme.luau` still has a
BindableEvent bug — `UITheme.Changed` is a BindableEvent, but HomeUI,
PlayerHUD, and DrivingUI call `UITheme.Changed:Connect(...)`. The
in-Studio copy was fixed Dec 23, 2026 (keep the BindableEvent internal,
expose its `.Event` as Changed); the fixed copy must be pushed to the
repo. Do not re-run the old UI patch — verify the fix is in the repo
instead.

**Technical notes (from the original design):**

- Doors, hoods, tailgates: `Motor6D` or welded `Part` pivots inside the
  vehicle `Model`; trigger with a `ProximityPrompt`; tween `C0`/`C1`
  CFrame around the Blender-placed hinge origin. Set `CanCollide = false`
  on doors while animating so players don't get clipped or flung.
- Sawmill pipeline: each machine checks its input zone/conveyor for a
  valid wood stage (`RawLog`, `DebarkedLog`, `Cant`, …), waits
  `MachineSpeed` seconds (scalable by upgrades/worker level), then tweens
  or spawns the next stage on the output conveyor. Use
  `CollectionService` tags (e.g. `Tree`, `Log`, `SellablePallet`,
  `DoorHinge`) to keep scripts decoupled.
- Data persistence: save a single versioned player table — `Cash`,
  `MillTier`, `UnlockedBiomes`, `MachineLevels` (Debarker, Canter,
  Resaw, Sander, Forklift), `OwnedTools`, `OwnedVehicles`.
- **Cross-platform:** VR, PC, Mobile, PlayStation/Xbox, with the right
  controls on each.
- **Player animations (Claude, Studio phase):** walking, entering a car,
  pulling out the axe/saw, putting the axe/saw back ONTO THE PLAYER'S
  BELT when put away, axe swing, sawing a felled log, pick up/lift,
  drag/carry, push/roll, driving (hands on wheel), exit vehicle, sawmill
  feed, swimming, sitting/resting, sprint + jump, celebration.

## 12. Names — all TimberWorks originals

Every name must be different enough from Lumber INC that we can't get
copyright struck — **no direct copies and no thin synonym swaps.** Check
any new name against the Lumber INC catalog in
`reference/vehicles-tools.md` first. Renames already made:

- Tool shop: HollowTree → **Timberline Tools**
- Old Saw → Worn Saw → **Scrap Saw**; Circular Saw → Roundblade Saw →
  **Ripsaw**; Polar Axe → Arctic Axe → **Frostbite Axe**
- Longbed Pickup → **Ranch Pickup**; Crusher → **Timber Dozer**;
  Snow Beast → **Yeti Hauler**; Timber Wolf → **Pup Pickup**;
  Mauler → **Mammoth Hauler**; Mint Axe → **Glacier Axe**
- "Pallet Factory" task chain → sawmill task chain
- "Skidder / loader" is one machine, renamed **Skidder Loader**

Every vehicle gets its own sheet row — no grouping two vehicles on one
row. The tool shop, dealership, and refinery are TimberWorks names;
gamepass/store pack names must be TimberWorks originals too (never copy
Lumber INC's pack names).

## 13. Repository layout

```
TimberWorks/
├── README.md                     — this file
├── Assets/
│   ├── Trees/<Type>/             — one folder per tree type: base model,
│   │                               variants, Winter version, Felled
│   │                               version, felled-leaves batch,
│   │                               previews/ (one render per model),
│   │                               palette.png
│   │                               (e.g. PineSmall/, Oak/, Birch/,
│   │                               DeadSnag/, … RainbowTree/)
│   ├── Trees/palette.png         — shared 32-colour palette (top level)
│   ├── Props/<Model>/            — non-tree models: Pallet, Crate,
│   │                               BiomeSignpost, Billboard,
│   │                               TreePriceBoard, StreetLamp,
│   │                               PlaceableLamp, LeaderboardBoard,
│   │                               DonationBoard, Podium, buildings…
│   └── reference/                — style + design references:
│                                   tree-ingame.png (main style ref),
│                                   trunk-detail.png, chop-flow images,
│                                   vehicles/, tools/, signs/,
│                                   leaderboard/, map/, ui/,
│                                   vehicles-tools.md (Lumber INC
│                                   name catalog)
└── Studio/
    ├── DESIGN_NOTES.md           — all Studio-phase system specs
    ├── LeaderboardBoard_SPEC.md  — board + podium spec + revision history
    └── *.luau                    — prototype UI scripts (Baxter, scrapped
                                    — Claude remakes them in the Studio
                                    phase; see §9)
```

## 14. How to work on this repo

**For a fresh Claude session, in order:**

1. Read this README, then the progress sheet, then the repo's recent
   commits. Check `Assets/Trees/` and `Assets/Props/` for what already
   exists — never redo a finished model.
2. Work one model (or one small batch) at a time. Modeling prompts are
   just **"create the model"** + the model spec — nothing else yet. No
   code, no values/prices, no Studio work in modeling prompts.
3. Build in Blender, check the tri count, render a preview, and **compare
   the render against the reference screenshots before committing**.
4. Commit only when a good amount of work is done — not after every
   small change. Commit via Claude; **push via GitHub Desktop GUI**
   (Claude's own git push fails on credentials). Push everything once
   the run's work is done — nothing left uncommitted on the laptop when
   a run ends.
5. **Update the progress sheet in parallel while Claude builds** — the
   sheet lives on Baxter's side, not the laptop, so sheet work never
   waits for the modeling run. Mark rows In progress when work starts,
   Done (with date, file link, preview link, tri count) when a model
   lands. The sheet's design is locked — only update row values.
6. Report back when the run ends or is blocked. Follow-ups are additions,
   not a signal to wrap up — keep going until the queue is done or
   accounts hit limits.

**Work rules:**

- Work device is the laptop (Ekplayer-Laptop); the main PC (Upper_Pc)
  is the fallback. Work may run day and night. Keep the Muse app
  minimized on the laptop during runs (a minimized Muse app is not
  re-raised by incoming chat messages — that is what lets a worker bring
  Claude forward).
- Logins: only the seven authorized accounts (EkplayerClaude,
  EkplayerMuse, EkplayerClaude2, Ekplayer claude 3, Ekplayer claude 4,
  ekplayer 100, BaxterDaBot). **Never use ekplayer's personal email for
  anything. Never type a password** — if an account hits a passkey /
  reCAPTCHA / password challenge, skip that account and move on; account
  switches use the Chrome Google chooser, which is observable and
  clickable — try the click first, never declare it impossible.
- The six free Claude accounts are used to split tasks or dodge limits;
  keep working across accounts as each hits its free limit. **Claude Pro
  is LIVE on ekplayer's personal account / main PC (since Dec 25, 2026)** —
  Baxter writes the prompts, he pastes them in himself and sends back
  everything Claude gives him. Baxter does NOT drive the Pro account
  directly. Pro does the map, buildings, tools/vehicles and code; the
  free accounts do the rest of the models (and sound design). Keep it
  free — no Claude Pro on the free accounts.
- No other software installs without asking — except Claude, Blender, or
  Spline connectors, which are fine without asking. If ekplayer doesn't
  respond within 2 hours, stop work.
- **Never declare a step impossible without trying it first** — try the
  click, try the other route, and report the exact refusal only if it
  really fails.
- Reports go out at 12pm and 9pm PT daily.

## 15. Roadmap

- [x] **Trees (done Dec 24, 2026):** all 17 types — base + 6 variants +
  Winter + Felled + felled-leaves batches (157/157).
- [x] **Leaderboards/boards (done Dec 24, 2026):** leaderboard board rebuilt to the new exact-reference design — wooden sign board, log posts + rope coils, trophy header plaque, cream top-10 panel; X-brace design dead; podium approved. Donation board done too.
- [x] **Map props batch 1 (done Dec 24, 2026):** Pallet, Crate, Biome
  Signpost, Billboard, Tree Price Board, Rainbow Tree; both lamps.
- [x] **Buildings (done Dec 26, 2026):** Dealership, Timberline Tools, Refinery + Drawbar Trailers + Whetstone shack.
- [x] **Tools (done Dec 26, 2026):** all 15 — Twig/Ironwood/Heavy/Frostbite/Arctic axes, Scrap Saw, Ripsaw, Timber Chainsaw, Dynamite + 6 wave-3 saws Pro added (Emberjaw, Grovekeeper, Stormtooth, Kerf Runner, Limb Shuttle, High Reach).
- [ ] **Vehicles:** wave 1 done Dec 26, 2026 (Pup, Ranch, Flatbed Runner, Big Hauler, Mammoth Hauler + 6 trailer variants); waves 2–4 remain — pickups, flatbed + crane, forklift, skidder, crane truck, tree harvester, ATV, trailers, gamepass items, detailed interiors.
- [ ] **Islands/terrain:** spawn island, tree island, long bridge, terrain,
  roads, tunnels, waterfalls/rivers, spawn area, vehicle area. Prompt written — Pro builds the map next.
- [ ] **Studio phase (Claude only):** Config, chop/saw systems, sawmill,
  selling, ship cycle, price board, leaderboards, Home Page UI, respawn,
  seasons, contracts, and every system in §7 and §11. Sound design is the free accounts' job, not Pro's.
- [ ] **Launch:** game icon + thumbnails (Blender renders), play-testing,
  tuning, publish.

---

*Last updated Dec 26, 2026. Status numbers are a snapshot — the
[progress sheet](https://docs.google.com/spreadsheets/d/1zfxownzgDeIkkztmsnqzKwDPSC8aGUYaX0APtB4FTi4/edit)
is the live source.*

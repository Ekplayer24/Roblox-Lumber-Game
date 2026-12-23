# TimberWorks — Studio scripts: DESIGN NOTES for Claude

These are REQUIREMENTS only — no code lives here. Claude (on the laptop, via
Claude Desktop + Studio MCP) writes all the Studio scripts fresh from these
notes. Baxter's earlier draft scripts were deleted Dec 22, 2026 ~2:24pm per
ekplayer: "all this code i want to be written by claude not you."

## Game

- Name: **TimberWorks**. Palette: deep forest green #1B4332, cream #FAF8F1,
  gold accent #E8A33D, warm wood brown. Tagline: "Chop. Haul. Mill. Sell."
- Loop: chop trees → haul straight logs → sawmill line (Debarker → Canter →
  Resaw → Sander → Palletizer) → logs become planks of that tree type →
  planks loaded onto crates → forklifts move the crates to the cargo ship →
  sell → unlock machines, workers, biomes, vehicles.
- Chop flow: chop the standing tree with the AXE (health bar, e.g. "Oak 9/15") → tree falls →
  splits into straight uniform logs (flat cut ends, wood rings) + a few branch
  pieces (2–4 max, debris only, NOT pickupable) → fallen logs can be sawn
  further with the SAW (red cut line) → drag the straight log into the truck bed (F Load
  log, E/Q rotate). Logs must fit the truck bed.
- **Broken cut ends (ekplayer, Dec 23 ~12:00pm): the felled trunk's base end looks broken/jagged like the top end — not a flat cut face.** The straight logs the tree splits into keep flat sawn ends with wood rings (those are sawn, not broken). **No stump (ekplayer, Dec 23 ~12:01pm): when a tree is cut down, NOTHING stays behind — no stump, the tree just disappears once felled.**
- Breakpoints: subtle steps where the trunk gets slightly thinner at each
  log-split height — NO notch, NO ring, NO groove. On the standing tree they
  stay subtle; once the tree is felled and the log is the only thing left, the
  breakpoints REVEAL themselves at the split points when the player saws the
  log (cut markers showing where to cut).
- **Cargo ship, NOT a train (ekplayer, Dec 22 ~2:23pm):** in the sawmill
  task chain, crates go onto a CARGO SHIP, loaded with a FORKLIFT — not onto a
  train. The map gets a harbor/dock with a cargo ship instead of a train
  station. Forklifts carry crates/packages (capacity 1–4 by model).

## Scripts to write (all fresh, in the Studio place via MCP)

1. **Config** (ModuleScript, ReplicatedStorage): GameName "TimberWorks",
   palette, text sizes. Every script reads from here — one source of truth.
2. **LoadingScreen** (LocalScript, StarterGui): full-screen, big title from
   Config, tagline, gold progress bar (preload with a timer fallback so it
   can never hang — 3s min / 12s max), rotating real game tips, fades out.
3. **HUD** (LocalScript, StarterGui): top bar with cash (gold,
   comma-formatted), logs carried, truck Volume; tree health bar while sawing
   (name + "9/15"-style counter); context prompt bar (F Load log, E/Q
   Rotate). Built entirely in code. HUD layout reference:
   `Assets/reference/map/map-tunnel-drive.png` and
   `map-tunnel-exit-forest.png` — top bar (cash, in-game time, weather,
   cargo-ship progress), bottom-center vehicle controls (L lights, G
   doors, Shift boost, H honk, V, R) + speed + Volume + BOOST bar,
   minimap bottom-right with X/Y coordinates.
4. **Leaderboard server** (Script, ServerScriptService): tracks four stats —
   Hours Played (ticks up once a minute), Money (current cash, richest
   player; make flipping to lifetime total earned a one-line change),
   Trees Chopped (counted when the chop system fires), **Donations (total
   donated per player — "Most Donated", ekplayer Dec 23 ~12:26pm)**. Persist with
   DataStoreService (one OrderedDataStore per stat + one regular DataStore
   for each player's totals). Write the ordered stores every 5 minutes and
   on player leave — never on every change. pcall-guard every DataStore call;
   safe in Studio edit mode.
5. **Leaderboard client** (LocalScript, StarterGui): top-10 rows per category,
   four tabs (Hours Played / Money / Trees Chopped / **Most Donated**), gold/silver/bronze for
   ranks 1–3, the local player's own rank pinned at the bottom even outside
   the top 10, toggle button to open/close, auto-refresh while open.

## Hooks between systems (names to use)

- Cash: read `player.leaderstats.Cash` (IntValue); lifetime total would be a
  `TotalEarned` value kept by the cash system.
- Chop: BindableEvent `TreeChopped` in ServerStorage — the chop system fires
  `TreeChopped:Fire(choppingPlayer)` each time a tree is cut down.
- Client ↔ server: RemoteFunction `GetLeaderboard` in
  `ReplicatedStorage > LeaderboardRemotes` — client calls
  `InvokeServer("HoursPlayed" | "Money" | "TreesChopped")`, gets top 10 plus
  the caller's own rank and value.

## Physical board model (NOT code — Blender, by the modeling run)

Wooden leaderboard board for the spawn area — spec in
`LeaderboardBoard_SPEC.md` in this folder: two posts + big flat panel +
small slanted roof, wood brown with forest-green trim, ~8 studs wide x ~6
tall, flat front face for the SurfaceGui leaderboard. **Podium next to the
board (ekplayer, Dec 23 ~12:25pm) — MONEY ONLY (Dec 23 ~12:26pm): three
pedestals (1st tallest centre, 2nd and 3rd shorter) with the top 3 richest
players' avatars on them. No podium for the other leaderboards. See the spec.**

## Donation board (ekplayer, Dec 23 ~12:26pm — modeling + Studio phase)

A second board in the spawn area showing the **Most Donated** players.
Same board style as the leaderboard (wooden board, log beams, flat face
for the SurfaceGui, slightly low-poly) — sheet Map row 236. The donation
system itself (how players donate — gamepass/product) is a Studio-phase
system to design when Studio starts; the board reads the Donations stat
from the leaderboard server (fourth category).

## Home Page UI (Studio phase — reference in `Assets/reference/ui/`, catalog in `home-ui.md`)

The in-game Home Page menu, same layout as Lumber INC's screenshots:
left sidebar nav (Store, Contracts, Skills, Badges, Settings, Reports),
header "Home Page — Home, sweet home :)", Redeem Code button top-right,
balance display, Close button bottom.

- **Store:** GAME STORE / UGC tabs, PERSONAL / GIFTS tabs. BOOSTS row
  (30 / 60 / 180 Minutes XP Boost, Robux prices). GamePass cards below
  (e.g. Polar Pack / Russian Trucks Pack in the reference — TimberWorks
  gets its OWN pack names, never copy those).
- **Contracts:** three difficulty cards — Easy / Medium / Hard — each with
  a task, a progress bar (0/3 etc.), a coin reward, and a COLLECT!
  button (greyed until done). RESET CHALLENGES button + "New Challenges
  in" countdown timer. **ADAPT: the Medium contract in the reference
  says "Deliver 8 pallets to the train" — TimberWorks delivers to the
  CARGO SHIP, not a train.**
- **Skills:** leveled by doing related actions (Cutting, Sawing, Haulers,
  Scouts, Dispatchers — XP bars per skill). Each level gives a perk
  (one-time cash, then % boosts, e.g. +5% Axe Damage).
- **Badges:** circular icon + name + one-line description (e.g. Beta
  Tester, Thunderstruck, Golden Day in the reference — TimberWorks writes
  its own badge names/text).
- **Settings:** toggles and dropdowns — Show Nametag (ON/OFF), Nametag
  select, Truck Doors ("Doors are locked at spawn"), Wood Access ("Who
  can move your wood" — Everyone / friends / etc.).

## Tree price board (ekplayer, Dec 22 ~9:28pm — Studio phase)

A leaderboard-style board showing the CURRENT PRICE of each tree type.
Prices are VARIABLE — they change slightly every hour (server-side, same
for all players in the server). Base prices are the tree roster prices
(Pine small $120 … Overwood $3,300 — Lumber INC placeholders, tuned
later); each hour the server nudges every price a small amount up or
down. Display: tree name + current price per type (an up/down arrow vs
the previous hour is a nice touch). **LOCATION (ekplayer, Dec 23 ~12:33pm):
a BIG board ON THE ROUTE TO THE ISLAND WITH THE TREES (on/near the bridge
to the tree island) — so players see today's prices on their way to chop.**
Physical board model (sheet Map row 239, map-phase build, same board
style as the leaderboard board) plus the same data available in the Home
Page UI. The chop/sell system prices logs from this board, so a tree's
payout follows its current price.

## Tree respawn (ekplayer, Dec 23 ~1:24am — Studio phase)

Chopped trees come back. Each tree spot on the map remembers its tree
type; when a tree is cut down, a timer starts, and after a set time
(about 2 minutes — make it a tunable value in Config) a new tree
grows back in the same spot. The respawned tree is a RANDOM VARIANT of
that spot's tree type — e.g. a chopped Pine small might come back as
Small, Tall, Curved, Wide or Sparse, picked at random each time.
The respawn should look like growth, not a pop-in (scale up from the
ground over a second or two, or fade in). The tree's health, price and
log count follow whatever variant spawned. Respawn timers keep running
while players are in the server; a tree chopped right before the last
player leaves does not need to be handled specially.

## Tool progression — axe fells, saw cuts further (ekplayer, Dec 23 ~12:14pm — Studio phase)

- At the START of the game the player has a low-level axe (Twig Axe) and a
  low-level saw (Worn Saw). With those, they can only break down low-level
  SMALL trees (e.g. Pine small) — the weakest trees on the roster.
- Better equipment unlocks better trees: as the player buys/crafts higher-tier
  axes and saws, they can fell and cut tougher, higher-value trees. The tree
  roster's hit counts already encode the difficulty (Pine small 8 hits …
  Overwood 455 hits) — tool tiers should gate by tree tier, so a low-level
  axe simply can't take down a high-tier tree (or does so very slowly).
- **Axe = chop the tree down. Saw = cut the felled tree / logs further down.**
  The two tools have distinct jobs; the saw never fells a standing tree.
- **Vehicle-mounted tools (ekplayer's "maybe"):** later vehicles could carry
  saws and axes to cut trees, and cranes to lift trees/logs onto trucks.
  Sheet rows added Dec 23: Tree harvester (vehicle-mounted saw/axe),
  Crane truck (lifts trees/logs onto trucks). The skidder/loader row covers
  the ground-hauling machine. These are late-game unlocks, not starter gear.

## Pallets — design (ekplayer, Dec 23 ~12:14pm — modeling + Studio phase)

- The pallet is the sawmill's finished product: what comes out of the
  Palletizer at the end of the sawmill line (Debarker → Canter → Resaw →
  Sander → Palletizer), and what gets sold / shipped on the cargo ship.
- **Look:** a low-poly wooden pallet — a slatted pallet base (top deck
  boards, blocks, bottom boards) with a neat stack of sawn planks/boards
  on top, in the warm wood tones of the processed timber. Keep the stack
  tidy and uniform, like a real lumber pallet. Optionally a strap or two
  around the stack (like the log straps on the truck bed).
- One pallet model (sheet Map row 233); the Studio side stacks/carries it
  with the forklift (capacity 1–4 by model) and loads it onto the cargo
  ship. The selling system lives in the Studio "Selling / pallets" row.
- Optimization rules apply: low tri count (a few hundred to ~2.5k), one
  material, shared palette.

## Refiner → planks → crates → cargo ship (ekplayer, Dec 23 ~12:15pm — Studio phase)

- Logs put into the refiner/building (the sawmill) get turned into PLANKS
  OF THAT TYPE OF TREE — Pine logs become Pine planks, Oak logs become
  Oak planks, and so on. The plank colour/type follows the input tree.
- The planks are then loaded onto CRATES.
- FORKLIFTS move those crates over to the CARGO SHIP — you just move the
  crate to the DROP ZONE on the cargo ship (ekplayer, Dec 23 ~12:15pm). No
  complex loading step: drive the crate to the drop zone and it's delivered.
- **Crate model (sheet Map row 234):** a wooden crate loaded with stacked
  planks of the tree type — the shipping unit the forklift carries to the
  ship. Same optimization rules as the pallet (low tris, one material,
  shared palette).
- The pallet (row 233) is the Palletizer's stacked-planks product; the crate
  is the unit that goes on the ship. The Studio phase wires the exact
  handoff between them.

## Minimap — biome names + fog of war (ekplayer, Dec 23 ~12:32pm — Studio phase)

- The in-game minimap / map screen shows the BIOME NAMES (Needlewood
  Forest, Acorn Woods, Silverwood, Misty Highlands, Blossom Grove,
  Ironwood Forest, Eldwood) on the map, like the Elden Ring
  map reference in `Assets/reference/map/minimap-fog-of-war-elden-ring.png`.
- **Fog of war:** an area of the map is BLACK AND WHITE / GREYED OUT until
  the player drives or walks over there. When they first visit an area it
  UNLOCKS WITH AN ANIMATION (the colour fades in / the grey lifts, like
  the area revealing itself). Unexplored areas stay greyed out.
- The reveal is per-BIOME, not per-pixel — crossing into a biome unlocks
  that biome on the map. The spawn island is unlocked from the start.
- **7 biomes max right now (ekplayer, Dec 23 ~12:32pm), multiple tree types
  per biome:** Needlewood Forest (Pine small/medium/large), Acorn Woods
  (Oak, Shumard Oak), Silverwood (Birch, Ash), Misty Highlands (Cedar,
  Redwood), Blossom Grove (Sakura, Osakazuki, Jacaranda), Ironwood Forest
  (Hardwood, Amur Cork), Eldwood (Golden, Overwood, Dead Snag).
- Reference: `Assets/reference/map/minimap-fog-of-war-elden-ring.png`.

## Rainbow Tree — rare spawn (ekplayer, Dec 23 ~12:37pm — modeling + Studio phase)

- A special rare RAINBOW TREE (ekplayer corrected Dec 23 ~12:37pm — "oh i
  meant a rainbow tree (it changes colors and shines very bright)"; NOT a
  golden tree). It is separate from the roster Golden tree, which stays
  as-is. It spawns with a **1/10000 chance** (ekplayer, Dec 23 ~12:42pm:
  "make it 1/10000" — raised from 1/1000), in one of **5 DESIGNATED
  SPAWN AREAS** anywhere on the map (the 5 areas are designated in the map
  phase; only one Rainbow Tree at a time).
- **Look:** it CHANGES COLOURS (cycles through rainbow colours) and SHINES
  VERY BRIGHT (glowing). The colour cycling is a Studio-phase animation;
  the model is built rainbow-coloured with bright/glowing materials.
- It gives the **MOST MONEY** in the game — **$500,000** (ekplayer, Dec 23
  ~12:42pm: "chopping rainbow should give 500k"). Economy anchor: a
  simple car in the game costs ~$7,000, so the Rainbow Tree is worth about
  70 cars. The payout is FIXED, not on the hourly variable price board.
- **ACHIEVEMENT:** chopping it down grants an achievement (proposed name:
  "Strike Gold" — rename to fit the rainbow tree, e.g. "Chase the
  Rainbow").
- Model: sheet Trees row 240, modeling build. Spawn system + colour-cycle
  animation + achievement are Studio-phase.

## Contracts — daily + weekly (ekplayer, Dec 23 ~12:39pm — Studio phase)

- Contracts give **MONEY + XP** (not coins like Lumber INC). Shown in the
  Home Page UI Contracts tab: three difficulty cards (Easy green / Medium
  yellow / Hard red), each with a progress bar + COLLECT! button (greyed
  until done), plus a reset button + "New Challenges in …" timer.
- **DAILY contracts (3 per day, refresh daily, tasks rotate from the
  pool):**
  - Easy — "Morning Shift": chop down 5 trees — $400 + 100 XP
  - Easy pool: sell 10 logs; chop 3 Pine trees
  - Medium — "Full Load": deliver 3 crates to the cargo ship — $1,200 +
    250 XP
  - Medium pool: chop 2 Cedar trees; earn $2,000 from selling
  - Hard — "Big Timber": chop down 1 Redwood tree — $2,500 + 500 XP
  - Hard pool: deliver 8 crates to the cargo ship; chop 1 Golden tree
- **WEEKLY contracts (3 per week, refresh weekly):**
  - "Lumber Baron": earn $25,000 from selling wood — $8,000 + 2,000 XP
  - "Ship It": deliver 25 crates to the cargo ship — $6,000 + 1,500 XP
  - "Master Logger": chop down 100 trees — $5,000 + 1,500 XP
- **Rare bonus contract (very hard, proposed):** "Rainbow Hunter": chop
  the Rainbow Tree — $10,000 + 3,000 XP.
- All reward values are proposed and tunable with the game's economy and
  the Skills XP system. Contract names and tasks are TimberWorks
  originals — not Lumber INC's (theirs: Nail Bundles to the pallet
  factory, pallets to the train, Amur Cork to the sawmill).

## Market events (ekplayer, Dec 23 ~12:45pm — Studio phase)

- RANDOM price events on the tree price board: a tree type's price
  SURGES or CRASHES for a while (e.g. Pine 2x for 1 hour, or Birch
  crashes to half price). Announced to the server (banner + price board
  highlight) so players rush to chop/sell that type. Stacks on top of the
  hourly variable pricing. Sheet Studio row 241.

## Storms — hurricane/tornado (ekplayer, Dec 23 ~12:45pm — Studio phase)

- A storm rolls in: THE SKY TURNS DARK, and a HURRICANE / TORNADO sweeps
  through a certain area and KNOCKS OVER A BUNCH OF TREES there. The
  knocked-over trees become felled trees on the ground — free logs for
  players to grab (same felled-log rules: straight logs haulable, branches
  debris). The storm area is random each time; players get a warning
  before it hits. Sheet Studio row 242.

## Seasons + day/night cycle (ekplayer, Dec 23 ~12:45pm — Studio phase)

- **Seasons:** the map changes with the seasons (Winter tree variants
  already exist per type; seasonal swapping is a Studio-phase system).
  Winter makes some trees worth more. Season length is tunable.
- **Day/night cycle:** the game runs a day/night cycle — lighting
  changes through the day, and at night the street lamps and vehicle
  lights matter (street lamps + placeable lamps are Map rows 212–213).
  Cycle length is tunable. Sheet Studio rows 243–244.

## Daily login streak (ekplayer, Dec 23 ~12:45pm — Studio phase)

- Log in each day for CASH + XP; the reward grows with the streak (day 1
  small, day 7 big). Missing a day resets the streak. Shown in the Home
  Page UI. Sheet Studio row 245.

## Truck customization + detailed interiors (ekplayer, Dec 23 ~12:45pm — modeling + Studio phase)

- **Customization:** paint, wheels and decals for trucks, bought with
  in-game money (Studio UI + applying to the vehicle). Sheet Studio row
  246.
- **DETAILED INTERIORS FOR EVERY VEHICLE:** every vehicle gets a detailed
  interior — seats, dashboard, steering wheel, pedals, door panels —
  built in Blender as part of the vehicle model (sheet Vehicles row 248).
  Interiors are visible from the driver's seat view.

## Photo / drone camera (ekplayer, Dec 23 ~12:45pm — Studio phase)

- An in-game camera (photo mode / drone camera) to take pictures of the
  map, your trucks and your trees — free-fly camera with screenshot
  capture. Sheet Studio row 247.

## One-time-use items + currency packs (ekplayer, Dec 23 ~12:47pm — Studio + modeling phase)

- **One-time-use items (consumables) are bought with IN-GAME CURRENCY
  ONLY — never Robux.** Sold at Timberline Tools (the tool shop). Each
  use consumes the item.
  - **Dynamite:** place it at a tree's base (or a rock) — it explodes and
    fells the tree instantly / clears the rock. One stick = one use.
    Proposed $500 per stick, tunable. Model: sheet Tools row 251.
  - **Placeable lamp:** buy it, place it anywhere to light your work
    area (great at night), and it stays there. Consumed from your
    inventory on placement. Proposed $250, tunable. Model: sheet Map row
    213 (already on the sheet).
  - More consumables can be added later; the rule stays: in-game currency
    only.
- **In-game currency packs (Robux → cash):** players can buy in-game
  cash with Robux in the Store (separate from consumables — the cash
  itself is the Robux purchase, the items are bought with that cash).
  Proposed packs (tunable): 10,000 cash / 99 Robux, 50,000 cash / 399
  Robux, 150,000 cash / 999 Robux. Sheet Studio row 250.
- Economy anchor: a simple car costs ~$7,000 in-game, the Rainbow Tree
  pays $500,000.

## Roblox Premium member benefits (ekplayer, Dec 23 ~12:48pm — Studio phase)

- **Roblox Premium members** (the Roblox subscription — ekplayer: "prime
  members or the roblox plus members or whatever") get their own monthly
  benefits in TimberWorks, on top of everything else:
  - **5 FREE DYNAMITE PER MONTH** (confirmed example) — granted monthly,
    use them or lose them at the month's reset.
  - Proposed extras (tunable): a monthly cash stipend (e.g. $2,000) and
    an exclusive Premium-only truck paint/decal.
- Checked via Roblox Premium membership (MarketplaceService). Sheet
  Studio row 252.

## Asset pack — all non-vehicle assets (Dec 23, 2026 ~1:05pm, ekplayer)
- Once ALL non-vehicle assets are done — every tree, leaves/felled-leaf batches, rocks, bushes, lamps, all props — bundle them into ONE asset pack ekplayer can keep.
- NO vehicles in the pack.
- Format TBD (Roblox Creator Marketplace model pack vs downloadable zip of the .blend/.fbx files) — ask ekplayer.
- Sheet Studio row 254.

## Ideas batch 2 — verdicts (Dec 23, 2026 ~1:09pm, ekplayer)
- **APPROVED:** sawmill upgrades (SERVER-WIDE — the sawmill is shared, everyone in the server uses the same one, so upgrades apply to the whole server, not per player; faster machines, auto-sorter, more planks per log — sheet Studio row 255); prestige/rebirths (row 256); hidden treasure chests (row 257); third island expansion — future, volcano/desert biome with new trees (Map row 258); co-op logging crews (row 259); NPC quests from John at Timberline Tools, beyond contracts (row 260); daily spin wheel (row 261).
- **REJECTED, do not build:** furniture crafting; player trading + auction house; fishing; truck races; weekly photo contest; pet dog.
- **Prestige / rebirth design (ekplayer, ladder LOCKED Dec 23 ~1:49pm):** rebirth 1 at $100k, rebirth 2 at $250k, rebirth 3 at $500k, rebirth 4 at $1M, rebirth 5 at $2.5M — max 5 rebirths. Each rebirth resets your cash AND removes all your vehicles. Each rebirth adds +10% earnings, stacking to +50% after all five.
- **KEY MECHANIC (ekplayer): logs have NO inventory.** Logs are placed onto the vehicle and then dumped into the sawmill — that is why trading/auction house does not work. Any future system must respect this: no log inventory, no trading of logs.

## Asset packs — THREE packs, BOTH forms (Dec 23, 2026 ~1:05–1:09pm, ekplayer)
- **Asset pack (row 254):** all non-vehicle assets — trees, leaves/felled-leaf batches, rocks, bushes, lamps, all props. NO vehicles.
- **Vehicle pack (row 262):** all vehicles.
- **Tool pack (row 263):** all tools — axes, saws, dynamite, gamepass tools.
- **Every pack in BOTH forms:** (1) Roblox Creator Marketplace model pack, (2) downloadable zip of the .blend/.fbx files.
- Packs are built once the assets in them are done.

## Vehicle realism (Dec 23, 2026 ~1:12pm, ekplayer)
- The steering wheel actually TURNS when you steer.
- The wheels ROTATE as the vehicle moves and STEER (front wheels turn with steering).
- Working SUSPENSION on every vehicle.
- Sheet Studio row 264.

## Saw cutting system (Dec 23, 2026 ~1:12pm, ekplayer)
- Player animation: the saw goes back and forth (handsaws); if it is a spinning saw (circular saw / chainsaw) the blade SPINS.
- The saw actually cuts the tree: the player gets LOCKED ONTO the tree, then the animation starts.
- To cut, HOLD DOWN left click. Let go and it PAUSES.
- CANCEL the animation with a keyboard key (PC) or a button (mobile).
- Sheet Studio row 265.

## Cross-platform support (Dec 23, 2026 ~1:12pm, ekplayer)
- The game must support VR, PC, Mobile, and PlayStation/Xbox.
- Controls must fit each platform: keyboard cancel key on PC, on-screen cancel button on mobile, hold-to-cut on touch, console controller support on PlayStation/Xbox, VR controls in VR.
- Sheet Studio row 266.

## Baxter prototype in Studio (Dec 23, 2026 ~2:26pm, ekplayer)
- ekplayer authorized Baxter to write throwaway PROTOTYPE code and put the current trees + Home Page UI into the Studio place now (gap before the 4:30pm modeling run). Once the trees are done modeling, Claude remakes ALL of that code properly.
- Prototype scope: import current tree models into the place (showcase layout), Home Page UI shell (Store, Contracts, Skills, Badges, Settings), minimal Config + basic chop + UI tab switching.
- This is an EXCEPTION to the Claude-only code rule, prototype only. Final code is still Claude-only.

## Player animations (Dec 23, 2026 ~2:29pm, ekplayer)
- We need animations for EVERYTHING. Starting now (prototype, then Claude remakes):
- Player WALKING animations.
- ENTERING CAR animation (getting into a vehicle).
- PULLING OUT the axe/saw animation (equipping the tool).
- PUTTING the axe/saw BACK — the tool goes onto the PLAYER'S BELT (or a similar holster spot) when put away.
- Sheet Studio rows 267–269.

## Animation verdicts + log drag mechanic (Dec 23, 2026 ~2:33pm, ekplayer)
- APPROVED animations: axe swing; sawing a felled log on the ground; pick up/lift a log; drag/carry a log; push/roll a log; driving (hands on wheel); exiting a vehicle; forklift loading a crate onto the ship; feeding a log into the sawmill; swimming; sitting/resting at a campfire; sprint + jump; celebration (Rainbow Tree chop / contract complete). Sheet Studio rows 270–282.
- REJECTED: emotes; dynamite run-away animation; loading-logs-into-truck animation (no load animation — see drag mechanic).
- LOG DRAG MECHANIC (ekplayer): very simple — click on the log and HOLD, drag it around by moving the mouse, drop it in the truck. Logs ROLL AROUND in the truck bed. Upgraded trucks have HARNESSES that automatically apply once you start driving (logs stop moving) and release once you stop driving (logs roll again). Sheet Studio row 283.

## Crate drop zone + ship cycle (Dec 23, 2026 ~2:34–2:35pm, ekplayer)
- NO forklift loading animation: you just drop the crate next to the ship in a DROP AREA, and it AUTOMATICALLY places itself onto the best spot on the ship. (Row 277 repurposed from the forklift animation to the drop-zone system.)
- You get PAID every time a crate is loaded.
- Ship payouts are SHARED EQUALLY: the whole server makes the same amount of money — same per-crate payment and same departure bonus for every player.
- BUT only players who actually CONTRIBUTED get paid: you must have broken down logs or transported logs to the sawmill. Idle players get nothing.
- Once the ship is FULL it leaves AUTOMATICALLY and EVERYONE in the server gets a bonus (paycheck). A NEW one arrives shortly.
- The new ship arrives EMPTY.
- There is a PROGRESS BAR at the top of the screen showing how full the ship is.
- Sheet Studio row 284.

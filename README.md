# TimberWorks

A Roblox logging game. **Chop. Haul. Mill. Sell.**

Fell trees, load the logs onto your truck, turn them into planks at the refinery, stack the planks on pallets and send them off on the cargo ship. Earn cash, buy better tools and bigger vehicles, and reach harder forests.

| | |
|---|---|
| Repo | [Ekplayer24/Roblox-Lumber-Game](https://github.com/Ekplayer24/Roblox-Lumber-Game), branch `main` |
| Studio place | **Lumber Game**, place ID `102771499098174` |
| Item list | [Progress tracker](https://docs.google.com/spreadsheets/d/1zfxownzgDeIkkztmsnqzKwDPSC8aGUYaX0APtB4FTi4/edit) (Google Sheet) |
| Last updated | 30 December 2026 |

**How to read this file**

- **Built** means the model or script exists. Most models have not been imported into Studio yet.
- **Unfinished** means it was started, or it exists and still needs changes.
- **Planned** means it is wanted in the game but not started.
- **Ideas** have been raised but not given the go-ahead.

## Contents

1. [Status](#1-status)
2. [How the game plays](#2-how-the-game-plays)
3. [Trees](#3-trees)
4. [Tools](#4-tools)
5. [Vehicles](#5-vehicles)
6. [Trailers and hitches](#6-trailers-and-hitches)
7. [Loads, upgrades and paint](#7-loads-upgrades-and-paint)
8. [Buildings, pallets and the cargo ship](#8-buildings-pallets-and-the-cargo-ship)
9. [Props](#9-props)
10. [Map](#10-map-planned)
11. [Rolling logs, mud and road hazards](#11-rolling-logs-mud-and-road-hazards-planned)
12. [Economy and progression](#12-economy-and-progression-planned)
13. [World systems](#13-world-systems-planned)
14. [UI](#14-ui)
15. [Animations and sound](#15-animations-and-sound)
16. [Ideas waiting for a go-ahead](#16-ideas-waiting-for-a-go-ahead)
17. [Open questions](#17-open-questions)
18. [Art and modelling rules](#18-art-and-modelling-rules)
19. [Scripts and Studio](#19-scripts-and-studio)
20. [Repository layout](#20-repository-layout)

## 1. Status

### Built

| Area | What exists |
|---|---|
| Trees | All 17 types with their shapes, winter versions, felled versions and leaf batches, plus the Rainbow Tree |
| Tools | 18 tools: 6 axes, 10 saws, a chainsaw and dynamite |
| Tool animations | Carry, equip, unequip and use for all 18 tools |
| Vehicles | 23 of the 31 on the list |
| Trailers | All 6 |
| Buildings | Dealership, tool shop, axe shop, trailer shop, refinery and port |
| Shipping | Cargo ship and pallet models |
| Props | Boards, podium, lamps, power lines, fence, plank bridge, biome signpost and billboard |
| Vehicle scripts | Driving, engine and suspension upgrades, overloading, paint and saving |
| Paint gamepass | Connected, with a full colour picker and a logo |
| UI | Loading screen, Home page and paint screen |
| Drive-through script | Vehicles pass through fences and felled power lines |

### Unfinished

**Driving**, from the first test drive of the Pup Pickup:

- [ ] Make every truck slightly bigger compared with the player, all by the same amount
- [ ] Let vehicles drive over small bumps, and fix the suspension
- [ ] Add a driving screen with speed and load
- [ ] Stop players from equipping tools while driving
- [ ] Hide the load straps when the bed is empty
- [ ] Test paint on the tailgate panel, the lowered seat, and logs in the bed of the real Pup Pickup
- [ ] Import the other trucks. Only the Pup Pickup is in Studio so far

**Vehicle models**

- [ ] Build the last 8 vehicles (see [Vehicles](#5-vehicles))
- [ ] Add the ball hitch to the small buggies and SUVs
- [ ] Fit straps to the logs only, with no more than the load needs
- [ ] Make two of the trailers slightly longer
- [ ] Animate getting in and out, driving, doors, hoods, tailgates, trunks and other moving parts

**Tools**

- [ ] Import the tool models. In the last test, every tool except the Twig Axe was still a block stand-in
- [ ] Fix the axe that clips through the head, and make the swings stronger
- [ ] Upload the animations and add their IDs, so they play in the live game

**Buildings**

- [ ] Make the trailer shop and refinery much bigger, and the axe shop slightly bigger
- [ ] Straighten the crooked log pile
- [ ] Build the pallet building and the lamp shop

**Props**

- [ ] Make the plank bridge simpler. It looks a bit too realistic next to everything else

**Shipping and UI**

- [ ] Script the ship: loading, pay, departure and return
- [ ] Replace the old in-game display, where buttons sit behind Roblox's own toolbar
- [ ] Build the remaining screens (see [UI](#14-ui))

### Not started

- The map, and the models it needs first: steel bridge, river crane, cave, lookout towers and rocks
- The tutorial. A plan is written
- The main gameplay: chopping, sawing, dragging logs, the refinery, selling and tree respawn
- Everything marked **Planned** below

## 2. How the game plays

1. **Chop.** Fell a standing tree with an axe. The tree has a health bar, such as "Oak 30/52".
2. **Cut.** Saw the felled tree into shorter logs along the marked cut lines.
3. **Haul.** Drag logs with the mouse into a truck bed or trailer and drive to the refinery.
4. **Mill.** Logs go into the refinery and come out as planks of that tree type.
5. **Build pallets.** Nails and planks go to the pallet building, which makes empty pallets. The pallets go to the refinery, which stacks the finished planks on them.
6. **Ship.** Forklifts, or trucks that carry pallets, bring the loaded pallets to the port and the cargo ship.
7. **Earn and grow.** Spend cash on tools, vehicles, trailers and upgrades to reach better trees.

**Tutorial (planned):** a guided first run through these steps. The plan is written and building has not started.

**Rules that shape everything else**

- **Logs have no inventory.** They are real objects that get dragged, loaded and dropped.
- **The refinery is shared.** Everyone in the server uses the same one, and its upgrades help everyone.
- **The cargo ship is shared.** Its pay is split equally between the players who helped.
- **Axes fell trees, saws cut what is on the ground.** Saws never fell a standing tree. Dynamite and vehicle-mounted saws are the exceptions.

### Handling logs (planned)

- Click and hold a log, move it with the mouse and drop it in the truck.
- Only straight logs are hauled. Branches are debris and stay on the ground.
- Loose logs roll around in the bed. Upgraded trucks strap the load automatically while driving and release it when parked.
- To saw, the player locks onto the log and holds left click. Letting go pauses the cut, and a key or on-screen button cancels it.

## 3. Trees

**Built:** all 17 types. Each has a base model, shape variants, a snowy winter version, a felled version and a batch of loose leaves.

| # | Tree | Price* | Health* | Log weight* | Look |
|---|---|---|---|---|---|
| 1 | Pine (small) | $50 | 16 | 40 | Small dark green conifer |
| 2 | Oak | $170 | 52 | 60 | Brown trunk, round green canopy |
| 3 | Birch | $340 | 96 | 70 | White bark with black stripes |
| 4 | Dead Snag | $75 | 24 | 50 | Bare dead trunk, no leaves |
| 5 | Pine (medium) | $115 | 36 | 80 | Medium conifer |
| 6 | Cedar | $510 | 140 | 100 | Tall straight trunk, blue-green |
| 7 | Sakura | $620 | 168 | 110 | Pink blossom |
| 8 | Ash | $430 | 120 | 130 | Tall trunk, grey-green leaves |
| 9 | Shumard Oak | $275 | 80 | 90 | Darker oak, big canopy |
| 10 | Pine (large) | $215 | 64 | 120 | Large conifer |
| 11 | Amur Cork | $1,050 | 264 | 140 | Corky bark, sparse leaves |
| 12 | Osakazuki | $750 | 200 | 160 | Red and orange maple leaves |
| 13 | Hardwood | $1,250 | 304 | 170 | Thick dark trunk, dense canopy |
| 14 | Jacaranda | $900 | 232 | 200 | Purple flowers |
| 15 | Redwood | $2,400 | 560 | 300 | Giant reddish trunk |
| 16 | Golden | $4,200 | 920 | 350 | Gold trunk and leaves |
| 17 | Nightcrown | $7,500 | 1,200 | 500 | Huge dark endgame tree |

\* Starting values, to be tuned before release. Weight is per log piece.

- **Health:** each axe hit takes off the axe's attack (see [Tools](#4-tools)). A small pine takes 8 swings with the Twig Axe. Harder trees pay more for each point of health.
- **Name change:** Nightcrown was called Overwood. The model files and older map pictures still use the old name.
- **Shapes:** Standard, Small, Tall, Curved, Wide and Sparse. Dead Snag has Standard, Short, Tall, Leaning, Broken Top, Forked and Burnt instead.
- **Rainbow Tree (model built):** a rare glowing tree that changes colour. It has a 1 in 10,000 chance to appear in one of 5 set areas, only one at a time. It pays a fixed $500,000 and gives the "Chase the Rainbow" badge.

### Falling, splitting and respawning (planned)

- A felled tree splits into 3 to 4 straight logs with flat sawn ends, plus 2 to 4 branch pieces.
- The felled trunk has a broken, jagged base. No stump is left behind.
- A new tree grows in about 2 minutes later, as a random shape of the same type.
- Better trees need better tools.

## 4. Tools

**Built:** all 18 models and their animations. Axes and the chainsaw are carried on the back, saws on the waist and dynamite on the belt.

| Tool | Kind | Attack* | Notes |
|---|---|---|---|
| Twig Axe | Axe | 2 | Free starter axe. The model in Studio is named "Test Axe" |
| Ironwood Axe | Axe | 6 | Mid tier |
| Hammerfall Axe | Axe | 20 | Best axe for cash, slow overhead slam. The model files still say "Heavy Axe" |
| Frostbite Axe | Axe | 50 | The best axe, sold for Robux. Ice |
| Arctic Axe | Axe | 35 | Sold for Robux. Double-headed |
| Ridgeline Axe | Axe | 12 | Axe blade in front, digging blade behind |
| Scrap Saw | Hand saw | | Starter saw |
| Ripsaw | Hand saw | | High tier |
| Old Growth Crosscut | Hand saw | | Long two-handled saw |
| Emberjaw Saw | Enchanted saw | | Fire |
| Grovekeeper Saw | Enchanted saw | | Forest |
| Stormtooth Saw | Enchanted saw | | Storm |
| Kerf Runner | Powered saw | | Spinning round blade |
| Limb Shuttle | Powered saw | | Back-and-forth blade |
| High Reach Saw | Powered saw | | Chainsaw on a pole |
| Riverbend Band Saw | Powered saw | | Looped blade |
| Timber Chainsaw | Chainsaw | | High tier or gamepass |
| Dynamite | One use | | Tap to place, hold to throw. The explosion is planned |

\* Starting values. Attack is the health one hit takes off a tree. Saws have no attack, because they only cut what is on the ground.

**Flashlight (model built):** every player gets one at the start of the game. It still needs importing and animations.

**Planned:** a splitting maul, and a cant hook for rolling loose logs by hand.

## 5. Vehicles

**Built: 23 of 31.** Every vehicle beats the others in its category at either speed or capacity. Prices are in-game cash and are starting values. They are not in the scripts yet.

### Pickups and haulers

Speed and load are the starting numbers in `VehicleConfig.luau`. "Logs shown" is the number of logs on the preview model.

| Vehicle | Price | Category | Best at | Top speed | Max load | Logs shown | Hitch |
|---|---|---|---|---|---|---|---|
| Pup Pickup (starter) | Free | Pickup | Speed | 90 | 300 | 5 | Ball |
| Ranch Pickup | $9,000 | Pickup | Capacity | 70 | 500 | 14 | Ball |
| Big Hauler | $90,000 | Medium hauler | Speed | 76 | 600 | 21 | Mid |
| Crew Hauler (5 seats) | $30,000 | Medium hauler | Speed | 82 | 520 | 12 | Mid |
| Desert Hauler | $70,000 | Medium hauler | Speed | 88 | 480 | 12 | Mid |
| Flatbed Runner | $160,000 | Medium hauler | Capacity | 60 | 900 | 2 pallets | Mid |
| Mule Truck | $140,000 | Medium hauler | Capacity | 62 | 860 | 18 | Mid |
| Off-Road Hauler (6x6) | $250,000 | Medium hauler | Capacity | 56 | 1,050 | 27 | Mid |
| Shadow Hauler | $400,000 | Biggest hauler | Speed | 70 | 850 | 18 | Fifth wheel |
| Mammoth Hauler | $550,000 | Biggest hauler | Capacity | 55 | 1,200 | 33 | Fifth wheel |
| Yeti Hauler (8x8) | $850,000 | Biggest hauler | Capacity | 50 | 1,500 | 33 | Fifth wheel |

Speed is in studs per second. 90 is about 56 mph.

### Scouts

| Vehicle | Price | Seats | Space | Hitch today |
|---|---|---|---|---|
| Swamp Runner | $40,000 | 4 | Log bed, 5 logs | Ball |
| Ridge Runner | $24,000 | 4 | Boot, 2 logs or more | None, ball hitch to be added |
| Iron Mule | $32,000 | 4 | Boot, 5 logs | None, ball hitch to be added |
| Dune Buggy | $10,000 | 2 | Front trunk, 1 log | None, ball hitch to be added |
| Trail Rider ATV | $6,000 | 1 plus a passenger | Racks only | None |

### Work machines

| Vehicle | Price | Job | Status |
|---|---|---|---|
| Bantam Forklift | Free | Carries 1 pallet. Every new player has one, so they can move pallets from the start | Built |
| Twinfork | $70,000 | Carries 2 pallets | Built |
| Trifork | $200,000 | Carries 3 pallets, the fastest and strongest forklift | Built |
| Boom Stacker | $35,000 | Small, fast log stacker, 1 to 2 logs | Built |
| Twin-Arm Loader | $150,000 | Stacker, 3 logs, loads other players' trucks | Built |
| Grapple Loader | $110,000 | Crane arm with a log claw | Built |
| Ripsaw Rover | $280,000 | Big circular saw on wheels | Built |
| Terra Grappler | $450,000 | Larger grapple machine | Not built |
| Giant Stacker | $500,000 | Largest stacker | Not built |
| Timber Dozer | $220,000 | Forest machine | Not built |
| Skidder Loader | $180,000 | Drags logs out of the forest | Not built |
| Tree Harvester | $650,000 | Cuts trees from the vehicle | Not built |
| Crane Truck | $375,000 | Lifts trees and logs onto trucks | Not built |

### Helicopters

Skyhawk ($1,200,000) and Phoenix Heli (999 Robux) are **not built** yet. They will lift whole felled trees with a winch, rope and grabber.

### What every vehicle needs

- A trunk, a truck bed or a proper log body. Helicopters, ATVs and work machines are the exceptions.
- A bed that can be used completely, with no wasted space, sized to the game's own logs.
- Working suspension, turning wheels and a steering wheel that moves.
- A detailed interior, a realistic engine bay, and doors, hood, tailgate and trunk that open.
- Working wipers wherever there is a windscreen.
- Air suspension on the biggest trucks.
- Room for a Roblox player to walk around it, sit in it and drive it.

## 6. Trailers and hitches

**Built:** all six. Each trailer kind has its own hitch, so only the right class of vehicle can pull it.

| Trailer | Price | Logs | Hitch | Pulled by |
|---|---|---|---|---|
| Short Trailer | $8,000 | 4 | Ball | Pickups and scouts |
| Big Short Trailer | $13,000 | 5 | Ball | Pickups and scouts |
| Long Trailer | $50,000 | 7 | Mid | Medium haulers |
| Big Long Trailer | $80,000 | 8 | Mid | Medium haulers |
| Log Trailer (side arms) | $200,000 | 10 | Fifth wheel | Biggest haulers |
| Big Log Trailer (side arms) | $320,000 | 12 | Fifth wheel | Biggest haulers |

- The beams on the log trailers stand taller than the load, so players can stack higher.
- Redwood logs are too long for the Short Trailer.
- Connecting trailers in the game is still to be scripted.
- **Trailer chaining (planned):** the biggest haulers can pull 2 trailers, or 3 with the top engine. Each extra trailer makes the truck slower and harder to turn. The log trailers still need a rear hitch for this.

## 7. Loads, upgrades and paint

**Built** and tested in Studio, mostly on a block stand-in. The numbers are starting points.

**Overloading is allowed.** Too much weight makes a truck slower and stiffer.

| Load | Top speed left | Handling |
|---|---|---|
| Empty | 100% | Normal |
| Full | 60% | Slightly slower steering, sits a little lower |
| Twice the limit or more | 25% | Slow, limited steering, stiff springs, sits low |

**Upgrades** are bought with cash, three levels each:

| Level | Base price | Engine: speed / acceleration | Suspension: capacity |
|---|---|---|---|
| 1 | $5,000 | +7% / +10% | +13% |
| 2 | $12,000 | +14% / +20% | +26% |
| 3 | $25,000 | +20% / +30% | +40% |

`VehicleConfig.luau` still has the old prices of $1,500, $3,500 and $7,500. Prices are multiplied for bigger vehicles. Upgrades never erase a category's roles: a fully upgraded capacity truck stays slower than a stock speed truck. The upgrade screen is not built yet.

**Paint** needs the Custom Paint Job gamepass (ID `2133594213`, 300 Robux). Players can use 12 quick picks, a full colour picker or a colour code. Buying the pass, and playing without it, still need a test.

**Planned:** wheels and decals bought with in-game cash, and mud tires (see [section 11](#11-rolling-logs-mud-and-road-hazards-planned)).

## 8. Buildings, pallets and the cargo ship

### Buildings

The buildings are modern and industrial: dark metal, concrete, clean timber and big glass.

| Building | Purpose | Status |
|---|---|---|
| Dealership | Buy and spawn vehicles | Built |
| Timberline Tools | Tool shop, run by John | Built |
| The Whetstone | Axe shop | Built, needs to be slightly bigger |
| Drawbar Trailers | Buy and spawn trailers | Built, needs to be much bigger |
| Refinery | Turns logs into planks and stacks them on pallets | Built, needs to be much bigger |
| Port | Dock, warehouse, crane and pallet drop area | Built |
| Pallet building | Turns nails and planks into pallets | Not built |
| Lamp shop | Sells both placeable lamps | Not built |

### Refinery line (planned)

Debarker, canter, resaw, sander, then palletizer. Each machine has three tiers. Upgrades are server-wide: faster machines, an automatic sorter and more planks per log.

### Pallets

Pallets are the shipping unit, and they replace crates. The model is **built**, with fork openings on all four sides and separate planks and straps, so the same model works as an empty pallet.

### Cargo ship

The *Cedar Tide* and the port are **built** as models. The loading script is not written yet. How it will work:

- The ship holds **30 pallets**.
- Drop a pallet in the drop area and it moves to a free spot on the ship by itself.
- Everyone who helped is paid equally for each pallet. Idle players get nothing.
- A bar at the top of the screen shows how full the ship is.
- When it is full, the ship leaves by itself and the players who helped get a bonus.
- It stays away for **one day and night cycle**, then an empty ship arrives.
- Players still on board when it leaves are teleported to the port.

## 9. Props

**Built:**

- **Tree Price Board:** a tall wooden board, 22.6 studs high, for the current price of every tree.
- **Leaderboard, donation board and money podium.**
- **Placeable Lamp and Short Placeable Lamp:** bought once each, placed anywhere to light a work area. 1.76 and 1.03 studs tall.
- **Street lamp**, in a modern LED style.
- **Power lines:** a standing pole with wires, and a felled one.
- **Fence**, in 10-stud pieces that join up.
- **Biome signpost**, with arrows that turn to point at each biome.
- **Plank bridge**, in golden wood, for the smaller streams. To be simplified later.
- **Billboard**, with a changeable ad face.

Vehicles, their drivers and their cargo drive straight through fences and felled power lines. Players on foot are still blocked. This was tested with stand-in blocks.

## 10. Map (planned)

**Planned, not started.** The map is one big valley with the town in the middle. Hauls get harder and pay better the further out you go. This replaces the earlier two-island plan.

| Area | What is there | Trees |
|---|---|---|
| Town | Dealership, tool shop, axe shop, trailer shop, lamp shop and wash station, on a main street with wide roads and light posts. Vehicles and helicopters spawn at the dealership, which has a helipad on its roof | |
| Needlewood Forest | Flat ground right next to town, so new players earn quickly | Pine small, medium and large |
| Acorn Woods | Next to Needlewood Forest, where the small side river ends in a pond | Oak, Shumard Oak |
| Silverwood | Across the river from town, below the lookout tower | Birch, Ash |
| Blossom Grove | Across the river from the industrial area, by the coast | Sakura, Osakazuki, Jacaranda |
| Ironwood Forest | The swamp. Deep mud and valuable wood. Needs mud tires or a winch | Hardwood, Amur Cork |
| Misty Highlands | The mountains. Snow, steep switchback roads, rockslides and log chutes down to the valley | Cedar, Redwood |
| Eldwood | The old forest with the giant trees, far away across the river, so a crew has to plan the trip | Golden, Nightcrown, Dead Snag |
| Industrial area | Refinery and pallet building, on the road between town and the port | |
| River and port | The river starts in the snow and runs to the port, not too far from town. Float logs down it, wash your truck in it and load the cargo ship | |
| Glowing cave | Fills the area west of the mountains, big enough to drive a truck through, with rare glowing trees | |
| Secrets | An abandoned sawmill and other hidden spots | |

The map also gets the leaderboards and podium, tunnels, waterfalls, billboards, signposts, power lines, the 5 Rainbow Tree spots, and a Tree Price Board that players pass on the way to the trees. Players do not get their own plots of land.

The latest rough picture of the map is [rough-map-v2-summer.png](Assets/reference/map/rough-map-v2-summer.png).

### Terrain and size

- Slightly bigger than the rough map, with open space left for future updates.
- The edge of the map is not a square and does not end suddenly.
- Clear water, rocks on the hills and along the river, and proper lighting and shadows.
- Leaves change with the seasons, and winter covers the map in snow.

### Roads

- Gentle curves on mostly normal road, with short rocky, sandy or muddy stretches now and then.
- Some sections are wide and some barely fit the largest vehicle.
- No sharp kinks. Every hill can be driven with the largest loaded truck.
- Paved, concrete and dirt surfaces blend smoothly where they meet.

### River and bridges

- **Steel bridge** over the main river. Fixed rope nets on both sides catch floating logs. Trucks can drive down beside the nets, and a small crane lifts one whole felled tree at a time into a truck.
- When a tree hits a net, the net ripples and the tree bounces very slightly.
- **Plank bridges** over the small side river and other small water. They have a weight limit, and logs float through underneath.
- All bridges are flat, with lights.
- **Shallow crossings** let vehicles drive through the river, which washes off mud. Logs float over them without getting stuck.
- The side river is narrow, with room for about two logs side by side.
- At a waterfall, a log falls, splashes, dips under and comes back up. Water and mud both splash.

### Decoration and people

- About three lookout towers, plus other small things to find.
- A few signs around the map, and light posts in town.
- NPCs in the shops and other buildings.

A volcano or desert biome may be added later.

## 11. Rolling logs, mud and road hazards (planned)

All of this is wanted in the game. **None of it has been started.** The suggested first steps are rolling logs, mud that slows heavy trucks, and the winch.

### Rolling trees and logs

- Once cut down, trees and logs can roll.
- Logs gain speed downhill. Heavier ones roll slower but hit harder.
- A rolling log can knock players over, smash fences and dent trucks.
- Players can cut a wedge or place a chock to stop a log.
- Log chutes roll logs down to the road on purpose.
- Logs float, so the river carries them down to the nets at the steel bridge, where trucks pick them up.

### Mud

- Mud slows trucks and spins their wheels. Heavy loads sink deeper.
- Rain spreads the mud and sun dries it out.
- A stuck truck needs a winch, or a tow from a friend.
- Mud tires are a vehicle upgrade.

### Dirty vehicles

- Trucks get visibly muddy.
- The mud is **saved with the vehicle**. It is still there after a respawn or in another server.
- Driving through a river washes it off. A wash station in town cleans it fully, and heavy rain rinses it off slowly.

### Roads

- Steep shortcuts that are risky with a full load, next to a longer safe road.
- Weak plank bridges with a weight limit.
- Fallen trees and rockslides that block a road until someone clears them.
- Rare giant trees deep in the forest that take a crew to cut and haul.

## 12. Economy and progression (planned)

All values are proposals to be tuned, except the rebirth steps, which are fixed.

- **Changing prices:** tree prices move slightly every hour and are the same for everyone in the server.
- **Market events:** a tree type surges or crashes for a while, and the server is told.
- **Rebirths:** at $100k, $250k, $500k, $1M and $2.5M. Each one resets cash and vehicles and adds 10% earnings, up to 50%.
- **Daily contracts:** Morning Shift (chop 5 trees, $400 + 100 XP), Full Load (deliver 3 pallets, $1,200 + 250 XP), Big Timber (chop 1 Redwood, $2,500 + 500 XP).
- **Weekly contracts:** Lumber Baron (earn $25,000, $8,000 + 2,000 XP), Ship It (deliver 25 pallets, $6,000 + 1,500 XP), Master Logger (chop 100 trees, $5,000 + 1,500 XP).
- **Rare contract:** Rainbow Hunter (chop the Rainbow Tree, $10,000 + 3,000 XP).
- **Skills:** Cutting, Sawing, Haulers, Scouts and Dispatchers level up by doing the job, and each level gives a perk.
- **Leaderboards:** Hours Played, Money, Trees Chopped and Most Donated. The podium shows the three richest players.
- **Login streak and daily spin wheel.**
- **Logging crews**, hidden treasure chests and quests from John.
- **One-use items**, sold for in-game cash only: dynamite (about $500) and placeable lamps (about $250).
- **Cash packs:** 10,000 for 99 Robux, 50,000 for 399, 150,000 for 999.
- **Premium members:** 5 free dynamite a month. A monthly cash bonus and an exclusive truck paint are proposed.
- **More gamepass ideas:** Golden Axe, 2x Cash, VIP Flatbed.
- **Asset packs:** separate packs for general assets, vehicles and tools, on the Creator Marketplace and as downloads.

**Not in this game:** a log inventory, player trading or an auction house, furniture crafting, fishing, truck races, photo contests, pets and emotes.

## 13. World systems (planned)

- **Day and night:** street lamps and vehicle lights matter after dark.
- **Seasons:** spring, summer, fall and winter. Trees change through the year, and winter makes some worth more.
- **Hurricanes and tornadoes:** the sky darkens, then the storm fells a lot of trees in one area. Players saw them into smaller pieces, or haul off a whole giant tree. Players are not hurt. A struck tree can become a charred, glowing version worth more.
- **Halloween trees:** Palewhisper, Marrowbark and Redthread.
- **Wind:** leaves and branches sway, and more so before a storm.
- **Minimap:** shows biome names. Each biome stays grey until the player first visits it.
- **Photo and drone camera.**
- **Platforms:** PC, mobile, console and VR, each with fitting controls.

## 14. UI

**Built:**

- **Loading screen:** a sawn log whose rings light up as the game loads, with tips.
- **Home page:** Contracts, Skills, Badges, Settings and Redeem Code. Opens with M, or up on the D-pad.
- **Paint screen:** opens with P next to your own truck.

The Home page does not receive real skill, contract or badge progress yet, and Collect and Redeem do not work yet.

**Planned for driving:** round roll and pitch gauges that show how far the vehicle tilts, and a thin compass bar.

**Still to build:** the in-game display, driving screen, tool shop, dealership, trailer shop, vehicle upgrades, store, leaderboard, map and notifications.

**Style:** big rounded cards, dark and light themes (dark by default), blue accent `#3B82F6`, clean sans-serif text and a red Close button. All colours come from `UITheme.luau`, so scripts should never set their own.

## 15. Animations and sound

- **Tools:** all 18 are animated and playtested in Studio. The controls and full list are in the [animations report](ClaudeCode/results/animations-report.md).
- **Vehicles (planned):** driving with hands on the wheel, getting in and out, and every opening or moving part.
- **Player (planned):** lifting, dragging, pushing and rolling logs, feeding the refinery, swimming, sitting and celebrating.
- **Sound (picked, not wired up):** everything in the game gets a sound that is free to use in Roblox. The picks for the river, waterfall, vehicles, water on the side of the car, chopping, sawmill, UI, storms and music still need a listen. They are listed in [SOUND_DESIGN.md](Studio/SOUND_DESIGN.md).

## 16. Ideas waiting for a go-ahead

These have been asked for or suggested, but nobody has said to start and the details are not settled.

- **Fuller weather:** clouds, rain, snow, overcast skies and thunderstorms, on top of the hurricanes and tornadoes in section 13.
- **Carrying limits:** players on foot can only lift smaller cut pieces. A vehicle with a claw can lift a whole felled tree onto a truck.
- **Tipping trucks:** the back lifts so the logs slide out, with an animation and an on-screen button.
- **Cover art:** Blender renders of the coolest vehicles for the game icon, thumbnails and the other gamepass covers.

## 17. Open questions

- Where do the nails for the pallet building come from?
- How much does each pallet pay, and how big is the full-ship bonus?
- Can big trucks use the shallow crossings, or only small vehicles? They would let trucks skip the steel bridge.
- Are "Drawbar Trailers" and "The Whetstone" the final shop names? What is the lamp shop called?

## 18. Art and modelling rules

### Look

- Slightly low-poly with soft shapes and gentle facets, **not** hard low-poly.
- Realistic proportions and muted, natural colours. Nothing cartoonish.
- Buildings and vehicles are modern and industrial. Props use weathered wood, dark metal and rope.
- Everything is to scale for a Roblox player.
- Decorative logs and loads are cut from the game's own tree models.
- Trunks get slightly thinner at each split point, with no visible ring, notch or band.
- Compare every render with `Assets/reference/` before calling a model done.

### Technical

- 1 Blender unit = 1 Roblox stud.
- **At most 20,000 triangles per mesh.** Trees aim for about 10,000 in total, and small repeated props for 2,500 or less.
- One material per mesh. Most folders have their own `palette.png`, so upload the one that belongs to the model. All vehicles share one, all tools share one, and the buildings, port, ship and pallet share one.
- Origins sit at the base centre. The cargo ship's origin is at the waterline. Grip positions for tools are in the tool reports.
- Doors, hoods, wheels and other moving parts are separate meshes with their pivot on the hinge or axle.
- Import a model as separate parts, never merged into one.
- Buildings face the opposite way to vehicles and trailers, so turn vehicles 180 degrees when they spawn.

### Files

- Each model folder holds the `.blend`, the `.fbx`, its palette and one render in `previews/`.
- A changed model replaces the original. No "v2" copies.

### Names

Every name must be original to TimberWorks. Check new vehicle, tool and shop names against `Assets/reference/vehicles-tools.md` and do not use the names listed there.

## 19. Scripts and Studio

| Script | Does | State |
|---|---|---|
| `Studio/Vehicles/` | Driving, upgrades, overloading, paint, saving | Working, see [its README](Studio/Vehicles/README.md) |
| `Studio/ToolAnimations/` | Equip, holster and use animations | Working in Studio |
| `Studio/DriveThrough.server.luau` | Vehicles pass through fences and felled power lines | Working with stand-ins |
| `Studio/LoadingScreen`, `HomeUI`, `UIKit`, `UIContent`, `UITheme` | Loading screen and Home page | Working, not connected to game data |
| `Studio/PlayerHUD`, `Studio/DrivingUI` | Old prototypes | To be replaced |

**Things to know**

- Vehicle stats, upgrade prices and paint colours are all in `Studio/Vehicles/VehicleConfig.luau`. Its upgrade prices are out of date, so use the ones in [section 7](#7-loads-upgrades-and-paint).
- Keep the model names `Fence` and `PowerLineFelled` when importing, because the drive-through script looks for them.
- The drive-through script recognises `Log` and `Crate` cargo, but not pallets yet.
- The contracts, skills and badges in `UIContent.luau` still say "crates" and need to say "pallets".
- The leaderboard script in Studio was crashing at start on 27 December because its settings are missing from `Config`.
- The server decides everything that matters: cash, loads, purchases and damage. Never trust the client.

Detailed plans are in [DESIGN_NOTES.md](Studio/DESIGN_NOTES.md) and [LeaderboardBoard_SPEC.md](Studio/LeaderboardBoard_SPEC.md). Where they differ from this file, such as the two-island map, this file is newer.

## 20. Repository layout

```
Assets/
  Trees/          17 tree types and the Rainbow Tree
  Tools/          18 tools, with their animations
  Vehicles/       vehicles, trailers and the cargo ship
  Buildings/      shops, refinery and port
  Props/          pallet, lamps, boards, signs, fence, power lines and plank bridge
  GamepassLogos/  gamepass artwork
  reference/      style and layout references, with the rough map in map/
Studio/
  Vehicles/       driving, upgrades and paint
  ToolAnimations/ tool animation scripts
  *.luau          UI and world scripts
  *.md            design notes, sound design and board spec
ClaudeCode/
  results/        build reports with sizes, pivots and moving parts
```

**Build reports** list exact sizes, pivots and opening angles:
[vehicles 1](ClaudeCode/results/vehicles-wave-1-report.md),
[2](ClaudeCode/results/vehicles-wave-2-report.md),
[3](ClaudeCode/results/vehicles-wave-3-report.md) ·
[tools 1](ClaudeCode/results/tools-wave-1-report.md),
[2](ClaudeCode/results/tools-wave-2-report.md),
[3](ClaudeCode/results/tools-wave-3-report.md),
[4](ClaudeCode/results/tools-wave-4-report.md) ·
[buildings](ClaudeCode/results/buildings-report.md) ·
[port, ship and pallet](ClaudeCode/results/port-ship-pallet-report.md) ·
[animations](ClaudeCode/results/animations-report.md)

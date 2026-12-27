# Animations report

27 December 2026. Tools are animated and playtested. Vehicles have not been started, because the truck models are still being changed.

## What is finished

All 18 tools have a carry pose, an equip and an unequip animation, and a swing or cut that is different for each tool. Every tool stays visible on the body when it is put away: axes and the chainsaw on the back, saws on the waist, dynamite on the front of the belt.

Each tool's animations are in `Assets/Tools/<Name>/animations/<Name>_Animations.rbxm`, and in Studio under `ReplicatedStorage.ToolAnimations.<Name>`. Clips ending in `_Stance` pose the legs and only play while standing still, so the normal walk and run show through when moving.

| Tool | Animations (each starts with the tool name, such as `TwigAxe_Swing`) | How the use animation reads |
|---|---|---|
| Twig Axe | Idle, Equip, Unequip, Swing | Quick one-handed chop, 0.62 s |
| Ironwood Axe | Idle, Equip, Unequip, Swing | Two-handed chop from the shoulder, 0.84 s |
| Heavy Axe | Idle, Equip, Unequip, Swing | Slow lift overhead, then a full-body slam, 1.42 s |
| Frostbite Axe | Idle, Equip, Unequip, Swing | Fast level power swing, 0.74 s |
| Arctic Axe | Idle, Equip, Unequip, Swing | Chops forward, then back with the other blade, 1.0 s |
| Ridgeline Axe | Idle, Equip, Unequip, Swing | Chops, then hooks and rips back, 1.04 s |
| Scrap Saw | Idle, Equip, Unequip, Cut | Short strokes that snag |
| Ripsaw | Idle, Equip, Unequip, Cut | Two-handed, strong strokes |
| Emberjaw Saw | Idle, Equip, Unequip, Cut | Fast, aggressive strokes |
| Grovekeeper Saw | Idle, Equip, Unequip, Cut | Long, smooth strokes |
| Stormtooth Saw | Idle, Equip, Unequip, Cut | Very fast strokes |
| Old Growth Crosscut | Idle, Equip, Unequip, Cut | Long, slow two-handed pulls |
| Kerf Runner | Idle, Equip, Unequip, Cut | Pushed along the log, blade spins |
| Limb Shuttle | Idle, Equip, Unequip, Cut | Shakes, blade slides in and out |
| High Reach Saw | Idle, Equip, Unequip, Cut | Held up and out, chain moves |
| Riverbend Band Saw | Idle, Equip, Unequip, Cut | Pressed down into the log, wheels turn |
| Timber Chainsaw | Idle, Equip, Unequip, Rev, Cut | Revs twice, then cuts while held |
| Dynamite | Idle, Equip, Unequip, Place, Throw | Tap to set it down, hold to throw it |

## Controls

- Axes: click to swing.
- Saws and chainsaw: hold to cut.
- Dynamite: tap to place, hold to throw. The stick leaves the hand and disappears after 5 seconds. There is no explosion yet, because that is gameplay and not animation.

## What was tested

Playtests in Studio, on one avatar:

- Every tool: equip, idle, swing or cut, and unequip played, the tool moved between body and hand, and it stayed exactly in the hand.
- Every tool while moving: the swing or cut played over the run, and the legs kept running.
- Changing straight from one tool to another.
- Sitting in a vehicle seat with the Heavy Axe out: it went to the back. Checked on a plain test seat, not a truck.
- Dynamite: placed upright on the ground, and thrown about 35 studs.

Every clip was also measured frame by frame, using simple block tools: hands reach the handles, tools stay above the floor (Dynamite and the Old Growth Crosscut touch it by less than 0.1 studs), and no arm jumps between frames. Most clips were also looked at as still pictures with the real tool models.

## Not finished

1. **Real tool models in Studio.** The Twig Axe is the Test Axe at 65% size. The other 17 tools show as simple blocks in Studio until the models can be uploaded. That needs `Assets/Tools` added in Studio under Assistant Settings, MCP Permissions, Local file access. Playtests were done with the blocks, so clipping should be checked again with the real models.
2. **Live game.** The animations play in Studio only. They must be uploaded to Roblox and their ids added to `ReplicatedStorage.ToolAnimIds` before they work in the live game. How they look to other players has not been tested, for the same reason.
3. **Vehicles.** Driving pose, getting in and out, doors, hoods, tailgates and other moving parts.

## Changed in Studio

- Two older prototype scripts were switched off, not deleted: `ServerScriptService.ToolFactory` and `StarterPlayerScripts.ProtoAnimations`.
- Added: `ServerScriptService.ToolServer`, `StarterPlayerScripts.ToolAnimator`, `ServerStorage.AnimationSource`, and in `ReplicatedStorage`: `ToolConfig`, `ToolSequencer`, `ToolAnimIds`, `ToolModels`, `ToolAnimations`.
- Copies of the scripts are in `Studio/ToolAnimations/`. To change a pose, edit `ToolClips`, then run `Bake`. `Verify` lists any hand, floor or snapping problems.

## Push

Committed locally only. `git push` failed on credentials (`could not read Username for 'https://github.com'`). No other account or the GitHub integration was tried. "Push origin" in GitHub Desktop will upload it.

# Leaderboard Board — physical model spec

**For the laptop modeling run — do NOT build this in Studio parts.**
All TimberWorks models are Blender-made (.blend + .fbx + preview, same as the
tree models). This board is a MODEL, not a script. The leaderboard UI itself
lives in `Leaderboard.client.luau` and gets attached to the board's front face
as a SurfaceGui in the Studio wiring phase.

## EXACT REFERENCE REBUILD — Dec 24 ~9:20pm (ekplayer: "make the leaderboard look like this Exactly this make no mistakes no differences")

**The X-brace design is DEAD — the Dec 24 ~12:59pm thumbnail rebuild and the
~2:23pm X-brace-wrap revision below are SUPERSEDED, do not rebuild them.**
Rebuilt Dec 24 ~9:47pm to ekplayer's new exact reference
`Assets/reference/leaderboard/leaderboard-exact-reference.png` (wooden sign
board). Commit `edf7e62`, sheet row 287, verified against the reference
before committing.

- **Design:** two thick log posts with rope coils top + bottom and silver
  bolts, a top log beam ABOVE the header plaque (beam top edge clearly
  above the plaque; plaque mounted on the beam's front face, overlapping
  its lower half), a rounded wooden header plaque (trophy icon +
  "Leaderboard" title + All Time / This Week / This Month pill tabs, All
  Time selected), a cream panel with top-10 rows (#, avatar, player name,
  Total Value; row 1 gold-highlighted with a crown), a bottom log beam,
  grey stones + grass tufts at the post bases. **NO X brace.**
- **Final numbers:** 8.26 wide x 6.36 tall x 1.15 deep studs; 14,545 tris
  total across 8 meshes, largest the rope at 8,408 — under the 20k cap.
  Podium untouched (approved as-is, 11.10 studs, 4,012 tris).
- **Build notes:** the first build call timed out after 4 min but had run
  in memory (scene had the new objects + a render); three fix passes after
  that (ropes, post caps, beam dip), plus a top-beam visibility fix — the
  beam was in the geometry but too little showed, so its top edge was
  raised slightly above the reference height to read unmistakably.
  `palette.png` in the model folder is now a wood-grain texture atlas
  (not the plain 32-colour swatch). `LeaderboardBoard.blend1` is an
  auto-backup of the old file — git-ignored, never commit it.
- **Known remaining differences vs the reference (accepted):** ropes
  simpler with a blockier twist; wood/stones/grass flatter with less soft
  shading and grain detail; lettering is Segoe UI Bold (shapes differ a
  little); player names/values left blank as asked (real data comes from
  the Studio SurfaceGui); sky/lawn in the preview is a painted backdrop,
  not part of the model.
- **Studio notes (from the build):** the cream panel is flat, but the row
  bars and labels sit very slightly in front of it — put the SurfaceGui
  there. #, Player, Total Value and ranks 1–10 are modeled, so don't draw
  them again in the GUI. The FBX was NOT test-imported into Studio yet.
- **Donation board:** follows the SAME new look — rebuild next (not done
  yet; its old X-brace numbers, 18,947 tris, are dead).

## REBUILD — Dec 24 ~12:59pm (ekplayer: "recreate this exact thing both the podium and leaderboard")

**Rev #3 is SUPERSEDED — its look (narrower/rounder/Fredoka One, wood + navy)
is REPLACED.** Rebuild the leaderboard board + podium AND the donation board to
exactly match the thumbnail `Assets/reference/leaderboard/leaderboard-podium-global.png`
(GLOBAL LEADERBOARD thumbnail, re-sent Dec 24 ~12:59pm). Same design for both
boards; podium is leaderboard-only (money-only rule unchanged — NO podium on
the donation board).

- **Board:** light tan/beige wood, horizontal top log beam, blue X brace at the
  top-right corner, green header text, #1/#2/#3 rows with gold/silver/bronze
  rank chips + names + values on the light tan panel, log side posts.
  Leaderboard header reads **"TOP CASH"** (as in the image); donation board
  header reads **"TOP DONATED"** in the same green style. Front face stays
  FLAT for the SurfaceGui.
- **Podium:** three pedestals — centre tallest gold/tan with diamond gems,
  left shorter light blue/grey with gems, right shorter tan/peach with gems.
  Avatars sit on top in the Studio phase; modeling only builds the pedestals.
- **DON'T (ekplayer, Dec 24 ~1:04pm):** he sent the Lumber INC in-game
  leaderboards screenshot (three big dark boards — Most Play Time /
  RICHEST PLAYERS! / passes ad board) — "this is it in lumber inc but i
  dont like it". Saved as
  `Assets/reference/leaderboard/lumber-inc-leaderboards-in-game-dont-like.png`.
  Do NOT copy that dark, cluttered three-board look. The rebuild follows ONLY
  the GLOBAL LEADERBOARD thumbnail.
- **Files:** rebuild IN PLACE — overwrite the existing models in
  `Assets/Props/LeaderboardBoard/` (LeaderboardBoard.blend/.fbx + preview),
  `Assets/Props/Podium/` (Podium.blend/.fbx + preview) and
  `Assets/Props/DonationBoard/` (DonationBoard.blend/.fbx + preview).
  Same deliverables as tree models; tri counts under the 20k cap; report
  each model's width in studs and tri count.
- **Sheet rows:** leaderboard board = row 289 (was rev #3, 6.18 studs,
  5,050 tris, 06d2622); podium = row 290 (4.94 studs, 468 tris, ec35fdb);
  donation board = row 236 (8.48 studs, 944 tris, ec35fdb). Update all three
  with the new commit once rebuilt.

## REVISION — Dec 24 ~2:23pm: podium approved, boards need more wood detail

He likes the PODIUM as-is ("i like the podium") — **do not touch it**.
The BOARDS still need work ("i dont like the leaderboards", "but this is
better then before" — better than rev #3 / the dark boards, still not
right):

- **The blue X brace should wrap all the way around the top log beam**
  (around the full beam, not just sitting flat on the front face). See
  `leaderboard-x-brace-wrap-feedback.png` — his close-up of the X.
- **More wood detail on the board** — make it read clearly as made out of
  wood: wood grain/texture feel, plus added sticks or wood pieces (small
  sticks/branches as trim, pegs, or similar crafted-wood details).
- Keep the tan wood, the green header (TOP CASH / TOP DONATED), the
  gold/silver/bronze rows, and the flat front face for the SurfaceGui.
- Applies to BOTH boards (leaderboard + donation), same design.
- Queued for the Dec 24 5:10pm run, after the felled-leaves batches and the
  6 Winter variants.
- Same deliverables (.blend + .fbx + preview per model); commit + push;
  update the sheet rows.

## What it is

A wooden leaderboard board standing in the **spawn area**, where players see
it the moment they join. Lumber INC has the same idea (a big sign at spawn);
ours is TimberWorks-styled: wood brown with forest-green trim, slightly
low-poly like the trees. **Plus a PODIUM next to the board (ekplayer, Dec 23
~12:25pm — "i like the podium next to it thats cool"):** the top 3 players
stand on pedestals beside the board. **COPY THE REFERENCE DESIGNS (ekplayer,
Dec 23 ~12:27pm — "try to copy the designs of the ones i sent you"):**
references in `Assets/reference/leaderboard/`
(`leaderboard-doubloons-board.png`, `leaderboard-top10-board.png`,
`leaderboard-podium-global.png`) — copy their look, don't just take
inspiration from them (see "Copy the references" below).

## Shape

- **Two posts** — vertical square posts, one at each end, sunk into the ground.
- **One big flat panel** — the main board, mounted between the posts. The
  front face is FLAT (no bevels, no bumps, no carved details on the face) so
  the SurfaceGui leaderboard sits cleanly on it.
- **One small slanted roof** — a thin slab over the top of the panel, angled
  slightly forward, so rain/snow runs off. Slight overhang past the panel
  on all sides.

## Dimensions (1 unit = 1 stud)

| Part | Size (W × H × D) | Position |
|---|---|---|
| Panel (front face) | **7 studs wide × 4.5 studs tall** | Centre of the board, front face vertical |
| Posts (×2) | 0.5 × 6.5 × 0.5 studs | 7.5 studs apart (outer edges), sunk 0.5 studs into the ground |
| Roof slab | 8.5 wide × 0.3 thick × 1.5 deep | On top of the panel, slanted ~15° forward, overhanging ~0.75 studs front and back |
| **Overall** | **~8 studs wide × ~6 studs tall** (ground to roof peak) | — |

- **Not too wide (ekplayer, Dec 23 ~12:27pm):** keep the board compact — do
  NOT widen it beyond ~8.5 studs. The podium sits beside the board, but
  the whole board + podium setup should stay compact, not sprawling.

- Panel bottom edge sits ~1 stud above the ground (readable at eye level
  from a few studs away).
- Panel front face must be one single flat plane: 7 × 4.5 studs, facing the
  spawn point. No frame lip sticking out past the face — the SurfaceGui
  covers the face edge to edge.

## Copy the references (ekplayer, Dec 23 ~12:27pm)

Copy the designs from the three reference images in
`Assets/reference/leaderboard/` — don't just take inspiration, copy them:

- **Board frame — from `leaderboard-top10-board.png`:** thick wooden posts
  on both sides + wooden top and bottom beams, warm orange-brown wood, with
  the dark navy panel set inside the frame. The side beams are LOGS (per
  the Dec 23 revision) and the top beam too.
- **Panel + rows — from `leaderboard-top10-board.png`:** dark navy panel,
  top-3 rows highlighted as full-width bars (**#1 gold, #2 silver/light,
  #3 orange/bronze**), ranks #4–#10 plain white text rows. Bold text with a
  dark outline. Columns: rank, username, value.
- **Board shape — from `leaderboard-doubloons-board.png`:** the rounded-top
  board with side posts and bands — use it as the shape reference for the
  board's rounded feel where it doesn't fight the flat front face. The front
  face MUST stay flat for the SurfaceGui — the rounded look comes from the
  frame/posts, not from curving the panel.
- **Podium — from `leaderboard-podium-global.png`:** three pedestals next
  to the board, 1st tallest in the centre (gold), 2nd shorter (silver/blue),
  3rd shorter (bronze/peach), with the top-3 players' avatars sitting on
  them. Copy the pedestal shapes and the 1-2-3 heights.
- Keep TimberWorks' own colours where the refs use another game's palette
  (our wood brown + forest-green trim), and our own titles (Hours Played /
  Money / Trees Chopped / Most Donated) — copy the DESIGN, not another
  game's words.

## Podium — next to the board, MONEY ONLY (ekplayer, Dec 23 ~12:26pm)

Three pedestals standing beside the board (to its side, facing the same way
as the board so players see board + podium together on joining).
**The podium is ONLY for the Most Currency / Money leaderboard** — it shows
the top 3 richest players. The other categories (Hours Played, Trees
Chopped, Most Donated) get NO podium.

- **1st place — centre, tallest** (gold). **2nd place — one side, shorter**
  (silver). **3rd place — other side, shorter** (bronze). Classic 1-2-3
  podium: centre highest, sides stepping down.
- Pedestals are simple low-poly boxes/stumps in the same wood-brown palette
  as the board, with a gold / silver / bronze top face (or a coloured band)
  marking the place — keep it flat-shaded, no fancy carving.
- Rough size: 1st pedestal ~2 studs tall, 2nd ~1.5, 3rd ~1; each ~1.5 × 1.5
  studs footprint. Tune to look right next to the ~6-stud-tall board.
- The top 3 players' AVATARS stand/sit on the pedestals — that's a Studio
  phase job (the leaderboard script places the top-3 players' characters
  there, like the reference thumbnail). Modeling only builds the pedestals.
- The podium is part of the same board model (one model, board + podium),
  same deliverables as the board.

## Leaderboard UI — top 3 highlighted (Studio phase)

On the board's SurfaceGui, the top 3 rows are highlighted like the
reference board: **#1 gold, #2 silver, #3 bronze**, ranks #4–#10 plain
white rows. (UI work, not modeling — noted here so the board's look and
the UI match.)

## Colours (same palette as Config.luau — use the shared palette)

- Panel + posts: **wood brown** `#8B5E3C`, with darker wood `#6B4226` for the
  post bases and the roof underside.
- Trim: a thin **forest-green** `#1B4332` border strip around the panel edge
  (flat, flush with the face — not raised, so the SurfaceGui still sits flat).
- Roof: forest-green `#1B4332` top, wood-brown underside.

## Style

Slightly low-poly, like the trees: flat-shaded, clean simple shapes, no
fancy carving. The panel face stays blank — the leaderboard text comes from
the SurfaceGui, not from the model. A small carved/painted "TimberWorks"
name plate above the panel is optional; if added, keep it flat and on the
roof front edge, not on the panel face.

## Placement (Studio phase, not modeling)

- Spawn area, facing the spawn point so players see the board on joining.
- Front face toward spawn; the board's back faces away from the main paths.
- The SurfaceGui (leaderboard UI) goes on the panel's front face in Studio:
  `Face = Front`, `CanvasSize` sized to the 7 × 4.5 face, `PixelsPerStud`
  high enough for the top-10 rows to read (start at 50 and check in-game).

## Deliverables (same as tree models)

- `LeaderboardBoard.blend` + `LeaderboardBoard.fbx` in `Assets/` (or a
  `Props/` folder if the modeling run creates one for non-tree models).
- One preview render: `LeaderboardBoard_preview.png` in the model's
  `previews/` folder (one preview per model, per ekplayer's rule).
- Progress sheet: mark the leaderboard board row Done with date + file /
  preview links once it is committed (sheet rules in the worker brief).

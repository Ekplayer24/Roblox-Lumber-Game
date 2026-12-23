# Chop flow — Lumber INC reference (ekplayer's screenshots, Dec 22, 2026)

How chopping works in the game, from his screenshots. Modeling must support this flow (Studio-phase systems later; the MODELS must be built so the flow works).

1. **Saw the standing tree** (`sawing-oak.png`): player saws the trunk with a saw; the tree has a health bar (Oak 9/15 in the shot). The trunk is a straight, slightly tapered trunk with visible wood detail.
2. **Tree falls** (`felled-tree-wide.png`): the whole tree topples — trunk + canopy lying on the ground, next to a straight log already on the ground.
3. **It splits into pieces** (`felled-split-pieces.png` + `log-pieces.png`): the fallen tree becomes SEPARATE pieces:
   - **Straight logs** — uniform straight cylinders, flat circular cut ends showing wood rings, dark-brown bark sides (`log-pieces.png` — this is what "broken pieces" look like). The trunk splits at the breakpoints into 3–4 of these, sized to fit a truck bed.
   - **Branch pieces** — smaller bent/angled dark pieces (branches become their own pieces too).
   - INCOME +24 popup in the shot — selling happens later; not a modeling concern.
4. **Saw the fallen log further** (`sawing-log-further.png`): the player can saw a fallen straight log again — red cut line shows where the saw cuts. So each straight log piece is itself sawn-able into smaller pieces.

## Rules for the models

- Standing trunk: slight taper (base thickest), visible saw breakpoints (ring/notch at each split height). The breakpoints are exactly where the trunk separates into the straight logs.
- Chopped pieces are STRAIGHT logs — uniform diameter, flat cut ends with wood rings — NOT tapered trunk chunks, NOT a different type/shape.
- Branches are separate meshes/pieces so they can split off as their own pieces.
- BRANCH PIECES ARE DEBRIS — the player CANNOT pick them up; they stay on the ground. Only the straight logs are pickupable and hauled to the truck. So model branches clearly smaller than the logs, with no carry affordance and no need to size them for the truck bed; the straight logs are the haulable product and MUST fit the truck bed.
- FEW BRANCH PIECES ONLY — no matter how many branches a tree has, chopping drops just a FEW branch pieces (think 2–4), capped, NOT one piece per branch. Do not build the split to shed a branch piece per branch.
- Trunk detail reference: `trunk-detail.png` / `oak-trunk-detail-center.png` / `oak-trunk-detail-left-base.png` — stacked tapered segments with seam at each joint + vertical bark striations.

5. **Haul it** (`truck-loading.png`): drag the straight log to the truck and drop it in the bed — "Load log" prompt (F), bed highlighted, E/Q to rotate the log. The log is a straight uniform Oak log with a flat cut end. Log pieces must be sized to fit the truck bed (the 3–4 pieces per tree from step 3).

- **Small branches are NOT pickupable** (Dec 22 ~11:42am): the small branch pieces are just debris left on the ground. Only the straight logs get picked up and hauled. Branches stay clearly smaller than logs and need no truck-bed sizing or carry design.

- **Few branch drops only** (Dec 22 ~11:42am): even a very branchy tree only drops a FEW branch pieces when chopped — capped at a small number (2–4), never one per branch.

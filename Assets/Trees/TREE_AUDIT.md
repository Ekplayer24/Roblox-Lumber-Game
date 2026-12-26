# Tree audit (2026-12-26)

## Result: 0 loose pieces at 0.05 studs across the 17 types
The earlier session's recount (0.05-stud tolerance, .blend and FBX) reports 0 loose for all 17 types. **Overwood and Golden need no fix.** Their flagged pieces are single 2-triangle canopy leaves within 0.05 studs of a neighbouring piece, not floating. Leaf-by-leaf check and highlight render: OverwoodTree and GoldenSparse (1,174 and 154 flagged at 0.02, both 0 at 0.05). The other Overwood and Golden models rest on the 0.05 recount.

The table's loose counts use a stricter 0.02-stud test. A piece counts as attached if it intersects, or has a vertex within 0.02 studs of, a chain of pieces reaching the ground (z < 0.15). "Gap" is the distance back to that attached set, **not** the size of the break: one break over 0.02 cuts off a whole clump, so its far leaves show large values. FelledLeaves ground litter is excluded.

| Type | Models fixed | Largest mesh tris | Audit commit(s) | Loose (>0.02) | Gap >0.15 | Max gap (studs) |
|---|---|---|---|---|---|---|
| AmurCork | 8 of 8 | 8,538 (AmurCorkWinter_Canopy, AmurCorkWinter) | d76570e, 6ef6f82 | 0 | 0 | 0 |
| Ash | 8 of 8 | 8,530 (AshWinter_Canopy, AshWinter) | f2daca7, d032a14 | 27 | 0 | 0.042 |
| Birch | 8 of 8 | 9,556 (BirchWinter_Canopy, BirchWinter) | 7fde7e3, 6ef6f82 | 29 | 0 | 0.105 |
| Cedar | 1 of 8 | 7,620 (Cedar_Canopy, CedarTree) | 6ef6f82 | 0 | 0 | 0 |
| DeadSnag | 1 of 9 | 534 (DeadSnagWinter_Branches, DeadSnagWinter) | de61747 | 0 | 0 | 0 |
| Golden | 8 of 8 | 9,886 (GoldenWinter_Canopy, GoldenWinter) | 83cf180 | 803 | 298 | 0.688 |
| Hardwood | 8 of 8 | 9,098 (HardwoodWinter_Canopy, HardwoodWinter) | d76570e, 6ef6f82 | 13 | 0 | 0.085 |
| Jacaranda | 8 of 8 | 9,812 (JacarandaWide_Canopy, JacarandaWide) | a325f74, bd60449 | 197 | 20 | 0.582 |
| Oak | 8 of 8 | 10,422 (OakWide_Canopy, OakWide) | 99feeac, 6ef6f82 | 2 | 0 | 0.045 |
| Osakazuki | 8 of 8 | 8,548 (OsakazukiWinter_Canopy, OsakazukiWinter) | d76570e, 6ef6f82 | 3 | 0 | 0.077 |
| Overwood | 8 of 8 | 10,704 (OverwoodWide_Canopy, OverwoodWide) | d6c7fab | 6,427 | 3,441 | 1.723 |
| PineLarge | 8 of 8 | 8,796 (PineLargeTall_Canopy, PineLargeTall) | f2daca7, d032a14 | 38 | 0 | 0.052 |
| PineMedium | 8 of 9 | 11,376 (PineMedium_Canopy, PineMediumTree_LeafC) | de61747 | 22 | 0 | 0.041 |
| PineSmall | 6 of 8 | 12,012 (PineSmallWide_Canopy, PineSmallWide) | 73ef3fb, 6ef6f82 | 49 | 0 | 0.144 |
| Redwood | 8 of 8 | 9,468 (RedwoodTall_Canopy, RedwoodTall) | a325f74, c8e9b71 | 106 | 32 | 0.445 |
| Sakura | 8 of 8 | 9,578 (SakuraWinter_Canopy, SakuraWinter) | de61747, 49975b6, b035aed | 26 | 0 | 0.058 |
| ShumardOak | 8 of 8 | 10,422 (ShumardOakWide_Canopy, ShumardOakWide) | f2daca7, d032a14 | 1 | 0 | 0.042 |

Totals: 120 models fixed, 7,743 loose pieces at 0.02, of which 3,791 have gaps over 0.15 studs. Models fixed counts .blend files changed in the audit commits. The commit holding this file adds a further trunk fix to BirchFelled, PineLargeFelled and PineMediumFelled.

## Three Felled trunk fixes
In each, one trunk piece went from loose to attached; triangle counts are unchanged. Preview renders are pixel-identical to before (the pieces are not visibly different from that camera). Still loose: BirchFelled 2 trunk pieces (max 0.049), PineLargeFelled 4 canopy (max 0.046), PineMediumFelled 1 canopy (0.025).

## Pine Small largest mesh
**12,012 tris is correct:** PineSmallWide_Canopy in PineSmall/PineSmallWide.blend. 10,010 is PineSmallTall_Canopy, the second largest. Both are under the 20k cap.

## Import notes
1. **Before pushing:** pull origin/main (4e46a09) in GitHub Desktop first, then push the local commits. No file is changed on both sides, so no merge conflicts are expected.
2. **Orientation:** check each model's up axis and facing in Studio after import. Intended export: selected objects, apply transforms, FBX Units Scale, -Z forward, Y up. FBX files were not re-imported or checked in this pass.
3. **Previews differ from in-game:** judge color, shading and small gaps in Studio, not from the preview PNGs.
4. **Loose pieces:** no fix needed for Overwood or Golden. The flagged pieces are single 2-triangle canopy leaves within 0.05 studs, not floating (see Result).
5. **Scale:** 1 Blender unit = 1 stud, origin at base center. No mesh object has unapplied rotation or scale.
6. **Tri counts:** all meshes are under 20k; some exceed the ~10k aim.
7. **RainbowTree (18th folder, not one of the 17 types): fixed.** 30 loose leaf pieces at 0.05 studs (54 at 0.02) were moved until attached, by at most 0.183 studs. Final loose count at 0.05: 0, in both .blend and FBX. Geometry is otherwise unchanged, as are UVs, materials and glow. Largest mesh 1,612 tris. The FBX keeps its original export settings (transform baking off, face smoothing). PineMedium also holds an extra file, PineMediumTree_LeafC.blend.

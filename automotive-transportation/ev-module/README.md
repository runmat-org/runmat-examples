# An EV battery module: tray, cells, monitor board and mounting brackets

This example is a generic 12-cell EV battery module built from RunMat parts, an assembly, a
circuit and a bracket kept as a project of its own. A cast aluminium tray, 600 x 350 x 120 mm,
carries the cell stack on a thermal gap pad and stands on four feet. A flat lid bolts to the
walls, and a 12-cell monitor board with passive balancing sits on top. Four steel L-brackets,
one under each foot, bolt the module to the vehicle's side rails.

The same parts and named faces feed the module's static, modal and thermal studies:
`module/module_study.assembly` is the study geometry, exported to `geometry/module_study.step`.

## Files

| File | What it is |
| --- | --- |
| `module/ev_module.assembly` | The module: tray, pad, cells, lid, board and four brackets, held by fasten mates |
| `module/tray.part` | The cast tray: 10 mm floor (the cold-plate base), 8 mm walls, four feet with two M6 holes each |
| `module/gap_pad.part` | The 4 mm thermal gap pad under the cells |
| `module/cell_stack.part` | The 12 cells as one 550 x 300 x 100 mm block |
| `module/lid.part` | The 3 mm lid, with six M5 holes on the wall centre lines |
| `module/bms/bms.circuit` | The monitor board: 12-cell monitor with balancing, sense filters, harness and daisy-chain headers |
| `module/bms/bms.circuit.layout` | The board, 220 x 120 mm, two layers, with four M3 mounting holes |
| `module/bms/bms_parts.module` | The board's generic parts |
| `module/module_study.assembly` | Tray, pad and cells as the studies see them |
| `materials.module` | Cast and sheet aluminium, the homogenized cell block, the gap pad and FR-4 |
| `bracket/` | The mounting bracket, a project of its own (`runmat.toml`, `l_bracket.part`, `materials.module`) |
| `geometry/module_study.step` | The study geometry, exported from `module_study.assembly` |
| `geometry/l_bracket.step` | The bracket, exported from `bracket/l_bracket.part` |
| `DESIGN-NOTES.md` | Sizes, masses, the named regions and the hand checks for each study |

## Parts as libraries

The module imports the bracket by its folder:

```
import { l_bracket } from "../bracket"
```

`bracket/` has its own `runmat.toml`, so it opens, checks and exports on its own. Its `thickness`
input (6 mm by default) sets the bracket's strength; an 8 mm bracket builds from the same file.
A change to the bracket reaches every module that imports it.

## Re-exporting the study geometry

After changing a part, export the STEP files again:

```
runmat design export module/module_study.assembly --format step --out geometry
runmat design export bracket/l_bracket.part --format step --out geometry
```

## Related examples

- [Battery cell equivalent circuit](../cell-model): a one-RC cell model fitted to a pulse test.
- [Module temperatures](../module-temperature): a lumped thermal model of a 12-cell module over
  three US06 drive cycles.
- [Drive-cycle energy](../drive-cycle): battery power and range of an EV over the EPA urban cycle.

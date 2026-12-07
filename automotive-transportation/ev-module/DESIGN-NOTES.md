# Design notes

All numbers are generic textbook values for a 12-cell prismatic module, not any product's.

## Layout and coordinates

The tray's origin is the centre of its underside; x runs along the cell stack, y across it and z
up. The feet's undersides and the brackets' seats lie on z = 0.

| Item | Size (mm) | Position |
| --- | --- | --- |
| Tray | 600 x 350 x 120, floor 10, walls 8 | origin |
| Feet | 50 x 50 x 10, four | centres at x = +/-240, y = +/-200 |
| Foot bolt holes | 6.6 (M6), two per foot | x = +/-240 +/- 10, y = +/-193 |
| Gap pad | 556 x 306 x 4 | z = 10 to 14 |
| Cell stack | 550 x 300 x 100 (12 cells of 44 mm with spacers) | z = 14 to 114 |
| Lid | 600 x 350 x 3, six M5 holes on y = +/-171 | z = 120 to 123 |
| Monitor board | 220 x 120 x 1.6 | 10 mm over the lid |
| Brackets | 60 x 40 x 50, 6 mm (8 mm also builds) | seat under each foot, upright 60 mm out from the wall |

The cell stack clears the walls by 17 mm on every side and the lid by 6 mm. No two solids are
closer than 2 mm without touching (the 8 mm bracket's upright to its foot).

## Masses

| Part | Volume | Material | Mass |
| --- | --- | --- | --- |
| Tray | 3.84e6 mm^3 | cast aluminium A356-T6, 2680 kg/m^3 | 10.30 kg |
| Gap pad | 6.81e5 mm^3 | silicone gap pad, 3100 kg/m^3 | 2.11 kg |
| Cell stack | 1.65e7 mm^3 | homogenized cells, 2180 kg/m^3 | 35.97 kg |
| Study total (tray, pad, cells) | | | 48.38 kg |
| Lid | 6.30e5 mm^3 | sheet aluminium 5052, 2680 kg/m^3 | 1.69 kg |

The study set's centre of mass is 54.6 mm above the feet's undersides.

## Study geometry and named regions

`geometry/module_study.step` (from `module/module_study.assembly`):

| Name | Kind | What it is |
| --- | --- | --- |
| `base` | solid | the tray, feet included |
| `pad` | solid | the gap pad |
| `cells` | solid | the cell stack |
| `feet_bolts` | faces (8) | the foot bolt bores, where the module is held |
| `cell_footprints` | face | the cells' underside, on the pad |
| `walls` | faces (4) | the tray's four outer walls, for convection |

`geometry/l_bracket.step` (from `bracket/l_bracket.part`):

| Name | Kind | What it is |
| --- | --- | --- |
| `l_bracket` | solid | the bracket |
| `seat` | face | the base's top face, under the module's foot |
| `post_face` | face | the upright's back face, bolted to the rail |

The tray, pad and cells touch face to face, so a study that reads them with shared interfaces
bonds them. Read the faces by name (`select name "feet_bolts"`), and re-export the STEP after
changing a part.

## Hand checks

### Static: 1 g down plus 3 g lateral, held at the feet

The study set weighs 48.38 x 9.81 = 474.6 N. The 3 g lateral load acts across the module (along
y), the direction with the shorter foot base:

- Lateral force 3 x 474.6 = 1423.9 N, 356.0 N of shear per foot.
- Vertical 474.6 N, 118.7 N per foot.
- The lateral load at the 54.6 mm centre of mass tips the module by 1423.9 x 0.0546 = 77.7 N m.
  The bolt lines are 386 mm apart, so each side's pair of feet gains or loses 77.7 / 0.386 =
  201.4 N, 100.7 N per foot.
- Feet on the side the load pushes toward: 118.7 + 100.7 = 219.4 N down; the others
  118.7 - 100.7 = 18.0 N down. No foot lifts.

As body forces (density x acceleration), 1 g is 26.29 kN/m^3 in the tray, 30.41 kN/m^3 in the pad
and 21.39 kN/m^3 in the cells; 3 g is three times each. The four feet's reactions must add up to
[0, -1423.9, 474.6] N.

Bracket: the worst bracket carries 219.4 N down and 356.0 N sideways from its foot.

### Modal: the module on its mounts

The gap pad is the soft layer, so the first modes are the cell stack moving on it as a rigid
block:

- Sliding on the pad: G = E / (2 (1 + nu)) = 5 / 2.9 = 1.72 MPa, k = G A / t = 1.72e6 x 0.165 /
  0.004 = 7.11e7 N/m, f = sqrt(k / m) / (2 pi) = sqrt(7.11e7 / 35.97) / (2 pi) = 224 Hz, along x
  and along y.
- Bouncing on the pad: k = E A / t = 2.06e8 N/m, f = 381 Hz. A bonded thin layer at nu = 0.45 is
  stiffer in compression than E alone, so the study's value should come out above this.
- The empty floor as a simply supported plate between the walls (584 x 334 mm, 10 mm):
  f = (pi / 2) (1 / a^2 + 1 / b^2) sqrt(D / (rho h)) = 297 Hz, with D = 6.77 kN m.

Expect the first modes near 220 Hz (the stack sliding on the pad), then the floor and the
bouncing mode between 300 and 450 Hz.

### Steady thermal: cell heat into the floor, convection on the walls

Take 5 W per cell, 60 W for the module, generated in the cell block: 60 / 0.0165 = 3636 W/m^3.

- Through the cell block's height (bottom cooled, top insulated): q H^2 / (2 k) = 3636 x 0.1^2 /
  (2 x 15) = 1.2 K.
- Through the pad: t / (k A) = 0.004 / (3 x 0.165) = 0.0081 K/W, 0.5 K.
- Up the walls from the floor: about 0.06 m of 8 mm wall all round, 0.06 / (151 x 0.0149) =
  0.027 K/W, 1.6 K.
- From the walls to air: 0.226 m^2 of outer wall. At h = 25 W/m^2/K, 60 / (25 x 0.226) = 10.6 K;
  at h = 10 W/m^2/K (still air), 26.5 K.

At 25 C air and h = 25 W/m^2/K the cells' tops run about 25 + 10.6 + 1.6 + 0.5 + 1.2 = 39 C. With
a coolant on the floor's underside (the cold-plate case, for example 400 W/m^2/K over its
0.21 m^2), the floor's own path is 0.012 K/W and carries most of the heat instead.

## Monitor board

- 12 cell taps on a 13-way header (C0 is the stack's negative end and the board's ground).
- Each tap reaches the monitor through a 39 ohm resistor, with 100 nF across each cell's pair of
  sense lines: a corner of 1 / (2 pi x 78 x 100e-9) = 20 kHz.
- Balancing: the monitor's internal switch for cell n connects its two sense pins, so the cell
  bleeds through its two 39 ohm filter resistors: 3.7 / 78 = 47 mA at 3.7 V, 0.09 W in each
  1206 resistor, about a third of its 0.25 W rating.
- Two thermistor inputs with 10 kohm pull-ups, and a two-wire isolated daisy chain to the pack
  controller.
- The monitor runs from the stack's top (12 x 4.2 = 50.4 V at full charge) through 100 ohm and
  1 uF rated 100 V.

## Simplifications

- The cells are one homogenized block. Its conductivity (15 W/m/K) is the in-plane value of a
  cell; through the electrode layers it is nearer 1 W/m/K.
- The lid's bolts thread into the walls; the tapped holes are left out of the tray, so the
  study mesh stays coarse.
- The bracket carries its own steel in `bracket/materials.module`, so the bracket project stands
  on its own.

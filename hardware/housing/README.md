# Housing

Six 3D-printed parts. The numbers are those of the exploded view in [assembly](../../docs/assembly.md).

| No. | Part | STEP | STL | Size (mm) |
|---|---|---|---|---|
| 1 | Shroud | [shroud.step](step/shroud.step) | [shroud.stl](stl/shroud.stl) | 21.6 × 40.0 × 40.0 |
| 2 | LED tray (45°) | [led_tray.step](step/led_tray.step) | [led_tray.stl](stl/led_tray.stl) | 5.7 × 36.8 × 34.6 |
| 4 | Twist key (an assembly tool) | [twist_key.step](step/twist_key.step) | [twist_key.stl](stl/twist_key.stl) | 17.9 × 32.0 × 32.0 |
| 6 | Body | [body.step](step/body.step) | [body.stl](stl/body.stl) | 162.6 × 43.9 × 43.9 |
| 8 | Sled | [sled.step](step/sled.step) | [sled.stl](stl/sled.stl) | 147.0 × 37.5 × 7.6 |
| 9 | Rear cover | [rear_cover.step](step/rear_cover.step) | [rear_cover.stl](stl/rear_cover.stl) | 58.6 × 43.9 × 42.2 |

Size: the extent of each file along its x, y and z axes.

## Files

| File | Contents |
|---|---|
| `opentone_housing.f3d` | The Autodesk Fusion design with all six parts and a plain copy of the main board's outline for checking the fit |
| `step/` | In millimetres, for opening and changing the parts in any CAD software: one solid per file, except `body.step` (see the notes) |
| `stl/` | Binary STL in millimetres, for slicing |

## Notes

- The five parts of the device share one coordinate system: imported together, they sit where they are in the
  assembled device, with the device axis along x and the skin end at +x. The twist key has its own coordinates.
- The STL files are not oriented for printing; place each part on the print bed in the slicer.
- Body: at its front end, four small features on the inner wall, 90° apart, are each joined to the wall only along
  a 1.45 mm edge. `body.step` therefore holds five solids, the body and these four, and `body.stl` has four
  non-manifold edges.

## Printing

The parts of the unit used in the validation study were printed in black PLA+. Print the LED tray and the shroud with
a 0.2 mm nozzle; the body can be printed with a 0.4 mm nozzle.

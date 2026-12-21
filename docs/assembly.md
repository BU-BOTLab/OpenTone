# Assembly

<p align="center">
  <img src="../assets/images/exploded-view.png" alt="Exploded view of OpenTone with numbered parts" width="820">
</p>

| No. | Part | Where it comes from |
|---|---|---|
| 1 | Shroud | 3D printed ([housing](../hardware/housing/README.md)) |
| 2 | LED tray (45°) | 3D printed |
| 3 | White LED | [bill of materials](../hardware/bom/README.md) |
| 4 | Twist key (an assembly tool) | 3D printed |
| 5 | Optics board (photodiode) | [electronics](../hardware/electronics/optics-board/README.md) |
| 6 | Body | 3D printed |
| 7 | Main board | [electronics](../hardware/electronics/main-board/README.md) |
| 8 | Sled | 3D printed |
| 9 | Rear cover | 3D printed |
| 10 | OLED display | [bill of materials](../hardware/bom/README.md) |

The pictures and the video are renders of the CAD model. Wires, screws and velvet are left out, and the display is
drawn as a plain block.

## Video

[assembly.mp4](../assets/video/assembly.mp4) (28 s, no sound): the LED into the tray, the tray into the shroud and
the turn with the twist key; the main board onto the sled, the optics board, the sled into the body, the display and
the rear cover; the shroud onto the body.

## Optics

<p align="center">
  <img src="../assets/images/optics-cross-section.png" alt="Cross-section of the optics: white LED at 45 degrees, photodiode at 0 degrees, aperture" width="820">
</p>

The white LED in the tray lights the skin at 45°. The RGB photodiode on the optics board looks straight down the
device axis (0°) through the aperture. The angles in this drawing come from the CAD model, not from a
measurement of a built device.

The LED is fixed in its socket in the tray with epoxy or gel super glue. Its two wires, 30 AWG, are soldered to the
LED pads on the back of the optics board. The four pads are two pairs: the two beside the silkscreen mark K are the
LED's cathode, the other two its anode. Check the polarity of the LED and of the pads with a multimeter before
soldering.

## Power

The device runs on a 6 V, 1 A wall adapter. The battery holder BT2 of the main board is not fitted: a barrel jack
with screw terminals is wired to its + and − pads. The jack sits in the hole at the back of the housing, where
friction holds it. It takes the adapter's plug, which is 5.5 × 2.5 mm and sold as compatible with 5.5 × 2.1 mm
jacks. The plug is centre positive, so the jack's centre contact goes to the + pad. The adapter and the jack are in
the [bill of materials](../hardware/bom/README.md).

## Tools and materials

- A soldering iron with a fine tip, solder and flux, and tweezers, for parts down to size 0603
- A multimeter
- A craft knife, to cut two tracks of the main board (step 1)
- A fine saw or a board cutter, to cut the optics panel apart
- A 3D printer with a 0.2 mm nozzle for the LED tray and the shroud ([housing](../hardware/housing/README.md#printing))
- A 2.5 mm hex key for the M3 screws, a small flat screwdriver for the jack's screw terminals, and a wire stripper
- A computer, to load the firmware ([programming](programming.md))
- The parts in [`other_parts.csv`](../hardware/bom/other_parts.csv): filament, screws and nuts, glue, 30 AWG wire,
  wire for the barrel jack, the power adapter and barrel jack, the programmer and the USB-serial cable

## Steps

1. **Boards.** Have both boards made from the Gerber and drill files in the `fabrication` folders of the
   [main board](../hardware/electronics/main-board/README.md) and the
   [optics board](../hardware/electronics/optics-board/README.md). Fit the parts in the
   [bill of materials](../hardware/bom/README.md); its notes say where a part differs from the design files. The
   design interchanges SDA and SCL, the display's two I²C lines: on the back of the main board, cut the tracks that
   run from pins 27 and 28 of the microcontroller to their vias, and solder wires that join pin 27 to the via of the
   pin-28 track and pin 28 to the via of the pin-27 track. Cut the optics panel apart along its silkscreen lines; on
   one board fit the header and the photodiode, and leave the capacitor's pads empty. No board has been made from
   the optics board's files ([revision 1.1](../hardware/electronics/optics-board/README.md#revision-11)). Wire the
   barrel jack to the + and − pads of BT2 ([power](#power)).
2. **Firmware.** Load the firmware before closing the device: [programming](programming.md).
3. **Optics.** Glue the white LED into its socket in the LED tray, put the tray into the shroud, and turn it into
   place with the twist key.
4. **Electronics.** Put the main board onto the sled and plug the optics board into J2, pin 1 to pin 1 (both are
   marked on the silkscreen). Connect the display to J1, the Qwiic socket (labelled J4 on the board), with the Qwiic
   cable, and slide the sled into the body. Fit the display with two M3 × 6 mm screws and two M3 nuts. Fit the rear
   cover and close the housing with one M3 × 12 mm screw and one M3 nut. The housing has an opening for the
   USB-serial cable, which plugs into J3.
5. **Shroud.** Fit the shroud onto the body.

Then check the device: [checking a new build](checking-a-new-build.md).

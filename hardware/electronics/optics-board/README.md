# Optics board, revision 1.1

A panel of 60.0 × 14.0 mm, two copper layers, 1.6 mm thick. It holds four identical boards of 10 × 14 mm side by
side, with a blank piece at each end. The panel has no scored or milled lines between the boards: silkscreen lines on
the front mark where to cut it apart by hand. A device needs one board.

| File | Contents |
|---|---|
| `schematic.pdf` | The schematic |
| `colorimeter-optic.kicad_pro` | KiCad 8 project |
| `colorimeter-optic.kicad_sch` | Schematic |
| `colorimeter-optic.kicad_pcb` | Layout |
| `fabrication/optics-board-rev1.1-gerbers.zip` | Gerber and drill files |

The parts are listed in [`optics_board.csv`](../../bom/optics_board.csv).

## The board

On the front are the 2 × 4 header and the pads of a capacitor. On the back are the RGB photodiode, at the centre of
the board, four pads for the white LED's wires, and an unconnected pad between them.

On the unit used in the validation study, the header and the photodiode are fitted and the capacitor's pads are
left empty. The white LED sits in the printed LED tray, and its two wires are soldered to the LED pads. The four LED
pads are two pairs: the two beside the silkscreen mark K are the LED's cathode, the other two its anode. Check the
polarity of the LED and of the pads with a multimeter before soldering.

The header plugs into J2 of the main board ([pins](../README.md#connector-between-the-boards)).

## Revision 1.1

The optics board of the unit used in the validation study had the photodiode at the centre of the board, as this
layout has. The layout file of that board no longer exists, so this layout was drawn again from revision 1.0, in
which the photodiode was 2.69 mm off centre. The positions of the LED pads and of the capacitor, and the course of
the tracks, are those of the new drawing. The layout passes KiCad's design-rule check with the rules of the project.
No board has been made from this file.

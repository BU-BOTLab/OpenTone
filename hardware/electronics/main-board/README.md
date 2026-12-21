# Main board, revision 1.1

153.0 × 30.5 mm, four copper layers of 35 µm, 1.6 mm thick. Smallest hole 0.28 mm, narrowest track 0.18 mm.

| File | Contents |
|---|---|
| `schematic.pdf` | The schematic, four pages |
| `colorimeter-v1.1.kicad_pro` | KiCad 8 project |
| `colorimeter-v1.1.kicad_sch` | Schematic |
| `tia.kicad_sch` | Amplifier sheet of the schematic, used once for each color channel |
| `colorimeter-v1.1.kicad_pcb` | Layout |
| `colorimeter-v1.1-Edge_Cuts.dxf` | Board outline |
| `fabrication/main-board-rev1.1-gerbers.zip` | Gerber and drill files |

The parts are listed in [`main_board.csv`](../../bom/main_board.csv).

## Amplifier

Each color channel has a transimpedance first stage and an inverting second stage.

| Parts (blue, red, green) | Function | Value |
|---|---|---|
| R11, R15, R19 | First-stage feedback | 5.1 MΩ |
| C10, C15, C20 | First-stage feedback capacitor | 1 nF |
| R12, R16, R20 | Second-stage input | 10 kΩ |
| R14, R18, R22 | Second-stage feedback | 100 kΩ |

The first-stage time constant is 5.1 MΩ × 1 nF = 5.1 ms.

## Buttons

The two push buttons are SW2 and SW3 on the board. The firmware and the guide call them SW1 and SW2, after their
signals in the schematic ([programming](../../../docs/programming.md#the-buttons)).

# Electronics

OpenTone has two circuit boards, drawn in KiCad 8. The files open in KiCad 8 or later.

| Folder | Board |
|---|---|
| [`main-board`](main-board/README.md) | Main board, revision 1.1: LED drive, amplifiers, analog-to-digital converter, microcontroller, connectors and power |
| [`optics-board`](optics-board/README.md) | Optics board, revision 1.1: the RGB photodiode and the pads for the white LED |

The parts of both boards are in the [bill of materials](../bom/README.md).

## Signal path

The microcontroller (ATmega328P) sets the drive of the white LED through a 12-bit digital-to-analog converter
(MCP4922). Each of the photodiode's three outputs passes through a transimpedance stage and an inverting stage on the
main board to a 12-bit analog-to-digital converter (MCP3204): blue on channel 0, red on channel 1, green on channel 2.
Channel 3 is not used. The converter's reference is the 5 V supply.

## Connector between the boards

The 2 × 4 header of the optics board plugs into J2 of the main board, a female socket, pin 1 to pin 1 (both boards
mark pin 1 on their silkscreen). Both schematics give the eight pins the same signals:

| Pin | Signal |
|---|---|
| 1 | Photodiode cathode (+5 V) |
| 2 | Photodiode green |
| 3 | Photodiode red |
| 4 | Photodiode blue |
| 5, 6 | Ground |
| 7 | LED anode |
| 8 | LED cathode |

## 3D models

The schematic and layout files contain every symbol and footprint, so both designs open and can be fabricated as
they are. Most parts use the 3D models of KiCad's standard library, which KiCad's 3D view shows. The models of the
other parts are not included: J1, J2, J3, S2, SW2, SW3, BZ1, U1 and BT2 on the main board, and the photodiode and
the LED on the optics board.

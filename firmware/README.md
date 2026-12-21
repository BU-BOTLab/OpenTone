# Firmware

Two Arduino sketches for the ATmega328P on the main board.

| Folder | Firmware |
|---|---|
| `opentone/` | For general use. Shows ITA on the display, computed on the device from a white and a dark reference that it stores |
| `opentone_study/` | The firmware of the validation study. Sends the readings; ITA is computed on a computer |

Each folder holds its sketch and the drivers it compiles with:

| File | Contents |
|---|---|
| `opentone.ino`, `opentone_study.ino` | The sketches |
| `MCP320x.cpp`, `MCP320x.h` | In `opentone_study` only: driver for the MCP3204 analog-to-digital converter, by Rom3oDelta7, under the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 license. `opentone` reads the converter with a function of its own |
| `MCP4922.cpp`, `MCP4922.h` | Driver for the MCP4922 digital-to-analog converter, by Helge Nodland, in the public domain |

The drivers are unchanged and keep their authors' notices.

## How both take a reading

A reading is five cycles of the white LED switched on and off. In each cycle, every channel is averaged over 50
scans in 100 ms with the LED on, then with it off, and the cycle gives the difference; averaging over 100 ms cancels
mains interference at 50 and 60 Hz. The display counts the cycles, "Reading 1" to "Reading 5". Both sketches send at
250000 baud.

## How they differ

| | `opentone` | `opentone_study` |
|---|---|---|
| ITA | Computed on the device with the color correction matrix in [calibration](../calibration/README.md); shown on the display with its category, and sent | Not computed: the display shows `ITA:GUI` and the line sent ends in `ITA=NA` |
| White and dark references | Taken from the device's menu and stored in the device | Taken with the study's [acquisition app](../acquisition/README.md#the-validation-study-opentone_app) and stored in its file |
| Analog-to-digital converter | Read by a function of the sketch, the same transaction as the driver's | Read with the MCP320x driver |
| Channel scales | None | A menu sets a scale for each channel; the validation study left them at 1.000 ([programming](../docs/programming.md#the-study-firmware)) |
| After switching on | Ready at once | The display stays blank for 5 s |
| SD above 4 counts | "!" after the SD on the display | No mark on the display; the acquisition app flags it |

`opentone_study` is the firmware that ran in the validation study, apart from its name on the start-up screen and in
the first line it sends. In that study ITA was computed on a computer, for each reading with the references nearest
to it in time. `opentone` computes ITA for each reading with the references stored at that moment.

## To compile

Both sketches compile with the MiniCore board package (version 3.1.1; ATmega328P, internal 8 MHz clock) and these
libraries:

| Library | Version |
|---|---|
| Adafruit GFX Library | 1.12.1 |
| Adafruit SSD1306 | 2.5.14 |
| Adafruit BusIO, needed by the two above | 1.17.1 |

`SPI`, `Wire` and `EEPROM` come with the board package.

Loading a sketch: [programming](../docs/programming.md). Using the device: [references](../docs/references.md) and
[taking a reading](../docs/taking-a-reading.md). What it sends: [serial data format](../docs/serial-format.md).

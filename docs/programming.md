# Programming

There are two sketches in [`firmware`](../firmware/README.md): `opentone`, for general use, and `opentone_study`, the
firmware of the validation study. They are loaded in the same way.

## Software

1. Install the Arduino IDE.
2. Install the MiniCore board package, which supports the ATmega328P with its internal 8 MHz clock.
3. Install the libraries listed in [firmware](../firmware/README.md): Adafruit GFX Library, Adafruit SSD1306 and
   Adafruit BusIO.
4. Open `opentone.ino` (or `opentone_study.ino`). The drivers in the same folder compile with it.

## Loading the firmware

The firmware is loaded through the 6-pin programming header J4 of the main board with a USBtinyISP programmer and a
6-pin cable. J4 is labelled J1 on the board. While it is connected, the programmer powers the board.

1. In the Tools menu of the Arduino IDE, set:

   | Setting | Value |
   |---|---|
   | Board | MiniCore, ATmega328 |
   | Clock | Internal 8 MHz |
   | BOD | 2.7 V |
   | Bootloader | Yes (UART0) |
   | Variant | 328P / 328PA |
   | Compiler LTO | LTO enabled |
   | Programmer | USBtinyISP |

2. Once on a new chip, choose **Tools > Burn Bootloader**. It sets the chip to its internal 8 MHz clock.
3. Choose **Sketch > Upload Using Programmer**.

If the upload stops at 99% with a message such as `expected 128, got -138`, change `PAGE_FILL_BYTES` in
`opentone.ino` by about 60 and upload again. With this programmer an upload can stop on the last 128-byte page of the
program when that page is nearly empty; the number moves the end of the program. `opentone_study.ino` has no such
setting.

## First start

Disconnect the programmer, connect the 6 V adapter and switch the device on. Do not test the device's readings while
the programmer powers it: that is not the 6 V supply. The display shows the start screen:

```
OpenTone v1.0
SW1: take a reading
No refs: hold SW2
```

The next step is to take the white and dark references: [references](references.md).

To see what the device sends, connect the USB-serial cable to header J3 and open a serial monitor at **250000 baud**
([serial data format](serial-format.md)). If the serial monitor shows the first lines but the display stays blank,
check the display's cable and the two rewired tracks of step 1 of the [assembly](assembly.md#steps).

## The buttons

The firmware and this guide call the two push buttons SW1 and SW2. On the board and in the parts list they are SW2
and SW3:

| Button | On the board | Where |
|---|---|---|
| SW1 | SW2 | The button nearer the power switch |
| SW2 | SW3 | The button nearer the aperture |

## The study firmware

`opentone_study` starts differently: its display stays blank for 5 s after switching on, and then shows its start-up
screen. It has no references menu; the references are taken with the study's
[acquisition app](../acquisition/README.md#the-validation-study-opentone_app). Instead it has a menu of channel scales, which multiply the readings.
The validation study left the scales at 1.000.

The scale menu opens when SW1 or SW2 is pressed within 5 s of switching on, or when SW2 is held for 1 s on the
start-up screen. The button that opens it also acts in it: SW2 moves the menu on to "Green Calibration", and SW1,
once released, opens "Adjust Red scale". To leave a channel, press both buttons at the same moment; one button alone
changes the scale by 0.001. The result screen shows the scales to two decimals, so check the serial line, which
should read `SCALE_R=1.000, SCALE_G=1.000, SCALE_B=1.000`; "Reset All Scales" sets them back.

| Button | In the menu | When adjusting a channel |
|---|---|---|
| SW2 | Next item: Red Calibration, Green Calibration, Blue Calibration, Reset All Scales, Save & Exit | Decrease the scale (larger steps while held) |
| SW1 | Select the item | Increase the scale (larger steps while held) |
| SW1 and SW2 together | | Back to the menu |

"Save & Exit" and "Reset All Scales" (which sets all three to 1.000) store the scales in the device.

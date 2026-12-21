# White and dark references

Every reading is normalized to a white and a dark reference reading taken with the same unit on the same day. The white reference sets the scale of each channel. The dark reference is the
reading of a surface that returns almost no light; it is subtracted from the reading and from the white reference.

| Reference | Target used in the validation study |
|---|---|
| White | PTFE (polytetrafluoroethylene) puck, 50.8 mm (2 in) in diameter, 12.7 mm (0.5 in) thick (McMaster-Carr 8596K113) |
| Dark | Black self-adhesive velvet fabric |

The calibration was fitted to readings normalized with these two targets. Another white or dark material changes the
normalized values, and so the ITA.

## When

Measure the references at the start of each day of measurements, and then after every two participants or about
every 30 minutes. In the validation study, the median time from a reading to its nearest reference was 10.4 minutes; 11% of
readings were more than 30 minutes from one, and the longest gap was 59 minutes.

## How, on the device

With the `opentone` firmware the device takes and stores the references itself. SW1 is the button nearer the power
switch, SW2 the one nearer the aperture ([the buttons](programming.md#the-buttons)).

1. On the start screen, hold SW2 for 1 s. The menu opens at "White reference".
2. Press SW1. Place the device on the PTFE puck and press SW1 again. The device takes a reading, stores it and shows
   "White ref saved" with its counts.
3. The menu moves to "Dark reference". Press SW1, place the device on the velvet, and press SW1 again.
4. The menu moves to "Exit". Press SW1.

In the menu, SW2 moves to the next item, and in step 2 or 3 it cancels; after a reference is taken or cancelled, the
menu moves to the next item. The references stay in the device when it is switched off, and each new one replaces the
one before. Until both are stored, the start screen reads "No refs: hold SW2" and a reading shows no ITA.

## How, with the study's acquisition app

With the `opentone_study` firmware the references are taken with the study's
[acquisition app](../acquisition/README.md#the-validation-study-opentone_app), `opentone_app`:

1. Click **Calibrate (White/Dark)**.
2. Take a reading on the PTFE puck, then a reading on the velvet, as the app asks.
3. The app saves both readings with their time in `colorimeter_refs_<date>.csv`.

## How the references are used

For each channel:

normalized = (reading − dark) / (white − dark)

The `opentone` firmware uses the references stored in the device, which were taken before the reading. In the
validation study, each reading was normalized on a computer to the white and the dark reference closest to it in time
on the same day, whether taken before or after it. What follows the normalization is described in
[calibration](../calibration/README.md). The counts to expect from the references are in
[checking a new build](checking-a-new-build.md).

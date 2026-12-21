# Taking a reading

## On the skin

- Before measuring a new person, wipe each site with an isopropyl alcohol wipe, then wipe the aperture, and let both
  dry. In the validation study the sites, and then the aperture, were wiped with isopropyl alcohol wipes for each new
  participant.
- Place the aperture gently on the skin, without pressing: pressure pushes blood out of the skin and changes its color
  (blanching).
- In the validation study, each site was measured three times with OpenTone, lifting the device between readings.
  The ITA of a site is the mean of the ITA of its three readings.

## What the device does

1. Press **SW1**, the button nearer the power switch. The device waits 2 s, so that pressing the button does not move
   the device during the reading.
2. It then runs five cycles, which the display counts ("Reading 1" to "Reading 5"). In each cycle:
   - the white LED is switched on, at drive setting 2000 on a scale of 0 to 4095; after 250 ms, every channel is
     averaged over 50 scans spaced 2 ms apart (100 ms: six cycles of 60 Hz mains or five of 50 Hz, which cancels
     mains interference);
   - the LED is switched off; after 250 ms, every channel is averaged the same way;
   - the cycle's value is the LED-on average minus the LED-off average. A value below 1 is set to 1.
3. The reading is the mean of the five cycles for each channel; the standard deviation (SD) of the five cycles is
   reported too. The five cycles take 3.5 s.

## What the display shows

With the `opentone` firmware:

```
R:812 | ITA      SD 1.3
G:655 | 23.4°
B:421 | Tan
```

- On the left, the red, green and blue readings in counts.
- On the right, ITA in degrees and its [category](../calibration/README.md#ita-categories), computed on the device
  from the reading and the stored [references](references.md).
- At the top right, the largest of the three SDs, followed by "!" when it is above 4 counts.

Without both references stored, or if the white reference is not above the dark one in every channel, the display
shows "--" and "take refs" in place of ITA. The same values are sent over the
serial cable ([serial data format](serial-format.md)). Press SW1 for the next reading.

With the `opentone_study` firmware the display shows the counts, each channel's scale (`S:`), the largest SD and
`ITA:GUI`: that firmware does not compute ITA, which is computed on a computer
([calibration](../calibration/README.md)).

## Retakes

A reading whose largest SD is above 4 counts is marked: by "!" on the display with the `opentone` firmware, and by a
flag in the acquisition app. A high SD means that the device moved during the reading or that something else went
wrong; retake the reading, lifting and replacing the device.

In the validation study, flagged readings were retaken, and some were kept although they were flagged. Of the
readings kept ([data](../data/README.md)), the share with an SD above 4 counts was 1% at the forearms (12 of 840), 20%
at the wrists (165 of 846), 37% at the dorsal hand, 52% at the index fingertip, 50% at the dorsal index finger and
62% at the forehead.

## Sites measured in the validation study

Dorsal wrist, volar wrist, dorsal forearm, volar forearm, dorsal hand, index fingertip, dorsal index finger and
forehead. Agreement with the reference colorimeter differed between sites; the paper gives it for each site.

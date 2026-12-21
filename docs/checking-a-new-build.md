# Checking a new build

The calibration in [`calibration`](../calibration/README.md) was fit on one unit, the one used in the validation
study. Before using it with another unit, check that the unit reads like that one.

## Counts to expect

The 60 white and 60 dark references of the validation study and its 3,366 skin readings, in counts
([`data/readings.csv`](../data/README.md)):

| | Red | Green | Blue |
|---|---|---|---|
| White reference (PTFE) | 1,568 to 1,749 | 1,728 to 1,919 | 1,221 to 1,348 |
| Dark reference (black velvet) | 158 to 173 | 163 to 183 | 130 to 140 |
| Skin, lowest | 274 | 256 | 186 |
| Skin, median | 721 | 619 | 422 |
| Skin, highest | 1,024 | 998 | 681 |

## Steps

1. Load the `opentone` firmware ([programming](programming.md)), then disconnect the programmer and power the unit
   from its 6 V adapter.
2. Take a white and a dark reference ([references](references.md)) and compare their counts with the table above.
3. Take a reading on the PTFE puck and one on the velvet. With the references just stored, the first shows an ITA
   of about 84° (Very light) and the second about −90° (Dark).

Steps 2 and 3 show that the unit's optics and electronics give counts like those of the study's unit, and that it
stores its references and computes ITA. They do not test the calibration: a reading of a reference itself gives the
same ITA on any unit. That needs readings on skin, compared with a reference colorimeter or with a unit whose
agreement is known.

A second unit built to the same design, used with this calibration unchanged, was compared with the first on the
skin of five participants, three sites each: the bias was −0.35° of ITA and the 95% limits of agreement −4.35° to
+3.65° (data: [operator study](../data/README.md#operator-study)).

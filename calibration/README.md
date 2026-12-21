# Calibration

Three calibrations from OpenTone's normalized RGB to CIE XYZ. Each was fit by least squares to the 1,122 sites of
the 141 participants of the validation study, against the DSM-4's CIE XYZ, using the mean of the readings of each
site.

| File | Calibration | Terms |
|---|---|---|
| `ccm_coefficients.csv` | Color correction matrix (CCM), the calibration of the validation study's results | R, G, B |
| `poly2_coefficients.csv` | Second-order polynomial | 1, R, G, B, R², G², B², RG, GB, RB |
| `rootpoly2_coefficients.csv` | Second-order root-polynomial | R, G, B, √RG, √GB, √RB |
| `opentone_ita.m` | MATLAB function: reading, white and dark references → CIE XYZ, CIE L\*a\*b\* and ITA, with any of the three | |

Each coefficient file has one row per term and columns X, Y, Z. The function holds the same numbers and does not
read the files.

## Which one to use

Use the CCM. Cross-validated by participant, the three compared as follows in the validation study
([the paper](../README.md#how-to-cite)):

| Mean absolute error of ITA | CCM | Second-order polynomial | Second-order root-polynomial |
|---|---|---|---|
| All sites | 3.41° | 3.17° | 3.40° |
| The 51 Dark sites (DSM-4 ITA ≤ −30°) | 2.99° | 4.02° | 3.21° |
| The 51 Dark sites, calibration fit without the 15 dark-skinned participants | 2.99° | 8.49° | 3.23° |

The first two rows are cross-validated by participant, in five folds. The third is one fit to the 126 participants
without a Dark site, tested at the Dark sites of the other 15. The CCM was chosen for its accuracy at the darkest skin,
with and without dark-skinned participants in the calibration.

The coefficient files are the fits to all 141 participants. Applied to the same readings they give smaller errors
than the cross-validated ones above (CCM: 3.40° at all sites), as a fit does on its own data. The code in
[analysis](../analysis/README.md) computes both.

## Use

```matlab
[XYZ, Lab, ITA] = opentone_ita(reading, white, dark);                % the CCM
[XYZ, Lab, ITA] = opentone_ita(reading, white, dark, 'rootpoly2');   % or 'poly2'
```

- `reading`: N-by-3 readings `[R G B]` in counts, the `ADC_R`, `ADC_G`, `ADC_B` values the device sends.
- `white`, `dark`: the white (PTFE) and dark (black velvet) reference readings `[R G B]`, one row for all readings or
  one row per reading. Use the references closest in time to each reading on the same day, taken before or after it
  ([references](../docs/references.md)).
- Returns CIE XYZ, CIE L\*a\*b\* for illuminant D65 and the CIE 1964 10° observer, and ITA in degrees.

Example, with the first reading of [`data/readings.csv`](../data/README.md):

```matlab
[XYZ, Lab, ITA] = opentone_ita([650.33 592 401.53], [1749.2 1918.72 1347.88], [171.71 182.5 139.89])
% XYZ = 19.89 19.76 14.49, Lab = 51.57 5.84 13.90, ITA = 6.44
```

In the validation study, the ITA of a site is the mean of the ITA of its three readings.

## Method

1. Each channel is normalized to the references: (reading − dark) / (white − dark).
2. CIE XYZ = terms × coefficients, with the terms of the chosen calibration.
3. CIE L\*a\*b\* from XYZ with the CIE formulas and the white point Xn, Yn, Zn = 94.811, 100.000, 107.304.
4. ITA = atan2(L\* − 50, b\*) in degrees.

The [`opentone`](../firmware/README.md) firmware does these four steps on the device, with the CCM and the references
stored in it. The device computes in single precision; over the 3,366 readings of the validation study that changes
ITA by less than 0.0001°.

## ITA categories

| Category | ITA |
|---|---|
| Very light | above 55° |
| Light | above 41° to 55° |
| Intermediate | above 28° to 41° |
| Tan | above 10° to 28° |
| Brown | above −30° to 10° |
| Dark | −30° or lower |

ITA and the limits at 55°, 41°, 28° and 10° are from Chardon et al. (1991); the six categories, with the limit at
−30°, from Del Bino et al. (2006) and Del Bino and Bernerd (2013):

- Chardon A, Cretois I, Hourseau C. Skin colour typology and suntanning pathways. *Int J Cosmet Sci.*
  1991;13(4):191–208. doi:10.1111/j.1467-2494.1991.tb00561.x
- Del Bino S, Sok J, Bessac E, Bernerd F. Relationship between skin response to ultraviolet exposure and skin color
  type. *Pigment Cell Res.* 2006;19(6):606–614. doi:10.1111/j.1600-0749.2006.00338.x
- Del Bino S, Bernerd F. Variations in skin colour and the biological consequences of ultraviolet radiation exposure.
  *Br J Dermatol.* 2013;169(Suppl 3):33–40.

## Other units

The calibrations were fit on one unit, the one used in the validation study. Before relying on them with another
unit, check that unit: [checking a new build](../docs/checking-a-new-build.md).

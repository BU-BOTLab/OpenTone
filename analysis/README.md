# Analysis

`run_analysis.m` computes the numbers in the text, tables and figures of the paper from the files in
[data](../data). It writes them to `results/numbers.csv`, one row per number: where it belongs (`item`), what it is
(`quantity`) and its value at full precision (`value`). Angles are in degrees.

## Running

In MATLAB, in this folder:

```matlab
run_analysis              % writes results/numbers.csv here
run_analysis(tempdir)     % or to another folder, here MATLAB's temporary folder
```

The random steps use fixed seeds, given in `run_analysis.m`, so every run gives the same numbers.

## Files

| File | Computes |
|---|---|
| `run_analysis.m` | Reads the data, holds the settings, runs the files below and writes `results/numbers.csv` |
| `results_cohort.m` | The participants and their sites (Table 1), the DSM-4's L\*a\*b\* computed from its XYZ, and the time from a reading to its references |
| `results_noise.m` | Noise on the bench and on skin (Section 3.1) |
| `results_calibration.m` | The four calibrations compared by cross-validation, and the final CCM (Section 3.3, Figure 4, Tables S1 and S2) |
| `results_calibration_size.m` | Calibrations fitted to fewer participants (Figure 5, Table S3) |
| `results_agreement.m` | Agreement with the DSM-4 and the ITA categories of both devices (Section 3.4, Figures 6 and 7, Table S4) |
| `results_fitzpatrick.m` | ITA category against self-reported Fitzpatrick type (Section 3.5, Tables S5 and S6, Figure S1) |
| `results_repeatability.m` | Within-subject SD of the replicate readings (Section 3.6, Figure 8), and the results by sex and age (Tables S7 and S8) |
| `results_operators.m` | The operator study (Section 3.7, Figure 9) and the second unit (Section 3.8, Figure S2) |

The folder `functions` holds the functions they share:

| File | Does |
|---|---|
| `read_csv.m` | Reads a data file |
| `site_means.m` | Averages the readings of each participant's site |
| `xyz_to_ita.m` | CIE XYZ to L\*a\*b\* (D65, 10° observer) and ITA |
| `ita_category.m` | The six ITA categories |
| `calibration_terms.m` | The terms of each calibration |
| `stratified_folds.m` | Folds of participants, balanced on a label |
| `bootstrap_ci.m` | 95% interval by resampling participants |
| `bland_altman.m` | Bias and 95% limits of agreement, several differences per participant |
| `within_sd.m` | Within-subject SD |
| `category_agreement.m` | Same category, within one category, linearly weighted kappa |
| `icc_two_way.m` | ICC(A,1) with its 95% interval |
| `icc_one_way.m` | ICC(1,1) with its 95% interval |
| `t_quantile.m`, `f_quantile.m` | Quantiles of the t and F distributions |

## Where the numbers belong

`item` is a table or figure of the paper, or the topic of a section:

| `item` | Part of the paper |
|---|---|
| Cohort | Sections 2.3, 2.4 and 3.2 |
| Noise | Section 3.1 |
| Calibration | Sections 2.4 and 3.3, and Table S2 |
| Agreement | Section 3.4 |
| Fitzpatrick type | Section 3.5 |
| Repeatability | Section 3.6 |
| Operators | Sections 2.9 and 3.7 |
| Second unit | Section 3.8, and the values printed in Figure S2 |
| Table 1, Tables S1 and S3 to S8, Figures 4 to 9 and S1 | That table or figure |


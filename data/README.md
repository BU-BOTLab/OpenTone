# Data

The data behind the paper's results. The code in [analysis](../analysis/README.md) computes the paper's numbers from
these files; the methods and the results are in the paper ([how to cite](../README.md#how-to-cite)).

| File | Contents |
|---|---|
| `readings.csv` | Validation study: one row per reading, 3,366 rows |
| `participants.csv` | Validation study: one row per participant, 141 rows |
| `ages.csv` | Validation study: the participants' ages as one sorted list, not linked to a participant, 141 rows |
| `operator_opentone.csv` | Operator study: one row per OpenTone reading, 225 rows |
| `operator_dsm4.csv` | Operator study: one row per DSM-4 reading, 135 rows |
| `bench_cycles.csv` | Bench recording: one row per measurement cycle, 6,735 rows |
| `bench_readings.csv` | Bench recording: one row per reading, 781 rows |
| `bench_scans.csv` | Bench recording of single conversions at 1 kHz: one row per scan, 256 rows |

An empty cell is a value that does not exist; in `ages.csv` and in the bench files it is written `NaN`.

## Validation study

141 participants, eight anatomical sites, three readings at each site with OpenTone and then three with a
commercial colorimeter, the Cortex DSM-4. The paper's calibration, agreement, Fitzpatrick and repeatability results
come from these files. A row of `readings.csv` holds the OpenTone reading and the DSM-4 reading with the same
replicate number.

### readings.csv

| Column | Unit | Meaning |
|---|---|---|
| `reading_id` | | Number of the reading, 1 to 3366 |
| `participant` | | Participant, `S001` to `S141` |
| `site` | | Dorsal Wrist, Volar Wrist, Dorsal Forearm, Volar Forearm, Dorsal Hand, Finger Dorsal (dorsal index finger), Finger Tip (index fingertip) or Forehead |
| `replicate` | | 1, 2 or 3 |
| `opentone_r`, `opentone_g`, `opentone_b` | counts | The OpenTone reading: red, green and blue |
| `opentone_sd_r`, `opentone_sd_g`, `opentone_sd_b` | counts | SD of the five cycles of the reading, as computed by the device |
| `white_r`, `white_g`, `white_b` | counts | The white reference (PTFE) used for this reading: the one nearest to it in time on the same day |
| `dark_r`, `dark_g`, `dark_b` | counts | The dark reference (black velvet) used for this reading, chosen the same way |
| `normalized_r`, `normalized_g`, `normalized_b` | | (reading − dark) / (white − dark) |
| `white_offset_s`, `dark_offset_s` | s | Time of the reference minus time of the reading |
| `dsm4_x`, `dsm4_y`, `dsm4_z` | | CIE XYZ from the DSM-4 (illuminant D65, 10° observer) |
| `dsm4_l`, `dsm4_a`, `dsm4_b` | | CIE L\*, a\*, b\* from the DSM-4 |
| `dsm4_ita` | degrees | ITA from the DSM-4 |
| `dsm4_chroma` | | Chroma from the DSM-4 |
| `dsm4_hue` | degrees | Hue angle from the DSM-4 |
| `dsm4_melanin`, `dsm4_erythema` | | Melanin and erythema indices from the DSM-4 |

Reading 3054 has no DSM-4 value: its DSM-4 cells are empty.

### participants.csv

| Column | Unit | Meaning |
|---|---|---|
| `participant` | | As in `readings.csv` |
| `sex` | | Female or Male |
| `age_band` | years | 20-29, 30-39 or 40-69; empty if not reported |
| `race` | | As selected on the questionnaire; several selections are joined by a semicolon and a space |
| `ethnicity` | | Hispanic/Latino or Non-Hispanic/Latino |
| `fitzpatrick_part1_score` | | Total of the ten questions of Part 1 of the Fitzpatrick questionnaire, 0 to 40; empty if a question was not answered |
| `fitzpatrick_part1_type` | | Skin type from that score: I (0 to 7), II (8 to 16), III (17 to 25), IV (26 to 30), V-VI (over 30) |
| `fitzpatrick_part2_type` | | Skin type the participant chose in Part 2, 1 to 6 for types I to VI; empty if not answered |

Eighteen participants marked a race and left ethnicity blank; their ethnicity is given as Non-Hispanic/Latino. One
participant wrote the race in words, and it was assigned to the questionnaire's options.

### ages.csv

| Column | Unit | Meaning |
|---|---|---|
| `age_years` | years | Age of one participant; the list is sorted and carries no participant code |

## Operator study

Five other participants, numbered 1 to 5, measured by three operators at three sites (Volar Forearm, Index Fingertip,
Forehead), with three readings each with OpenTone unit A, the unit of the validation study, and with the DSM-4.
Operator 1 also repeated the OpenTone readings (block Repeat) and took them with a second unit, B (labelled Main).
The paper's agreement between operators and between the two units comes from these files.

### operator_opentone.csv

| Column | Unit | Meaning |
|---|---|---|
| `participant` | | 1 to 5 |
| `operator` | | 1 to 3 |
| `unit` | | A or B |
| `block` | | Main or Repeat |
| `site` | | Volar Forearm, Index Fingertip or Forehead |
| `replicate` | | 1, 2 or 3 |
| `opentone_r` to `opentone_sd_b` | counts | As in `readings.csv` |
| `white_r` to `dark_b` | counts | The white and dark references the operator took with this unit for this participant |

### operator_dsm4.csv

| Column | Unit | Meaning |
|---|---|---|
| `participant`, `operator`, `site`, `replicate` | | As in `operator_opentone.csv` |
| `dsm4_x` to `dsm4_erythema` | | As in `readings.csv` |

The DSM-4 reading of participant 4, operator 2, Volar Forearm, replicate 1 has no ITA, and its other values are far
from those of the two other readings at that site.

## Bench recordings

`bench_cycles.csv` and `bench_readings.csv` are the bench recording behind the paper's noise results, with the
device on the white (PTFE) or the dark (velvet) reference, or with its aperture covered. `bench_scans.csv` is a
separate recording of single conversions.

| `phase` | In | What was recorded |
|---|---|---|
| `ptfe_start` | `bench_cycles.csv` | Cycles on PTFE at the start of the recording |
| `covered_led_off` | `bench_cycles.csv`, `bench_scans.csv` | Cycles, or scans, with the aperture covered and the LED off |
| `ptfe_drive_250` to `ptfe_drive_2000` | `bench_cycles.csv` | Cycles on PTFE at nine LED drive settings, from 250 to 2000 |
| `ptfe_drift` | both reading files | Readings on PTFE over time |
| `ptfe_stationary`, `velvet_stationary` | both reading files | Readings with the device left in place |
| `ptfe_lifted`, `velvet_lifted` | both reading files | Readings with the device lifted and put back before each reading |
| `ptfe_led_on` | `bench_scans.csv` | Scans on PTFE with the LED on |

The LED drive setting runs from 0 (off) to 4095; both studies used 2000.

### bench_cycles.csv

| Column | Unit | Meaning |
|---|---|---|
| `phase` | | Phase of the recording |
| `mode` | | `cycle`: single cycles; `reading`: the five cycles of a reading |
| `reading` | | Reading the cycle belongs to; `NaN` in mode `cycle` |
| `cycle` | | Number of the cycle: within the phase in mode `cycle`, 1 to 5 in mode `reading` |
| `time_ms` | ms | Time on the device's clock |
| `led_drive` | | LED drive setting |
| `on_r`, `on_g`, `on_b` | counts | Average with the LED on |
| `off_r`, `off_g`, `off_b` | counts | Average with the LED off |
| `net_r`, `net_g`, `net_b` | counts | LED on minus LED off; the firmware sets values below 1 to 1 |

### bench_readings.csv

| Column | Unit | Meaning |
|---|---|---|
| `phase` | | Phase of the recording |
| `reading` | | Number of the reading, from 1 in each phase; its cycles share `phase` and `reading` in `bench_cycles.csv` |
| `time_ms` | ms | Time on the device's clock |
| `led_drive` | | LED drive setting |
| `mean_r`, `mean_g`, `mean_b` | counts | The reading: mean of five cycles |
| `sd_r`, `sd_g`, `sd_b` | counts | SD of the five cycles, as computed by the device |

### bench_scans.csv

| Column | Unit | Meaning |
|---|---|---|
| `phase` | | Phase of the recording |
| `scan` | | Number of the scan within the phase, 0 to 127 |
| `interval_us` | µs | Time from one scan to the next |
| `adc_r`, `adc_g`, `adc_b` | counts | The red, green and blue channel |
| `adc_unused` | counts | The converter's fourth input, which has no detector |

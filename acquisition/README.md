# Acquisition software

Two MATLAB apps record the readings that the device sends over the USB-serial cable
([serial data format](../docs/serial-format.md)):

| File | Firmware | What it records |
|---|---|---|
| `opentone_general_app.m` | [`opentone`](../firmware/README.md), for general use | Each reading with the ITA the device computed, the sample and site entered in the window, and the references stored in the device |
| `opentone_app.m` | [`opentone_study`](../firmware/README.md) | The app that recorded the validation study: readings, and white and dark references; ITA is computed afterwards |

## General use: `opentone_general_app`

1. Connect the USB-serial cable. In MATLAB, add this folder to the path, go to the folder where the log should be
   written, and run `opentone_general_app`.
2. Choose the port and click **Connect**. Then switch the device on: when it starts, it sends the white and dark
   references stored in it, and the app saves them with each reading.
3. Enter the sample and the site, and take readings with SW1 on the device
   ([taking a reading](../docs/taking-a-reading.md)). Each reading is saved as it arrives, with the sample and the
   site entered at that moment.

**Delete last reading** removes the last saved reading from the log. A reading whose largest SD is above 4 counts is
marked in the window and in the log; retake it.

The log is `opentone_readings_<date>.csv` in the current MATLAB folder, one row per reading:

| Column | Meaning |
|---|---|
| `Reading` | Number of the reading in the file |
| `Timestamp` | When the reading arrived |
| `Sample`, `Site` | As entered in the window |
| `Red`, `Green`, `Blue` | The reading, in counts |
| `SD_R`, `SD_G`, `SD_B` | SD of the five cycles, in counts |
| `ITA` | ITA computed on the device, in degrees; `NaN` if a reference is missing in the device |
| `Category` | ITA category ([calibration](../calibration/README.md#ita-categories)) |
| `Flagged` | 1 if the largest SD is above 4 counts |
| `White_R`, `White_G`, `White_B`, `Dark_R`, `Dark_G`, `Dark_B` | The references stored in the device, as it last sent them, in counts; `NaN` if they were not received or not stored |

CIE XYZ and CIE L\*a\*b\* follow from the reading and the references with `opentone_ita` in
[calibration](../calibration/README.md).

## The validation study: `opentone_app`

`opentone_app.m` is the MATLAB app that recorded the validation study, written for the `opentone_study` firmware.

### Use

1. Connect the USB-serial cable and switch the device on.
2. In MATLAB, add this folder to the path, go to the folder where the log files should be written, and run
   `opentone_app`.
3. Choose the port, keep 250000 baud, and click **Connect**.
4. Click **Calibrate (White/Dark)** and take the two reference readings
   ([white and dark references](../docs/references.md)).
5. Enter the participant, choose the site, and take readings with the button on the device
   ([taking a reading](../docs/taking-a-reading.md)). Each reading appears in the window. The participant and the
   site are taken from the window when the reading arrives, so set them before taking it: changing them before SAVE
   does not change the reading's row in the log.

| Button | What it does |
|---|---|
| SAVE | Writes the reading shown to the log. The replicate number, and after three replicates the site, advance |
| RETAKE, DISCARD | Drop the reading shown without saving it |
| Undo Last Save | Removes the last saved reading from the log |
| Lock Participant | Keeps the participant entry from being changed |
| Calibrate (White/Dark) | Records a white and then a dark reference reading. The app calls this calibration; it takes the references only |

### The files it writes

Both are written in the current MATLAB folder, with the date in the name.

| File | One row per | Columns |
|---|---|---|
| `colorimeter_log_<date>.csv` | saved reading | `SessionID`, `MeasurementID`, `Participant`, `BodySite`, `Rep`, `Red`, `Green`, `Blue`, `SD_R`, `SD_G`, `SD_B`, `Scale_R`, `Scale_G`, `Scale_B`, `ITA`, `Timestamp` |
| `colorimeter_refs_<date>.csv` | reference reading | `SessionID`, `RefID`, `RefType` (white or dark), `Red`, `Green`, `Blue`, `SD_R`, `SD_G`, `SD_B`, `Scale_R`, `Scale_G`, `Scale_B`, `Timestamp` |

`SessionID` is the time at which the app was started; it is not a day of measurements, and the app can be started
more than once a day.

### Notes

- The app records readings and references; it does not compute ITA (the `ITA` column holds `NaN`). In the validation
  study, ITA was computed afterwards from the two files: each reading normalized to the white and dark references
  nearest to it in time on the same day, then the function in [calibration](../calibration/README.md).
- For the general-use [`opentone`](../firmware/README.md) firmware, use `opentone_general_app`, which also
  records the ITA that the device computes.
- A reading is flagged for a retake when the largest of its three SDs is above 4 counts (`QC_SD_THRESHOLD`).
- The list of body sites holds the eight sites of the validation study and the sole of the foot, which the study did
  not use. The progress counter therefore counts to 27 readings for a participant.

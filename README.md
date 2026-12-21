<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/brand/opentone-lockup-on-dark.svg">
    <img src="assets/brand/opentone-lockup-on-light.svg" alt="OpenTone" width="420">
  </picture>
</p>

<br><br>

OpenTone is an open-source handheld colorimeter with 45/0 optical geometry, built from off-the-shelf components, that reports the individual typology angle (ITA) of skin.

This repository accompanies the paper *OpenTone: An Open-Source Colorimeter for Quantitative Measurements of Skin
Tone* ([how to cite](#how-to-cite)). It holds the design files and guides to build and use the device, and the data
and code behind the paper's results.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/brand/badge-45-0-geometry-dark.svg">
    <img src="assets/brand/badge-45-0-geometry-light.svg" alt="45/0 geometry">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/brand/badge-validated-141-dark.svg">
    <img src="assets/brand/badge-validated-141-light.svg" alt="Validated in 141 participants">
  </picture>
</p>

## The device

<p align="center">
  <img src="assets/images/device-photo.png" alt="Photograph of an OpenTone device with six numbered parts" width="600">
</p>

(1) Measurement aperture, (2) base of the optical shroud, which limits ambient light, (3) programming and access
port, (4) operation buttons, (5) power switch, (6) OLED display.

| | |
|---|---|
| Optical geometry | 45/0: a white LED lights the skin at 45°, and an RGB photodiode detects at 0° |
| A reading | Five on/off cycles of the LED in 3.5 s, giving red, green and blue in counts |
| Result | ITA and its category on the display, computed on the device from the reading and a stored white and dark reference |
| ITA | Individual typology angle, arctan((L\* − 50) / b\*) in degrees: higher for lighter skin, in six [categories](calibration/README.md#ita-categories) from Very light to Dark |
| With a computer | A USB-serial cable carries every reading; a MATLAB function gives CIE XYZ, CIE L\*a\*b\* and ITA |
| Power | A 6 V DC wall adapter |

OpenTone is for research use. It is not a medical device.

## Build

<p align="center">
  <img src="assets/images/exploded-view.png" alt="Exploded view of OpenTone with numbered parts" width="720">
</p>

1. Parts to buy: [bill of materials](hardware/bom/README.md)
2. Circuit boards: [electronics](hardware/electronics/README.md)
3. Printed parts: [housing](hardware/housing/README.md)
4. [Assembly](docs/assembly.md)
5. [Programming](docs/programming.md)
6. [Checking a new build](docs/checking-a-new-build.md)

## Use

1. [White and dark references](docs/references.md)
2. [Taking a reading](docs/taking-a-reading.md)
3. From a reading to ITA: [calibration](calibration/README.md)
4. Recording readings on a computer: [serial data format](docs/serial-format.md) and
   [acquisition software](acquisition/README.md)

## What is in this repository

| Folder | Contents |
|---|---|
| [`hardware`](hardware/README.md) | The two circuit boards (KiCad, PDF, Gerber), the six printed parts of the housing (Fusion, STEP, STL) and the parts lists |
| [`firmware`](firmware/README.md) | Two Arduino sketches: one for general use, which shows ITA on the device, and the firmware of the validation study |
| [`acquisition`](acquisition/README.md) | Two MATLAB apps that record readings: one for the general-use firmware, with the ITA the device computes, and the app that recorded the validation study |
| [`calibration`](calibration/README.md) | The calibration coefficients, and a MATLAB function from a reading to CIE XYZ, CIE L\*a\*b\* and ITA |
| [`data`](data/README.md) | The validation study (readings with both instruments, participants), the operator study and bench recordings, with a data dictionary |
| [`analysis`](analysis/README.md) | MATLAB code that computes the numbers of the paper from the data |
| [`docs`](docs/README.md) | The guide: assembly, programming, checking a new build, references, taking a reading, serial data format |

## Versions

The paper describes OpenTone 1.0, the first version of the device, and its results were obtained with that version.
This repository holds OpenTone 1.0. Later versions will be added as separate
[releases](https://github.com/BU-BOTLab/OpenTone/releases); [CHANGELOG.md](CHANGELOG.md) lists each one.

## How to cite

Khashayar Dashti, Aarohi M. Mehendale, Kavon Karrobi, Lina Lin Wei, Eric Hazen, Shripreetika Guruprasad, Emma Stone,
Kathy Alikhani, Jason M. Zeim, and Darren Roblyer. *OpenTone: An Open-Source Colorimeter for Quantitative
Measurements of Skin Tone.*

Citation metadata: [CITATION.cff](CITATION.cff).

## License

| Part | License |
|---|---|
| Code: the firmware sketches, the MATLAB apps and functions, and the analysis code | [Apache License 2.0](LICENSE-APACHE) |
| Hardware design files: the circuit boards, the housing and the parts lists (`hardware`) | [CERN Open Hardware Licence Version 2 - Strongly Reciprocal](LICENSE-CERN-OHL-S) |
| Everything else: the pages, images and video, the calibration coefficients and the data | [Creative Commons Attribution 4.0 International](LICENSE-CC-BY) |

The MCP320x driver, used only by the study firmware, keeps its own license (CC BY-NC-SA 4.0). The OpenTone name and
logo are not covered by these licenses.

## Lab

OpenTone was developed in the [Biomedical Optical Technologies Lab (BOTLab)](https://www.bu.edu/botlab/), Department
of Biomedical Engineering, Boston University.

## Contact

Khashayar Dashti (kdashti@bu.edu) and Darren Roblyer (roblyer@bu.edu)

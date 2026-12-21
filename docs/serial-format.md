# Serial data format

Connection: USB-serial cable on header J3 of the main board (pad 1 GND, pad 4 RXD to the cable's TX, pad 5 TXD to
the cable's RX), **250000 baud**, 8 data bits, no parity, 1 stop bit. Every line ends with a carriage return and a
line feed.

## Lines the device sends

With the `opentone` firmware:

| When | Line |
|---|---|
| Start-up | `OPENTONE_V1.0,mains-sync,N=50,window=100ms,reps=5` |
| Start-up | `ADC_R,ADC_G,ADC_B,SD_R,SD_G,SD_B,SCALE_R,SCALE_G,SCALE_B,ITA` |
| Start-up | `REF_WHITE R=<R>, G=<G>, B=<B>` and `REF_DARK R=<R>, G=<G>, B=<B>` (counts, 2 decimals), or `REF_WHITE not stored` and `REF_DARK not stored` |
| After a reference is taken | The line of that reference only |
| Start-up | `Press SW1 to take measurement.` |
| After SW1 | `Measurement starting in 2 seconds...` |
| After each reading | `ADC_R=<R>, ADC_G=<G>, ADC_B=<B>, SD_R=<sR>, SD_G=<sG>, SD_B=<sB>, SCALE_R=1.000, SCALE_G=1.000, SCALE_B=1.000, ITA=<ITA>` |

The first line gives the firmware's name and settings: 50 scans for each LED state (`N`), spread evenly over 100 ms,
which is six cycles of 60 Hz mains or five of 50 Hz (`mains-sync`, `window`), and five cycles in a reading (`reps`).

## Fields of a reading

| Field | Meaning | Decimals |
|---|---|---|
| `ADC_R`, `ADC_G`, `ADC_B` | The reading: mean over the five cycles of LED-on average − LED-off average, in ADC counts | 2 |
| `SD_R`, `SD_G`, `SD_B` | Sample SD (N − 1) of the five cycle values, in counts | 3 |
| `SCALE_R`, `SCALE_G`, `SCALE_B` | Always 1.000; the fields are those of the study firmware | 3 |
| `ITA` | ITA in degrees, from the reading and the stored references; `NA` if a reference is missing or the white reference is not above the dark one in every channel | 2 |

Fields are separated by a comma and a space. The ADC channels are 0 = blue, 1 = red, 2 = green; the line gives them in
the order red, green, blue.

## The study firmware

`opentone_study` sends the same reading line, with these differences:

- Its first line starts with `OPENTONE_STUDY`.
- It sends no `REF_WHITE` and `REF_DARK` lines.
- It sends `Press SW1 to take measurement.` each time it shows its start-up screen, which is also before every
  reading.
- `SCALE_R`, `SCALE_G`, `SCALE_B` carry the channel scales set in its menu, and the reading is multiplied by them.
- `ITA` always reads `NA`.

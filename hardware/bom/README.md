# Bill of materials

| File | Contents |
|---|---|
| `main_board.csv` | Main board, one row per reference designator |
| `optics_board.csv` | Optics board, one row per reference designator. The panel holds four boards; a device needs one |
| `order_list.csv` | The fitted parts of both boards for one device, grouped for ordering |
| `other_parts.csv` | Everything else: screws, power, references, wire, glue, filament, programmer, cable |

The display, its cable and the microcontroller's socket are listed with the main board (N1, N2, N3). The circuit
boards are made from the Gerber and drill files of the [main board](../electronics/main-board/README.md) and the
[optics board](../electronics/optics-board/README.md), and the six printed parts from the files in
[`housing`](../housing/README.md).

## Columns

| Column | Meaning |
|---|---|
| `ref`, `refs` | Reference designator in the schematic and on the board. N1, N2 and N3 are parts without a footprint of their own |
| `item` | In `other_parts.csv`: what the part is for |
| `value` | Value or type to fit |
| `description`, `manufacturer`, `manufacturer_part_number` | The part |
| `supplier`, `supplier_part_number` | Where it can be bought |
| `footprint` | Footprint in the KiCad layout |
| `side` | front or back of the board |
| `fitted` | no: the part is not fitted. Its pads stay empty, except at JP1, which a copper bridge on the board closes, and at BT2, where the barrel jack's wires are soldered |
| `qty` | Number needed for one device |
| `unit_price_usd`, `total_usd` | The supplier's price in US dollars in December 2026, for the quantity of one device |
| `price_usd` | In `other_parts.csv`: the supplier's price in US dollars in December 2026 for what it sells, which may be a pack |
| `one_device_usd` | In `other_parts.csv`: the part of that price that one device uses. Empty for the programmer and the USB-serial cable, which are bought once |
| `board` | main board or optics board |
| `notes` | Notes: what the part is for, and where it differs from the design files |

## Cost

Prices are the suppliers' in December 2026, in US dollars, before shipping, tax and import tariffs. They change, so
check them when ordering.

| | Per device | Building one device only |
|---|---|---|
| Parts of both boards (`order_list.csv`) | $95.82 | $95.82 |
| Other parts (`other_parts.csv`) | $21.19 | $102.39 |
| **Total** | **$117.01** | **$198.21** |

Together the two lists price every part and material that goes into a device, with its power adapter and both
references. Per device counts the part of each purchase that one device uses: for example 96 g of a 1 kg spool of
filament, or 3 nuts of a pack of 100. Building one device only is the price of every purchase, with nothing shared
with other devices. The parts of both boards come to $95.82: $83.92 at DigiKey and $11.90 at SparkFun.

Not included: having the circuit boards made; the programmer ($9.19) and the USB-serial cable, which are bought once
for any number of devices; tools and workshop supplies, such as a soldering iron, solder and flux, a 3D printer and a
computer (the full list is in [assembly](../../docs/assembly.md#tools-and-materials)); and the isopropyl alcohol
wipes used when taking readings.

Listings on Amazon change. The descriptions in `other_parts.csv` say what matters, so an equivalent part will do.

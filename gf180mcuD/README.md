# `gf180mcuD` — GlobalFoundries 180 nm MCU CMOS Open PDK Adapter Pack

PlainAnalog **`plain-analog-pdk/1`** adapter pack for the open-source GlobalFoundries
GF180MCU D 180 nm CMOS process (`5M` backend stack with 1.1 um top metal, 2 fF/um^2 MIM
capacitors, and 1 kohm/sq high-sheet-rho poly resistors).

See [`devices.csv`](devices.csv) · [`pdk.json`](pdk.json) · [`ORIGIN.md`](ORIGIN.md) · [`upstream.json`](upstream.json) · [RNL Usage](frontend/symbols/README.md).

## Local checks

Python 3.9+ with Tcl support runs 53 device callbacks without a display.
Install the Python Tk binding if your distribution separates it. Layout,
symbols, interconnect data and the selected cell library are local.
Only device simulation needs the upstream models.

From the repository root run the following commands.

~~~sh
python pdk.py check gf180mcuD --tools --hashes --json
python pdk.py callback gf180mcuD solve --cell nfet_03v3 --set w=1 --set nf=2 --json
python gf180mcuD/frontend/callbacks/callback.py verify
python scripts/verify_logic.py gf180mcuD
python pdk.py pack gf180mcuD --out dist --upstream-dir <open_pdks_variant_root>
~~~

## Physical verification

From this pack directory with a Ruby-enabled headless `pa-verify` runtime,
use the native master for physical checks. Run the commands independently.
The first reports all enabled rules, including chip-level checks.

~~~sh
pa-verify drc --pdk . --gds stdcells/gds/gf180mcu_fd_sc_mcu7t5v0__inv_1.gds --top gf180mcu_fd_sc_mcu7t5v0__inv_1 --json
pa-verify lvs --pdk . --gds stdcells/gds/gf180mcu_fd_sc_mcu7t5v0__inv_1.gds --top gf180mcu_fd_sc_mcu7t5v0__inv_1 --schematic stdcells/inv-lvs.spi --json
pa-verify pex --pdk . --gds stdcells/gds/gf180mcu_fd_sc_mcu7t5v0__inv_1.gds --mode rc --out ../gf180mcuD-inv.sp --json
~~~

GF180 uses `topcell`, variant D, 5LM, 11K and MIM option B. The
two portable entry points load the shipped decks. They normalize the
rule directory path and supply the memory log field through KLayout.
Schematic translation is disabled. Feed SPICE with primitive names,
explicit body connections and suffixed SI dimensions. The standalone
inverter has an unlabeled N-well. Its LVS fixture leaves that bulk node
internal and names the substrate SUB. The raw CDL retains both body pins.
Isolated leaf DRC can report missing surrounding taps, density and fill.
Inspect the rule list in the complete layout before judging compliance.

See [portable logic](stdcells/README.md) for 21 reusable interfaces and
[RC scope](verification/pex/README.md) for the interconnect model.
A ready capability denotes packaged inputs and an execution contract.
Sample passes do not qualify a design for tapeout.

# `sky130A` — SkyWater 130 nm CMOS Open PDK Adapter Pack

PlainAnalog **`plain-analog-pdk/1`** adapter pack for the open-source SkyWater SKY130A
130 nm CMOS process (`5M` backend stack with local interconnect, high-resistance poly,
and MIM capacitors).

See [`devices.csv`](devices.csv) · [`pdk.json`](pdk.json) · [`ORIGIN.md`](ORIGIN.md) · [`upstream.json`](upstream.json) · [RNL Usage](frontend/symbols/README.md).

## Local checks

Python 3.9+ with Tcl support runs 60 device callbacks without a display.
Install the Python Tk binding if your distribution separates it. Layout,
symbols, interconnect data and the selected cell library are local.
Only device simulation needs the upstream models.

From the repository root run the following commands.

~~~sh
python pdk.py check sky130A --tools --hashes --json
python pdk.py callback sky130A solve --cell sky130_fd_pr__nfet_01v8 --set w=1 --set nf=2 --json
python sky130A/frontend/callbacks/callback.py verify
python scripts/verify_logic.py sky130A
python pdk.py pack sky130A --out dist --upstream-dir <open_pdks_variant_root>
~~~

## Physical verification

From this pack directory with a Ruby-enabled headless `pa-verify` runtime,
use the native master for physical checks. Run the commands independently.
The first reports all enabled rules, including chip-level checks.

~~~sh
pa-verify drc --pdk . --gds stdcells/gds/sky130_fd_sc_hd__inv_1.gds --top sky130_fd_sc_hd__inv_1 --json
pa-verify lvs --pdk . --gds stdcells/gds/sky130_fd_sc_hd__inv_1.gds --top sky130_fd_sc_hd__inv_1 --schematic stdcells/inv-lvs.spi --var lvs_sub=VNB --json
pa-verify pex --pdk . --gds stdcells/gds/sky130_fd_sc_hd__inv_1.gds --mode rc --out ../sky130A-inv.sp --json
~~~

SKY130 uses `top_cell`. The default LVS substrate name is VSS. For this
standalone cell select VNB explicitly. The example expands primitive model
names and gives W and L in SI units with suffixes. The full-chip supply
connection belongs in the application schematic.

See [portable logic](stdcells/README.md) for 21 reusable interfaces and
[RC scope](verification/pex/README.md) for the interconnect model.
A ready capability denotes packaged inputs and an execution contract.
Sample passes do not qualify a design for tapeout.

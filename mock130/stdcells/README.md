# CMOS logic row

Load `stdcell` from `cells.lyk` using the mounts in [eval-config.json](eval-config.json).
Place e.g. `place(stdcell("NAND2"))` in a top cell. The example entry builds
21 independent tops. Row height, VSS at the bottom and VDD at the top are
common to the entire pack. Each gate has local body taps. Vertical M1 drops
meet horizontal M2 tracks. This deliberately spacious educational layout
has no timing characterization.

Use [catalog.json](catalog.json) for per-cell GDS paths and ordered
`.subckt` pins. Include [cells.sp](cells.sp) with the pack's model library.
[example.sp](example.sp) uses [symbols.rnl](symbols.rnl). [cells.v](cells.v)
is functional Verilog with explicit supply pins and no delays.
DFF and DFFR sample on rising CLK. RESET_B asynchronously clears DFFR
when low. DLATCH is transparent while GATE is high. MUX2 selects B for S=1.
TAP and FILL carry only supplies.

Run from this directory in a writable checkout.

~~~sh
python test_logic.py
rnl check example.sp
laylark build --config eval-config.json --out-dir ../../row-out --check --check-level full --fail-on violation,unchecked
pa-verify drc --pdk .. --gds gds/INV_X1.gds --top INV_X1 --json
pa-verify lvs --pdk .. --gds gds/INV_X1.gds --top INV_X1 --schematic cells.sp --subckt INV_X1 --json
~~~

The transient bench checks 19 functions at TT with a 2 fF load. Supply-only
cells have no logic outputs. The geometric and netlist checks cover all
21 cells. These checks exercise the teaching rules only.

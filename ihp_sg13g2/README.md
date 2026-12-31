# IHP SG13G2 PlainAnalog pack

This pack follows the PlainAnalog PDK workflow for the public IHP SG13G2 Open PDK at commit `84374023ee8b4b126bebbba67fcbada0a9c0ff0b`.

## What is delivered

- all public IHP ngspice model libraries and the SG13G2 standard-cell SPICE view
- an installed `stdcells/` package with 21 portable core-cell names, official per-cell GDS, LEF, CDL, RNL, Laylark and functional Verilog views
- 118 frontend interfaces with terminal order preserved in `devices.csv`, including the 34 analog/device interfaces and all 84 official SG13G2 standard-cell masters
- RNL 0.4 symbols and catalog for all 118 interfaces
- family-aware Python callbacks with strict geometry checks
- reviewed native Laylark cells for LV CMOS, HV CMOS wrappers, multi-finger strips, taps, guard rings, MIM, poly resistor, vias, inverters, and layer-correct diode templates
- official IHP DRC, LVS and PEX entry points
- a 21-cell official DRC/LVS/PEX matrix at `verification/stdcells_matrix.json`
- native main and release RC PEX evidence at `verification/native_pex_matrix.json`
- dedicated LV NMOS and LV PMOS device-level LVS/PEX evidence at `verification/native_devices_matrix.json`
- application-level IO/access/rows/OTA DRC and RC-PEX evidence at `verification/application_matrix.json`
- executable official-device bridge evidence at `verification/official_bridge_matrix.json`
- one local acceptance command at `verification/verify_all.py`
- deterministic resolution of the complete public IHP source tree, including official KLayout PyCells, IO, SRAM, standard-cell, Magic, Netgen, OpenEMS and QA data

The native Laylark catalog is intentionally explicit. Cells listed under `native_exact` are reviewed LV generators. Cells listed under `native_adapter` are DRC-checked adapter wrappers and process templates. BJT, IO, bondpad, ESD, antenna, and the remaining complex devices resolve to the pinned official IHP implementation through the external PDK root. They are not relabeled as native exact Laylark cells.

## Obtain and verify the complete upstream tree

Keep the large public source tree outside Git under the PlainAnalog private-PDK root:

```powershell
$env:PLAIN_ANALOG_PRIVATE_PDK_HOME = 'E:\path\to\plain-analog-private\pdks'
python -B scripts/fetch_upstream.py "$env:PLAIN_ANALOG_PRIVATE_PDK_HOME\ihp_sg13g2"
python -B scripts/verify_upstream.py "$env:PLAIN_ANALOG_PRIVATE_PDK_HOME\ihp_sg13g2" --json
```

`verify_upstream.py` checks the pinned commit, every inventory subtree, file count, byte count, the official PyCell entry points and the model directory. This is the acceptance gate for the full public IHP source tree. It does not silently accept a partial checkout.

`verify_official_bridge.py` additionally checks the PyCell modules for every
device family in the public inventory, the official DRC/LVS/Netgen trees, the
IO and SRAM libraries, and all packaged Ngspice model files.

## Local checks

Use the RNL and Laylark binaries from the same PlainAnalog prefix. An older RNL 0.5.x on `PATH` cannot parse RNL 0.4.

```powershell
$env:RNL_CLI = "$env:PLAIN_ANALOG_HOME\bin\rnl.exe"
$env:LAYLARK_CLI = "$env:PLAIN_ANALOG_HOME\bin\laylark.exe"
python -B ..\pdk.py check ihp_sg13g2 --tools --hashes --json
python -B frontend/callbacks/callback.py verify
python -B scripts/verify_upstream.py "$env:PLAIN_ANALOG_PRIVATE_PDK_HOME\ihp_sg13g2" --json
python -B tests/ngspice_smoke.py --pack . --ngspice <ngspice.exe> --osdi-dir <osdi-dir> --corner tt
python -B tests/ngspice_smoke.py --pack . --ngspice <ngspice.exe> --osdi-dir <osdi-dir> --corner ss
python -B tests/ngspice_smoke.py --pack . --ngspice <ngspice.exe> --osdi-dir <osdi-dir> --corner ff
python -B tests/stdcells_smoke.py --pack . --ngspice <ngspice.exe> --osdi-dir <osdi-dir> --corner tt
python -B tests/stdcells_smoke.py --pack . --ngspice <ngspice.exe> --osdi-dir <osdi-dir> --corner ss
python -B tests/stdcells_smoke.py --pack . --ngspice <ngspice.exe> --osdi-dir <osdi-dir> --corner ff
python -B verification/run_drc.py --private-pdk "$env:PLAIN_ANALOG_PRIVATE_PDK_HOME\ihp_sg13g2"
python -B verification/run_lvs.py --private-pdk "$env:PLAIN_ANALOG_PRIVATE_PDK_HOME\ihp_sg13g2"
python -B verification/run_stdcells.py --private-pdk "$env:PLAIN_ANALOG_PRIVATE_PDK_HOME\ihp_sg13g2"
python -B verification/verify_all.py --private-pdk "$env:PLAIN_ANALOG_PRIVATE_PDK_HOME\ihp_sg13g2"
```

The installed `stdcells/` package follows the same portable contract used by
the GF180 and SKY130 packs. It exposes 21 core names and uses per-cell GDS
files extracted from the official 84-cell SG13G2 library. The remaining
official cells, Liberty views, IO cells and SRAM macros remain available from
the pinned upstream tree.

The registered layout entries are `main`, `cmos`, `hv`, `well`, `ring`,
`passives`, `via`, `io`, `access`, `rows`, `ota` and `release`. The `release`
entry combines the six core device suites and carries 44 full-replay
assertions. The application suites cover IO structures, routing access,
standard-cell rows and an OTA-style analog block. The native samples include both
`backend/samples/main.gds` and `backend/samples/release.gds`, and both pass the
public IHP DRC deck with 560 rules and zero violations. Official device-family
PCell implementations and the complete official verification tree are
supplied by the verified pinned upstream source mounted through
`PLAIN_ANALOG_PRIVATE_PDK_HOME`.

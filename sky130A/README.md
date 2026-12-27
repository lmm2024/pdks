# `sky130A` — SkyWater 130 nm CMOS Open PDK Adapter Pack

PlainAnalog **`plain-analog-pdk/1`** adapter pack for the open-source SkyWater SKY130A
130 nm CMOS process (`5M` backend stack with local interconnect, high-resistance poly,
and MIM capacitors).

See [`devices.csv`](devices.csv) · [`pdk.json`](pdk.json) · [`ORIGIN.md`](ORIGIN.md) · [`upstream.json`](upstream.json) · [RNL Usage](frontend/symbols/README.md).

## Capability Matrix

| Capability | Status | Tool | Scope & Notes |
| --- | --- | --- | --- |
| `models` | `external` | `ngspice` | Declared in [`upstream.json`](upstream.json) (~53.6 MB excluded from Git). Overlay from `open_pdks` / Volare or use the full GitHub Release tarball (`tt`, `ff`, `ss`, `fs`, `sf` corners). |
| `callbacks` | `partial` | `Magic Tcl / Python` | 60 `open_pdks` Magic Tcl device parameter checkers (dimensions in um). Requires Magic with Tcl plus `verification/shared/` overlay. |
| `symbols` | `ready` | `RNL 0.4` | 76 symbols, 249 pins in `pdk-sky130a` v0.1 (`rnl check` clean). |
| `layout` | `ready` | `Laylark 0.2` | 5-metal `Sky130A` class with 19 PCell methods and 6 verified suites (`main`, `io`, `access`, `rows`, `passives`, `ota` — 40 full assertions total). |
| `drc` | `partial` | `Magic / KLayout` | KLayout DRC decks (`sky130A_mr.drc`, `sky130A.lydrc`) + `sky130A.magicrc` included. Magic DRC requires `verification/shared/` overlay. |
| `lvs` | `partial` | `Magic + Netgen / KLayout` | Netgen `sky130A_setup.tcl` + KLayout `sky130.lvs` included. Magic extraction requires `verification/shared/` overlay. |
| `pex` | `external` | `Magic` | `sky130A.magicrc` + `plates.tcl` fixture included; requires `verification/shared/` Magic extraction tech overlay. |

## Quick Verification Commands

Run from this directory (`sky130A/`):

```bash
# RNL 0.4 symbol checks
(cd frontend/symbols && rnl check symbols.rnl && rnl check example.sp)

# Laylark 0.2 checks and full assertion replay (6 suites: main, io, access, rows, passives, ota)
(cd backend/laylark && laylark check --deep --config ota.json --production)
(cd backend/laylark && laylark build --config ota.json --production --out-dir /tmp/run-sky130A --check --check-level full --fail-on violation,unchecked)
(cd backend/laylark && laylark assert /tmp/run-sky130A/layout.gds /tmp/run-sky130A/check-evidence.json --check-level full --fail-on violation,unchecked)
```

Or run everything through the repository CLI:

```bash
python pdk.py check sky130A --tools --hashes --json
```

## Overlaying Upstream Models & Magic Tech Files

To assemble a complete self-contained `sky130A` pack with upstream SPICE models and Magic
tech files (e.g., from a local `open_pdks` or Volare installation):

```bash
python pdk.py pack sky130A --out dist/ --upstream-dir /path/to/open_pdks/sky130A
```

Note: `status: ready` or `partial` indicates packaged adapter availability and verified
sample flows; it does not imply foundry tape-out signoff.

# `gf180mcuD` — GlobalFoundries 180 nm MCU CMOS Open PDK Adapter Pack

PlainAnalog **`plain-analog-pdk/1`** adapter pack for the open-source GlobalFoundries
GF180MCU D 180 nm CMOS process (`5M` backend stack with 1.1 um top metal, 2 fF/um^2 MIM
capacitors, and 1 kohm/sq high-sheet-rho poly resistors).

See [`devices.csv`](devices.csv) · [`pdk.json`](pdk.json) · [`ORIGIN.md`](ORIGIN.md) · [`upstream.json`](upstream.json) · [RNL Usage](frontend/symbols/README.md).

## Capability Matrix

| Capability | Status | Tool | Scope & Notes |
| --- | --- | --- | --- |
| `models` | `external` | `ngspice / Xyce` | Declared in [`upstream.json`](upstream.json) (~3.1 MB excluded from Git). Overlay from `open_pdks` / Volare or use the full GitHub Release tarball. Note: MOS models use `mulu0` (requires ngspice 38+ or Xyce). |
| `callbacks` | `partial` | `Magic Tcl / Python` | 53 `open_pdks` Magic Tcl device parameter checkers (dimensions in um). Requires Magic with Tcl plus `verification/shared/` overlay. |
| `symbols` | `ready` | `RNL 0.4` | 73 symbols, 213 pins in `pdk-gf180mcud` v0.1 (`rnl check` clean). |
| `layout` | `ready` | `Laylark 0.2` | 5-metal `Gf180McuD` class with 19 PCell methods and 6 verified suites (`main`, `io`, `access`, `rows`, `passives`, `ota` — 40 full assertions total). |
| `drc` | `partial` | `Magic / KLayout` | KLayout GF180MCU DRC deck (`gf180mcu.drc` + `rule_decks/`) + `gf180mcuD.magicrc` included. Magic DRC requires `verification/shared/` overlay. |
| `lvs` | `partial` | `Magic + Netgen / KLayout` | Netgen `gf180mcuD_setup.tcl` + KLayout `gf180mcu.lvs` included. Magic extraction requires `verification/shared/` overlay. |
| `pex` | `external` | `Magic` | `gf180mcuD.magicrc` + `plates.tcl` fixture included; requires `verification/shared/` Magic extraction tech overlay. |

## Quick Verification Commands

Run from this directory (`gf180mcuD/`):

```bash
# RNL 0.4 symbol checks
(cd frontend/symbols && rnl check symbols.rnl && rnl check example.sp)

# Laylark 0.2 checks and full assertion replay (6 suites: main, io, access, rows, passives, ota)
(cd backend/laylark && laylark check --deep --config ota.json --production)
(cd backend/laylark && laylark build --config ota.json --production --out-dir /tmp/run-gf180mcuD --check --check-level full --fail-on violation,unchecked)
(cd backend/laylark && laylark assert /tmp/run-gf180mcuD/layout.gds /tmp/run-gf180mcuD/check-evidence.json --check-level full --fail-on violation,unchecked)
```

Or run everything through the repository CLI:

```bash
python pdk.py check gf180mcuD --tools --hashes --json
```

## Overlaying Upstream Models & Magic Tech Files

To assemble a complete self-contained `gf180mcuD` pack with upstream SPICE models and Magic
tech files (e.g., from a local `open_pdks` or Volare installation):

```bash
python pdk.py pack gf180mcuD --out dist/ --upstream-dir /path/to/open_pdks/gf180mcuD
```

Note: `status: ready` or `partial` indicates packaged adapter availability and verified
sample flows; it does not imply foundry tape-out signoff.

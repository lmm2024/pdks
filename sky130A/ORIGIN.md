# Origin and Licensing — `sky130A`

## Upstream Sources

- **SkyWater SKY130 Open PDK** (`sky130A`, 130 nm CMOS, local interconnect + high-resistance
  poly + 5-metal stack + MIM capacitors):
  - Upstream foundry PDK: <https://github.com/google/skywater-pdk>
  - Packaged via `open_pdks` `1.0.620` (commit `2fdf40d5736413bb321c31418462aefc17b919b8`,
    <https://github.com/RTimothyEdwards/open_pdks>)
  - `sky130_fd_pr` commit: `29b55153fd9f4badef05a02667184b81789d1f61`
  - `xschem_sky130` commit: `2bfd7d654e12492d47986b78e68bb770e633b5da`
  - `klayout_sky130` commit: `4ea0975391feacbdac697bf07029d8908d292613`
- **RNL 0.4 Symbol Library** (`frontend/symbols/`):
  - Converted from `open_pdks` / `xschem_sky130` primitive device symbols (`76` cells,
    `249` logical pins), preserving visible port names and ordering.
- **Laylark 0.2 Process Generators & Evaluation Suites** (`backend/laylark/`):
  - Derived from Laylark 0.2 open-PDK SKY130 reference generators (`Sky130A`, `OpenCmos`,
    `Cmos5M`, 5T-OTA + MIM case, tap and passive fixtures), encoding open SKY130A
    layer numbers and public design rules.
- **Magic Tcl Callbacks & Verification Decks** (`frontend/callbacks/`, `verification/`):
  - Extracted from `open_pdks` `sky130A` Magic Tcl device generators, Netgen LVS setup,
    and KLayout DRC/LVS rule decks. Relative paths are used in `sky130A.magicrc` so the
    pack has no hardcoded host paths.

## Licenses

- SkyWater SKY130 PDK, `open_pdks`, `xschem_sky130`, Netgen setup, and KLayout LVS decks:
  **Apache License 2.0** (full text in [`LICENSE-PDK-APACHE-2.0`](LICENSE-PDK-APACHE-2.0)).
- KLayout SKY130 MR DRC deck (`verification/drc/klayout/sky130A_mr.drc`):
  **GNU General Public License v3.0** as distributed by its upstream authors (full text in
  [`LICENSE-GPL-3.0`](LICENSE-GPL-3.0)).
- PlainAnalog packaging scripts and manifests: **MIT License** (see repository root `LICENSE`).

## Excluded Large Upstream Trees

To keep the `plain-analog/pdks` Git history lean (~1.3 MB for this adapter pack vs ~63 MB
full), raw upstream SPICE models (`frontend/models/`, ~53.6 MB) and Magic `.tech`/`.mag`
primitives (`verification/shared/`, ~8.6 MB) are excluded from Git and indexed in
[`upstream.json`](upstream.json). Full bundled tarballs are assembled for GitHub Releases
using `python pdk.py pack sky130A --out dist --upstream-dir <local_sky130A_dir>`.

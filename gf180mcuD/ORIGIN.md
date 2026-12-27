# Origin and Licensing — `gf180mcuD`

## Upstream Sources

- **GlobalFoundries GF180MCU D Open PDK** (`gf180mcuD`, 180 nm MCU CMOS, 5-metal stack +
  1.1 um thick top metal + 2 fF/um^2 MIM capacitors + 1 kohm/sq high-sheet-rho poly):
  - Upstream foundry PDK: <https://github.com/google/gf180mcu-pdk>
  - Packaged via `open_pdks` `1.0.620` (commit `2fdf40d5736413bb321c31418462aefc17b919b8`,
    <https://github.com/RTimothyEdwards/open_pdks>)
  - `gf180mcu_pdk` commit: `a897aa30369d3bcec87d9d50ce9b01f320f854ef`
  - `gf180mcu_fd_pr` commit: `ad8d90a375cc3d2d55e3d7b78f42e96964654e75`
  - `gf180mcu_fd_pv` commit: `0df548b2ba5a255b6a914b107d89bd7ed1063a39`
- **RNL 0.4 Symbol Library** (`frontend/symbols/`):
  - Converted from `open_pdks` / `gf180mcu_fd_pr` Xschem device symbols (`73` cells,
    `213` logical pins), preserving visible port names and ordering.
- **Laylark 0.2 Process Generators & Evaluation Suites** (`backend/laylark/`):
  - Derived from Laylark 0.2 open-PDK GF180MCU reference generators adapted to the
    5-metal `gf180mcuD` stack (`Gf180McuD`, `OpenCmos`, `Cmos5M`, 5T-OTA + MIM case,
    tap and passive fixtures).
- **Magic Tcl Callbacks & Verification Decks** (`frontend/callbacks/`, `verification/`):
  - Extracted from `open_pdks` `gf180mcuD` Magic Tcl device generators, Netgen LVS setup,
    and KLayout GF180MCU DRC/LVS decks (`gf180mcu_fd_pv`). Relative paths are used in
    `gf180mcuD.magicrc` so the pack has no hardcoded host paths.

## Licenses

- GlobalFoundries GF180MCU PDK, `open_pdks`, `gf180mcu_fd_pr`, `gf180mcu_fd_pv`,
  Netgen setup, and KLayout DRC/LVS decks: **Apache License 2.0** (full text in
  [`LICENSE-PDK-APACHE-2.0`](LICENSE-PDK-APACHE-2.0)).
- PlainAnalog packaging scripts and manifests: **MIT License** (see repository root `LICENSE`).

## Excluded Upstream Trees

For consistent lean adapter packaging alongside `sky130A`, upstream foundry SPICE models
(`frontend/models/`, ~3.1 MB) and Magic tech files (`verification/shared/`, ~0.23 MB) are
excluded from Git and indexed in [`upstream.json`](upstream.json). Full bundled tarballs
are assembled for GitHub Releases using
`python pdk.py pack gf180mcuD --out dist --upstream-dir <local_gf180mcuD_dir>`.

# IHP SG13G2 acceptance record

This record separates the PlainAnalog contract from the official upstream
implementation. A result is accepted only when the command exits with code 0.

## Pack contract

- `pdk.py check ihp_sg13g2 --tools --hashes --json`
- sealed TOA 0.3 technology object recorded in `pdk.json`
- locked TOA consumer check using the same technology contract as GF180 and SKY130
- RNL 0.4 symbol check
- Laylark full build and replay of `main`, `cmos`, `hv`, `well`, `ring`,
  `passives`, `via`, `io`, `access`, `rows`, `ota`, `complex` and combined `release`
  entries
- 44 assertions in the combined release fixture
- 118 device rows, 118 symbols and 554 logical pins
- native Laylark interface cells for all 34 analog/device rows
- callback verification for all device families
- official PyCell bridge verification for all 8 extracted device families and 32 packaged model libraries
- installed standard-cell package with 21 portable core names
- official standard-cell matrix with 21/21 DRC, 21/21 LVS and 21/21 PEX passes

## Full upstream source

`scripts/verify_upstream.py` checks the fixed commit
`84374023ee8b4b126bebbba67fcbada0a9c0ff0b`, every inventory subtree, file
count, byte count, official PyCell entry points and the ngspice model tree.
The complete inventory is 5,694 files and 811,444,511 bytes. The check and the
self-contained release writer handle Windows extended-length source paths.
The full source is mounted at `PLAIN_ANALOG_PRIVATE_PDK_HOME/ihp_sg13g2`.

## Executed local checks

- RNL 0.4 check passed with `C:\Users\asus\.plain-analog\bin\rnl.exe`.
- TOA export produced a locked `IHP_SG13G2` technology object and the TOA
  consumer test passed with the PlainAnalog offline contract.
- Laylark full build and replay passed for all 14 registered entries. The
  combined release entry passed 44/44 assertions.
- The native complex suite passed Laylark full replay, all 560 official IHP DRC
  rules with zero violations and RC-PEX with 36 extracted nets and no omitted
  unmatched nets. It covers NPN/PNP, diode and ESD process primitives,
  CMIM/RFCMIM/varicap, isolation, bondpad and public QA resistor geometries.
- Callback verification passed for 118 device rows, including 34 analog/device
  interfaces and 84 standard-cell interfaces, with 2 intentionally rejected
  out-of-range cases.
- ngspice TT, SS and FF smoke tests passed with exit code 0.
- The complete 34-device analog interface matrix passed 102/102 ngspice cases
  across TT, SS and FF using the pinned IHP model libraries and the complete
  OSDI runtime set, `psp103.osdi`, `psp103_nqs.osdi`, `r3_cmc.osdi` and
  `mosvar.osdi`. The result is stored in
  `verification/analog_devices_matrix.json`.
- The native analog interface Laylark suite passed full replay, all 560 IHP DRC
  rules with zero violations, and RC-PEX with 122 extracted nets and no omitted
  unmatched nets. The result is stored in `verification/analog_matrix.json`.
- IHP DRC passed 560 rules with zero violations.
- The combined native release GDS also passed the same 560-rule deck with zero
  violations.
- IHP LVS passed with 7 extracted and 7 schematic devices, 22 matched pins and
  zero mismatches.
- PlainAnalog RC PEX passed for the official LV NMOS fixture with 19 extracted
  nets and 6.1795 fF reported coupling/area capacitance.
- Native `main.gds` and combined `release.gds` both passed PlainAnalog RC PEX.
  The results are stored in `verification/native_pex_matrix.json`.
- Native LV PMOS now has a dedicated official DRC, LVS and PEX fixture. The
  existing official LV NMOS extraction fixture continues to pass LVS and PEX.
  Results are stored in `verification/native_devices_matrix.json`.
- The official bridge check found all eight BJT, capacitor, diode, IO, HV MOS,
  LV MOS, resistor and utility family entry points, all 32 packaged model files,
  and compiled 43 pinned official PyCell sources. Runtime signoff is recorded
  by the separate DRC/LVS/PEX matrices. Results are stored in
  `verification/official_bridge_matrix.json`.
- The installed standard-cell matrix passed official IHP DRC for 21/21 cells,
  LVS for 19 logic cells plus two physical-only filler cells, and PlainAnalog
  RC PEX for 21/21 cells. The result is stored in
  `verification/stdcells_matrix.json`.
- The application matrix passed official IHP DRC and PlainAnalog RC PEX for
  IO, access, rows and OTA samples. The result is stored in
  `verification/application_matrix.json`.
- The official unit-device LVS matrix covers 48 pinned BJT, capacitor, diode,
  ESD, inductor, MOS, resistor, RF MOS and tap fixtures. 47 are raw matches.
  `dpantenna` has 70/70 matched devices, 72/72 matched pins and one WELL net
  pin-reporting difference in the upstream deck. The matrix accepts it only
  through a deterministic topology-equivalence predicate and keeps the raw
  mismatch fields. The result is stored in
  `verification/official_unit_lvs_matrix.json`.
- The installed `sg13g2_inv_1` CDL view passed ngspice TT, SS and FF smoke
  simulations with the packaged PSP103 model overlay.
- `verification/verify_all.py --private-pdk <path>` runs the pack check,
  callback verification, upstream inventory check and standard-cell matrix as
  one local acceptance entry point.

## Coverage boundary

The catalog is deliberately explicit. `native_exact` contains reviewed native
LV CMOS cells. `native_interface` exposes all 34 analog/device names through
real native Laylark cells. `native_generic` contains layer-correct reusable templates.
`native_adapter` contains DRC-checked wrappers for HV MOS, strips, taps, rings,
passives, vias and inverters. `native_complex` contains the new parameterized
complex process primitives and frozen public QA resistor geometries. The
official upstream PyCells remain the reference for mask-exact comparison,
technology-specific parameter sweeps and the full IO/SRAM collateral.

The delivery type is an adapter pack. The 21-cell portable standard-cell
interface is installed in the public pack. The full official 84-cell library,
IO, SRAM, Liberty, PyCell and verification data are resolved through the
pinned external IHP source tree. The self-contained release variant bundles
that exact pinned tree under `upstream/ihp_sg13g2/`, so deployment does not
require a separate source-tree download.

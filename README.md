# PlainAnalog PDK packs

Start with [mock180](mock180/README.md) for a self-contained, 1.8 V teaching
flow. The same five-transistor OTA netlist drives ngspice, RNL, Laylark
parameter checks and the layout comparison. The mock processes are
**placeholders only. Never use them for tapeout.**

## Quick start

The manager runs on Python 3.9+ with the standard library. Full verification
also needs RNL Core 0.7 with RNL 0.4, Laylark 0.2 with placeholder and
non-rendered pin support, ngspice (tested with 47), and the Python
`klayout` package. Put the tools on PATH or set RNL_CLI, LAYLARK_CLI and
NGSPICE_CLI to their executables. A fresh Python environment can install
the headless dependency with `python -m pip install klayout`.

~~~sh
python pdk.py list --json
python pdk.py show mock180
python pdk.py device mock180 nch --json
python pdk.py check mock180 --tools --hashes --json
python mock180/frontend/models/verify.py
python mock180/verification/run_klayout.py --self-test
python pdk.py pack mock180 --out dist
~~~

To reproduce the OTA, use a fresh output directory. All commands below
run from the repository root.

~~~sh
rnl check mock180/backend/laylark/app/ota.spi
laylark build --config mock180/backend/laylark/ota.json --out-dir out/ota --check --check-level full --fail-on violation,unchecked
laylark assert out/ota/layout.gds out/ota/check-evidence.json --check-level full --fail-on violation,unchecked
python mock180/verification/run_klayout.py drc --gds out/ota/layout.gds --top ota --json
python mock180/verification/run_klayout.py lvs --gds out/ota/layout.gds --top ota --schematic mock180/backend/laylark/app/ota.spi --subckt ota --json
~~~

## Catalog

The seven [OpenPDK](https://github.com/ted-team/openpdk) packs each ship
eight devices, 17 drawing layers, four metals, a 1 nm DBU, three simulation
corners and three layout suites. The node names identify teaching examples.
The two independent open-process adapters rely on external overlays for
large models and some verification tools.

| Pack | Kind | Nominal VDD | Grid | Scope |
| --- | --- | --- | --- | --- |
| [mini](mini/README.md) | complete | 1.2 V | 5 nm | Compact teaching example |
| [mock180](mock180/README.md) | complete | 1.8 V | 5 nm | Primary reference |
| [mock130](mock130/README.md) | complete | 1.2 V | 5 nm | Synthetic |
| [mock90](mock90/README.md) | complete | 1.2 V | 5 nm | Synthetic |
| [mock65](mock65/README.md) | complete | 1.2 V | 5 nm | Synthetic |
| [mock40](mock40/README.md) | complete | 1.1 V | 5 nm | Synthetic |
| [mock28](mock28/README.md) | complete | 0.9 V | 1 nm | Synthetic |
| [sky130A](sky130A/README.md) | adapter | See manifest | 5 nm | 76 symbols, six layout suites |
| [gf180mcuD](gf180mcuD/README.md) | adapter | See manifest | 5 nm | 73 symbols, six layout suites |

### Reference interfaces

- Load `.lib "mock180/frontend/models/models.lib" tt` from the repository root.
  Sections are tt, ss and ff. Models are nch, pch, nch_lvt, pch_lvt, nch_hvt,
  pch_hvt, rpoly and mom. Load one pack at a time.
- [RNL package](mock180/frontend/symbols/symbols.rnl) `pdk-mock180`, version
  0.1, uses symbols such as `$MOCK180_nch`. The [device table](mock180/devices.csv)
  gives exact names, terminal order and callback keys.
- Mount [tech](mock180/backend/laylark/tech) as a placeholder root. Load
  `@pdk/tech.lyk` and bind `Tech`. Dimensions are in micrometres.
  The native MOS methods take **total** width. See the [pack guide](mock180/README.md)
  for SPICE conversion, passive dimensions and connection conventions.
- The three suites are main (gallery), ota and rc. The latter two include
  independent flat SPICE references. The headless runner checks a limited
  geometry and connectivity subset. No mock includes PEX or signoff decks.

## Build and convert

- [Engineer guide](docs/HOW_TO_BUILD_A_PDK.md)
- [Agent procedure](docs/CONVERT_PDK_FOR_AGENTS.md)
- [Starter](_template/README.md) and [manifest schema](schemas/pdk-v1.schema.json)

~~~sh
python pdk.py init lab180 --kind synthetic --out out
python pdk.py check out/lab180 --tools --hashes --json
python -B scripts/test_starter.py
python pdk.py check --tools --hashes --json
~~~

`check --tools` runs shipped code. Review unfamiliar packs first. For the
mock packs this runs all simulation corners, default callbacks, RNL checks,
full Laylark builds and replays, sample comparison, style rendering and
KLayout verification. It separately expects production mode to reject mock
roots. A complete directory can still have partial verification coverage.
For adapters, a successful check covers only declared local tests.

Keep restricted inputs and generated private bindings outside public
repositories. The repository code and teaching packs are MIT licensed.
See [third-party notices](THIRD-PARTY-LICENSES.txt) and individual pack
licenses for OpenPDK attribution and the adapter licenses.

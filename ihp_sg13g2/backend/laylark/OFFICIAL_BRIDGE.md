# Official IHP device bridge

The PlainAnalog pack exposes native Laylark primitives for the portable CMOS,
passive, tap, ring and via cells. Complex IHP devices use the official PyCell
implementation from the pinned upstream tree. This is an executable bridge,
not an undocumented path convention.

Run the bridge check before using an external device family:

```powershell
python -B scripts/verify_official_bridge.py `
  --private-pdk "$env:PLAIN_ANALOG_PRIVATE_PDK_HOME\ihp_sg13g2" --json
```

The check verifies the official PyCell modules for every device family in the
pack inventory, the IHP DRC/LVS and Netgen trees, the standard-cell, IO and
SRAM libraries, and all packaged Ngspice model files. It also compiles every
pinned official PyCell Python source. Runtime DRC, LVS and PEX signoff is
recorded by the separate native-device, application and standard-cell matrices.
The generated bridge evidence is `verification/official_bridge_matrix.json`.

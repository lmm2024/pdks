# SG13G2 model overlay

This directory contains the complete public ngspice model library set copied from IHP SG13G2 commit `84374023ee8b4b126bebbba67fcbada0a9c0ff0b`. `device_families.json` and the root `devices.csv` are generated from every unique `.subckt` header. The nested `libs.tech/ngspice/models` path is the canonical source layout. The six LV MOS files are also mirrored at this directory root for compatibility with older smoke scripts.

The complete analog-device smoke requires a PlainAnalog ngspice runtime with
all four IHP OSDI plug-ins, `psp103.osdi`, `psp103_nqs.osdi`, `r3_cmc.osdi`
and `mosvar.osdi`. The two PSP103 plug-ins alone cover the LV MOS and
standard-cell smoke and are insufficient for the resistor and high-voltage
varactor rows.

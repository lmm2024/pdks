#!/usr/bin/env python3
"""Simulate the installed INV_X1 standard-cell CDL view across corners."""
from __future__ import annotations
import argparse, json, os, shutil, subprocess, tempfile
from pathlib import Path

def main() -> int:
    ap = argparse.ArgumentParser(); ap.add_argument("--pack", type=Path, default=Path(__file__).resolve().parents[1]); ap.add_argument("--ngspice", type=Path, default=Path(os.environ.get("NGSPICE_EXE", "ngspice"))); ap.add_argument("--osdi-dir", type=Path, default=None); ap.add_argument("--corner", choices=("tt", "ss", "ff"), default="tt")
    args = ap.parse_args(); args.osdi_dir = args.osdi_dir or Path(os.environ.get("NGSPICE_OSDI_DIR", "")); pack = args.pack.resolve(); model_dir = pack / "frontend" / "models" / "libs.tech" / "ngspice" / "models"
    with tempfile.TemporaryDirectory(prefix="ihp_sg13g2_stdcells_") as td:
        run = Path(td)
        for name in ("cornerMOSlv.lib", "sg13g2_moslv_mod.lib", "sg13g2_moslv_parm.lib", "sg13g2_moslv_mismatch.lib", "sg13g2_moslv_mod_mismatch.lib", "sg13g2_moslv_stat.lib"):
            shutil.copy2(model_dir / name, run / name)
        shutil.copy2(pack / "stdcells" / "cells.sp", run / "cells.sp")
        shutil.copy2(args.osdi_dir / "psp103.osdi", run / "psp103.osdi"); shutil.copy2(args.osdi_dir / "psp103_nqs.osdi", run / "psp103_nqs.osdi")
        (run / "spinit").write_text("* IHP standard-cell smoke\n", encoding="ascii")
        (run / "smoke.cir").write_text(f""".title IHP SG13G2 INV_X1 smoke {args.corner}
.lib cornerMOSlv.lib mos_{args.corner}
.include cells.sp
VDD vdd 0 1.2
VIN in 0 PULSE(0 1.2 0 10p 10p 0.5n 1n)
XINV out in vdd 0 sg13g2_inv_1
Cload out 0 10f
.tran 1p 2n
.control
pre_osdi psp103.osdi
pre_osdi psp103_nqs.osdi
run
meas tran out_max MAX v(out)
meas tran out_min MIN v(out)
quit
.endc
.end
""", encoding="ascii")
        proc = subprocess.run([str(args.ngspice), "-b", "smoke.cir"], cwd=run, text=True, capture_output=True)
        output = proc.stdout + proc.stderr; bad = [line for line in output.splitlines() if any(token in line.lower() for token in ("error:", "fatal", "unknown model", "warning:"))]
        result = {"schema":"ihp-sg13g2-stdcells-ngspice-smoke/1", "corner":args.corner, "exit_code":proc.returncode, "ok":proc.returncode == 0 and not bad, "diagnostics":bad, "measurements":[line.strip() for line in output.splitlines() if line.strip().startswith(("out_max", "out_min"))]}
        if not result["ok"]:
            result["tail"] = output[-4000:]
        print(json.dumps(result, indent=2)); return 0 if result["ok"] else 1

if __name__ == "__main__": raise SystemExit(main())

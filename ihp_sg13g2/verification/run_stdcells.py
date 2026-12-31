#!/usr/bin/env python3
"""Run DRC, LVS and PEX for every installed IHP core standard cell."""
from __future__ import annotations
import argparse, json, os, shutil, subprocess
from pathlib import Path

def run_json(command: list[str], cwd: Path) -> dict:
    proc = subprocess.run(command, cwd=cwd, text=True, capture_output=True)
    text = proc.stdout.strip()
    start = text.find("{")
    result = json.loads(text[start:]) if start >= 0 else {"ok": False, "error": proc.stderr[-2000:]}
    result["returncode"] = proc.returncode
    return result

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--private-pdk", type=Path, default=None)
    ap.add_argument("--out", type=Path, default=Path("verification/stdcells_matrix.json"))
    ap.add_argument("--skip-drc", action="store_true")
    args = ap.parse_args()
    root = Path(__file__).resolve().parents[1]
    pdk = args.private_pdk or Path(os.environ["PLAIN_ANALOG_PRIVATE_PDK_HOME"]) / "ihp_sg13g2"
    exe = shutil.which("pa-verify") or shutil.which("pa-verify.exe")
    if not exe:
        raise SystemExit("pa-verify is not on PATH")
    catalog = json.loads((root / "stdcells" / "catalog.json").read_text(encoding="utf-8"))
    drc_deck = pdk / "libs.tech" / "klayout" / "tech" / "drc" / "ihp-sg13g2.drc"
    lvs_deck = pdk / "libs.tech" / "klayout" / "tech" / "lvs" / "sg13g2.lvs"
    results = {"schema": "plain-analog-stdcells-verification/1", "pdk": "ihp_sg13g2", "cells": {}}
    for logical, cell in catalog["cells"].items():
        gds = root / "stdcells" / cell["gds"]
        cdl = root / "stdcells" / cell["cdl"]
        top = cell["master"]
        entry = {}
        if not args.skip_drc:
            entry["drc"] = run_json([exe, "drc", "--pdk", str(pdk), "--gds", str(gds), "--top", top, "--deck", str(drc_deck), "--json"], root)
        if cell["inputs"] or cell["outputs"]:
            entry["lvs"] = run_json([exe, "lvs", "--pdk", str(pdk), "--gds", str(gds), "--schematic", str(cdl), "--top", top, "--subckt", top, "--deck", str(lvs_deck), "--json"], root)
        else:
            entry["lvs"] = {"ok": True, "skipped": True, "reason": "physical-only filler cell has no extracted devices"}
        pex_out = root / "verification" / "samples" / "stdcells" / f"{logical}.sp"
        pex_out.parent.mkdir(parents=True, exist_ok=True)
        entry["pex"] = run_json([exe, "pex", "--pdk", str(pdk), "--gds", str(gds), "--top", top, "--out", str(pex_out), "--stack", str(root / "verification" / "pex" / "stack.json"), "--mode", "rc", "--coupling", "--json"], root)
        results["cells"][logical] = entry
    results["ok"] = all(v.get("drc", {"ok": True}).get("ok", False) and v["lvs"].get("ok", False) and v["pex"].get("ok", False) for v in results["cells"].values())
    results["summary"] = {"cells": len(results["cells"]), "drc_ok": sum(v.get("drc", {"ok": True}).get("ok", False) for v in results["cells"].values()), "lvs_ok": sum(v["lvs"].get("ok", False) for v in results["cells"].values()), "pex_ok": sum(v["pex"].get("ok", False) for v in results["cells"].values())}
    args.out.parent.mkdir(parents=True, exist_ok=True); args.out.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8", newline="\r\n")
    print(json.dumps({"ok": results["ok"], "summary": results["summary"], "out": str(args.out)}, indent=2))
    return 0 if results["ok"] else 1

if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Run DRC and RC-PEX on the IHP application-level Laylark samples."""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
from pathlib import Path

CASES = {"io": "io_suite", "access": "access_suite", "rows": "rows_suite", "ota": "ota_suite"}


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
    ap.add_argument("--out", type=Path, default=Path("verification/application_matrix.json"))
    args = ap.parse_args()
    root = Path(__file__).resolve().parents[1]
    pdk = args.private_pdk or Path(os.environ["PLAIN_ANALOG_PRIVATE_PDK_HOME"]) / "ihp_sg13g2"
    exe = shutil.which("pa-verify") or shutil.which("pa-verify.exe")
    if not exe:
        raise SystemExit("pa-verify is not on PATH")
    deck = pdk / "libs.tech" / "klayout" / "tech" / "drc" / "ihp-sg13g2.drc"
    result = {"schema": "ihp-sg13g2-application-verification/1", "pdk": "ihp_sg13g2", "cases": {}}
    for name, top in CASES.items():
        gds = root / "backend" / "samples" / f"{name}.gds"
        pex_out = root / "verification" / "samples" / f"application_{name}_pex.sp"
        drc = run_json([exe, "drc", "--pdk", str(pdk), "--gds", str(gds), "--top", top, "--deck", str(deck), "--json"], root)
        pex = run_json([exe, "pex", "--pdk", str(pdk), "--gds", str(gds), "--out", str(pex_out), "--stack", str(root / "verification/pex/stack.json"), "--mode", "rc", "--coupling", "--json"], root)
        result["cases"][name] = {"drc": drc, "pex": pex}
    result["ok"] = all(item["drc"].get("ok", False) and item["pex"].get("ok", False) for item in result["cases"].values())
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8", newline="\r\n")
    print(json.dumps({"ok": result["ok"], "cases": list(result["cases"]), "out": str(args.out)}, indent=2))
    return 0 if result["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())

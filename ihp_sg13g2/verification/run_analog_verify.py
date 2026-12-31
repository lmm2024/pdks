#!/usr/bin/env python3
"""Build and sign off the complete native analog interface Laylark suite."""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path


def run_json(command: list[str], cwd: Path) -> dict:
    proc = subprocess.run(command, cwd=cwd, text=True, capture_output=True)
    text = proc.stdout.strip()
    start = text.find("{")
    result = json.loads(text[start:]) if start >= 0 else {"ok": False, "error": proc.stderr[-2000:]}
    result["returncode"] = proc.returncode
    return result


def stable(result: dict) -> dict:
    """Drop machine-specific file names and preserve signoff facts."""
    return {
        "ok": bool(result.get("ok")),
        "rules_checked": result.get("rules_checked"),
        "total_violations": result.get("total_violations"),
        "violations": result.get("violations", {}),
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--private-pdk", type=Path, default=None)
    ap.add_argument("--out", type=Path, default=None)
    args = ap.parse_args()
    root = Path(__file__).resolve().parents[1]
    pdk = args.private_pdk or Path(os.environ["PLAIN_ANALOG_PRIVATE_PDK_HOME"]) / "ihp_sg13g2"
    pa_verify = shutil.which("pa-verify") or shutil.which("pa-verify.exe")
    laylark = os.environ.get("LAYLARK_CLI") or shutil.which("laylark") or shutil.which("laylark.exe")
    if not pa_verify:
        raise SystemExit("pa-verify is not on PATH")
    if not laylark:
        raise SystemExit("laylark is not on PATH and LAYLARK_CLI is unset")
    deck = pdk / "libs.tech" / "klayout" / "tech" / "drc" / "ihp-sg13g2.drc"
    result = {"schema": "ihp-sg13g2-analog-verification/1", "pdk": "ihp_sg13g2", "cases": {}}
    with tempfile.TemporaryDirectory(prefix="ihp-sg13g2-analog-", dir=root / "verification") as temp:
        out_dir = Path(temp) / "laylark"
        build = subprocess.run(
            [laylark, "build", "--config", str(root / "backend/laylark/analog.json"),
             "--out-dir", str(out_dir), "--check", "--check-level", "full",
             "--fail-on", "violation,unchecked", "--production"],
            cwd=root, text=True, capture_output=True,
        )
        result["cases"]["laylark"] = {
            "ok": build.returncode == 0,
            "returncode": build.returncode,
            "stdout": build.stdout[-2000:],
            "stderr": build.stderr[-2000:],
        }
        gds = out_dir / "layout.gds"
        if gds.is_file():
            drc = run_json(
                [pa_verify, "drc", "--pdk", str(pdk), "--gds", str(gds),
                 "--top", "analog_interface_suite", "--deck", str(deck), "--json"], root
            )
            result["cases"]["drc"] = stable(drc)
            pex_out = root / "verification" / "samples" / "analog_pex.sp"
            pex = run_json(
                [pa_verify, "pex", "--pdk", str(pdk), "--gds", str(gds),
                 "--top", "analog_interface_suite", "--out", str(pex_out),
                 "--stack", str(root / "verification/pex/stack.json"),
                 "--mode", "rc", "--coupling", "--json"], root
            )
            result["cases"]["pex"] = {
                "ok": bool(pex.get("ok")),
                "nets_extracted": pex.get("nets_extracted"),
                "total_cap_fF": pex.get("total_cap_fF"),
                "capacitors_count": pex.get("capacitors_count"),
                "resistors_count": pex.get("resistors_count"),
                "omitted_unmatched_nets": pex.get("omitted_unmatched_nets", []),
                "omitted_cap_fF": pex.get("omitted_cap_fF", 0.0),
                "omitted_res_ohm": pex.get("omitted_res_ohm", 0.0),
            }
        else:
            result["cases"]["drc"] = {"ok": False, "error": "Laylark did not produce layout.gds"}
            result["cases"]["pex"] = {"ok": False, "error": "Laylark did not produce layout.gds"}
    result["ok"] = all(bool(item.get("ok")) for item in result["cases"].values())
    output = args.out or (root / "verification/analog_matrix.json")
    if not output.is_absolute():
        output = root / output
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(json.dumps({"ok": result["ok"], "cases": list(result["cases"]), "out": str(output)}, indent=2))
    return 0 if result["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())

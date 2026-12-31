#!/usr/bin/env python3
"""Build and sign off the native complex-device Laylark suite."""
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
    result = {"schema": "ihp-sg13g2-complex-verification/1", "pdk": "ihp_sg13g2", "cases": {}}
    with tempfile.TemporaryDirectory(prefix="ihp-sg13g2-complex-", dir=root / "verification") as temp:
        out_dir = Path(temp) / "laylark"
        build = subprocess.run(
            [laylark, "build", "--config", str(root / "backend/laylark/complex.json"),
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
            result["cases"]["drc"] = run_json(
                [pa_verify, "drc", "--pdk", str(pdk), "--gds", str(gds), "--top", "complex_suite", "--deck", str(deck), "--json"], root
            )
            pex_out = root / "verification" / "samples" / "complex_pex.sp"
            pex_out.parent.mkdir(parents=True, exist_ok=True)
            pex_result = run_json(
                [pa_verify, "pex", "--pdk", str(pdk), "--gds", str(gds), "--top", "complex_suite",
                 "--out", str(pex_out), "--stack", str(root / "verification/pex/stack.json"),
                 "--mode", "rc", "--coupling", "--json"], root
            )
            # Keep evidence reproducible. pa-verify reports the absolute
            # output path, while the pack records a stable relative path.
            if "out_file" in pex_result:
                pex_result["out_file"] = "verification/samples/complex_pex.sp"
            result["cases"]["pex"] = pex_result
        else:
            result["cases"]["drc"] = {"ok": False, "error": "Laylark did not produce layout.gds"}
            result["cases"]["pex"] = {"ok": False, "error": "Laylark did not produce layout.gds"}
    result["ok"] = all(item.get("ok", False) for item in result["cases"].values())
    output = args.out or (root / "verification/complex_matrix.json")
    if not output.is_absolute():
        output = root / output
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(json.dumps({"ok": result["ok"], "cases": list(result["cases"]), "out": str(output)}, indent=2))
    return 0 if result["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())

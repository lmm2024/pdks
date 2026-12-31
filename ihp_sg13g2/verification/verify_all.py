#!/usr/bin/env python3
"""Single local acceptance entry point for the IHP SG13G2 PlainAnalog pack."""
from __future__ import annotations
import argparse, json, os, shutil, subprocess, sys, tempfile
from pathlib import Path

def run(command: list[str], cwd: Path) -> dict:
    proc = subprocess.run(command, cwd=cwd, text=True, capture_output=True)
    text = proc.stdout.strip(); start = text.find("{")
    result = json.loads(text[start:]) if start >= 0 else {"ok": proc.returncode == 0, "stdout": text[-2000:], "stderr": proc.stderr[-2000:]}
    result["returncode"] = proc.returncode; return result

def passed(value: object) -> bool:
    if isinstance(value, dict) and "ok" in value:
        return bool(value["ok"])
    if isinstance(value, dict):
        return all(passed(item) for item in value.values())
    return False

def main() -> int:
    ap = argparse.ArgumentParser(); ap.add_argument("--private-pdk", type=Path, default=None); ap.add_argument("--skip-stdcells", action="store_true"); ap.add_argument("--skip-ngspice", action="store_true")
    args = ap.parse_args(); root = Path(__file__).resolve().parents[1]; private = args.private_pdk or Path(os.environ.get("PLAIN_ANALOG_PRIVATE_PDK_HOME", "")) / "ihp_sg13g2"
    path = os.environ.get("PATH", ""); plain = Path.home() / ".plain-analog" / "bin"; os.environ["PATH"] = str(plain) + os.pathsep + path
    # Prefer the checkout-local CLI so the acceptance report validates this
    # exact pack revision. Keep the historical sibling fallback for older
    # experiment directories that do not contain the repository CLI.
    pdk_cli = root.parent / "pdk.py"
    if not pdk_cli.is_file():
        pdk_cli = root.parents[1] / "pdks_tools" / "pdk.py"
    report = {"schema": "ihp-sg13g2-acceptance/1", "pdk": "ihp_sg13g2", "steps": {}}
    report["steps"]["pack"] = run([sys.executable, str(pdk_cli), "check", str(root), "--tools", "--hashes", "--json"], root)
    report["steps"]["callbacks"] = run([sys.executable, str(root / "frontend/callbacks/callback.py"), "verify"], root)
    if report["steps"]["callbacks"].get("status") == "ok":
        report["steps"]["callbacks"]["ok"] = True
    report["steps"]["upstream"] = run([sys.executable, str(root / "scripts/verify_upstream.py"), str(private), "--json"], root)
    report["steps"]["official_bridge"] = run([sys.executable, str(root / "scripts/verify_official_bridge.py"), "--private-pdk", str(private), "--json"], root)
    report["steps"]["native_pex"] = run([sys.executable, str(root / "verification/run_native_pex.py"), "--private-pdk", str(private)], root)
    report["steps"]["native_devices"] = run([sys.executable, str(root / "verification/run_native_devices.py"), "--private-pdk", str(private)], root)
    report["steps"]["applications"] = run([sys.executable, str(root / "verification/run_application_verify.py"), "--private-pdk", str(private)], root)
    report["steps"]["complex"] = run([sys.executable, str(root / "verification/run_complex_verify.py"), "--private-pdk", str(private)], root)
    if not args.skip_stdcells:
        report["steps"]["stdcells"] = run([sys.executable, str(root / "verification/run_stdcells.py"), "--private-pdk", str(private)], root)
    if not args.skip_ngspice:
        ngspice = shutil.which("ngspice")
        osdi = os.environ.get("NGSPICE_OSDI_DIR")
        if ngspice and osdi:
            report["steps"]["ngspice"] = {}
            for corner in ("tt", "ss", "ff"):
                report["steps"]["ngspice"][corner] = run([sys.executable, str(root / "tests/ngspice_smoke.py"), "--pack", str(root), "--ngspice", ngspice, "--osdi-dir", osdi, "--corner", corner], root)
            report["steps"]["stdcells_ngspice"] = {}
            for corner in ("tt", "ss", "ff"):
                report["steps"]["stdcells_ngspice"][corner] = run([sys.executable, str(root / "tests/stdcells_smoke.py"), "--pack", str(root), "--ngspice", ngspice, "--osdi-dir", osdi, "--corner", corner], root)
        else:
            report["steps"]["ngspice"] = {"ok": True, "skipped": True, "reason": "set NGSPICE_OSDI_DIR and provide ngspice on PATH to run simulation smoke"}
    report["ok"] = all(passed(step) for step in report["steps"].values())
    print(json.dumps(report, indent=2)); return 0 if report["ok"] else 1

if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Single local acceptance entry point for the IHP SG13G2 PlainAnalog pack."""
from __future__ import annotations
import argparse, json, os, shutil, subprocess, sys, tempfile
import atexit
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


def resolve_private_pdk(root: Path, requested: Path | None) -> Path:
    """Resolve the official IHP tree for an external or self-contained pack.

    A normal checkout receives the tree from ``PLAIN_ANALOG_PRIVATE_PDK_HOME``
    or an explicit ``--private-pdk`` path.  A self-contained release has the
    same tree beside the pack at ``../upstream/ihp_sg13g2``.  Prefer an
    explicitly supplied valid tree, then the environment, and finally the
    bundled sibling so the documented one-file release can be replayed from
    its extraction directory without a second path rewrite.
    """
    candidates: list[Path] = []
    if requested is not None:
        candidates.append(requested.expanduser())
    env = os.environ.get("PLAIN_ANALOG_PRIVATE_PDK_HOME")
    if env:
        candidates.append(Path(env).expanduser() / "ihp_sg13g2")
    candidates.append(root.parent / "upstream" / "ihp_sg13g2")
    for candidate in candidates:
        candidate = candidate.expanduser()
        # Test the spelling supplied by the caller first.  The local
        # validation setup uses a Windows junction so the full upstream tree
        # can be swapped without copying it into the pack.  Resolving that
        # junction crosses the Windows MAX_PATH boundary for some official
        # unit fixtures, so keep the link spelling for all downstream tools.
        if (candidate / "libs.tech").is_dir():
            return candidate.absolute()
        try:
            resolved = candidate.resolve()
        except OSError:
            resolved = candidate
        if (resolved / "libs.tech").is_dir():
            return candidate.absolute()
    details = ", ".join(str(candidate) for candidate in candidates)
    raise SystemExit(
        "IHP upstream tree was not found. Pass --private-pdk, set "
        "PLAIN_ANALOG_PRIVATE_PDK_HOME, or unpack the self-contained release. "
        f"Checked: {details}"
    )

def main() -> int:
    ap = argparse.ArgumentParser(); ap.add_argument("--private-pdk", type=Path, default=None); ap.add_argument("--skip-stdcells", action="store_true"); ap.add_argument("--skip-ngspice", action="store_true")
    args = ap.parse_args(); root = Path(__file__).resolve().parents[1]; private = resolve_private_pdk(root, args.private_pdk)
    path = os.environ.get("PATH", ""); plain = Path.home() / ".plain-analog" / "bin"; os.environ["PATH"] = str(plain) + os.pathsep + path
    # Prefer the checkout-local CLI so the acceptance report validates this
    # exact pack revision. Keep the historical sibling fallback for older
    # experiment directories that do not contain the repository CLI.
    configured_pdk_cli = os.environ.get("PLAIN_ANALOG_PDK_CLI")
    pdk_cli = Path(configured_pdk_cli).expanduser() if configured_pdk_cli else root.parent / "pdk.py"
    if not pdk_cli.is_file():
        pdk_cli = root.parents[1] / "pdks_tools" / "pdk.py"
    # Verification reports contain tool paths and pack identifiers emitted by
    # the runtime. Keep those run-specific files outside the sealed pack so a
    # verification run never invalidates SHA256SUMS in a different checkout.
    report_dir = Path(tempfile.mkdtemp(prefix="ihp-sg13g2-verify-", dir=str(root.parent)))
    atexit.register(shutil.rmtree, report_dir, ignore_errors=True)
    def report_path(name: str) -> str:
        return str(report_dir / name)

    report = {"schema": "ihp-sg13g2-acceptance/1", "pdk": "ihp_sg13g2", "steps": {}}
    report["steps"]["pack"] = run([sys.executable, str(pdk_cli), "check", str(root), "--tools", "--hashes", "--json"], root)
    report["steps"]["callbacks"] = run([sys.executable, str(root / "frontend/callbacks/callback.py"), "verify"], root)
    if report["steps"]["callbacks"].get("status") == "ok":
        report["steps"]["callbacks"]["ok"] = True
    report["steps"]["upstream"] = run([sys.executable, str(root / "scripts/verify_upstream.py"), str(private), "--json"], root)
    report["steps"]["official_bridge"] = run([sys.executable, str(root / "scripts/verify_official_bridge.py"), "--private-pdk", str(private), "--out", report_path("official_bridge_matrix.json"), "--json"], root)
    report["steps"]["native_pex"] = run([sys.executable, str(root / "verification/run_native_pex.py"), "--private-pdk", str(private), "--out", report_path("native_pex_matrix.json")], root)
    report["steps"]["native_devices"] = run([sys.executable, str(root / "verification/run_native_devices.py"), "--private-pdk", str(private), "--out", report_path("native_devices_matrix.json")], root)
    report["steps"]["applications"] = run([sys.executable, str(root / "verification/run_application_verify.py"), "--private-pdk", str(private), "--out", report_path("application_matrix.json")], root)
    report["steps"]["complex"] = run([sys.executable, str(root / "verification/run_complex_verify.py"), "--private-pdk", str(private), "--out", report_path("complex_matrix.json")], root)
    report["steps"]["analog_layout"] = run([sys.executable, str(root / "verification/run_analog_verify.py"), "--private-pdk", str(private), "--out", report_path("analog_matrix.json")], root)
    if not args.skip_stdcells:
        report["steps"]["stdcells"] = run([sys.executable, str(root / "verification/run_stdcells.py"), "--private-pdk", str(private), "--out", report_path("stdcells_matrix.json")], root)
    if not args.skip_ngspice:
        ngspice = shutil.which("ngspice")
        osdi = os.environ.get("NGSPICE_OSDI_DIR")
        if ngspice and osdi:
            report["steps"]["analog_devices_ngspice"] = run([
                sys.executable,
                str(root / "tests/analog_devices_smoke.py"),
                "--pack", str(root),
                "--ngspice", ngspice,
                "--osdi-dir", osdi,
                "--upstream-root", str(private),
                "--out", report_path("analog_devices_matrix.json"),
            ], root)
            report["steps"]["ngspice"] = {}
            for corner in ("tt", "ss", "ff"):
                report["steps"]["ngspice"][corner] = run([sys.executable, str(root / "tests/ngspice_smoke.py"), "--pack", str(root), "--ngspice", ngspice, "--osdi-dir", osdi, "--corner", corner], root)
            report["steps"]["stdcells_ngspice"] = {}
            for corner in ("tt", "ss", "ff"):
                report["steps"]["stdcells_ngspice"][corner] = run([sys.executable, str(root / "tests/stdcells_smoke.py"), "--pack", str(root), "--ngspice", ngspice, "--osdi-dir", osdi, "--corner", corner], root)
        else:
            report["steps"]["ngspice"] = {"ok": True, "skipped": True, "reason": "set NGSPICE_OSDI_DIR and provide ngspice on PATH to run simulation smoke"}
    report["steps"]["official_unit_lvs"] = run([
        sys.executable,
        str(root / "verification/run_complex_lvs.py"),
        "--private-pdk", str(private),
        "--out", report_path("official_unit_lvs_matrix.json"),
    ], root)
    report["ok"] = all(passed(step) for step in report["steps"].values())
    print(json.dumps(report, indent=2)); return 0 if report["ok"] else 1

if __name__ == "__main__":
    raise SystemExit(main())

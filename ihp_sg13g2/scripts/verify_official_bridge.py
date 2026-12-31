#!/usr/bin/env python3
"""Verify that every external IHP device family has its official bridge tree."""
from __future__ import annotations

import argparse
import json
import py_compile
import tempfile
from pathlib import Path

FAMILY_FILES = {
    "bjt": ("ihp/npn13G2_code.py", "ihp/pnpMPA_code.py"),
    "capacitor": ("ihp/cmim_code.py", "ihp/rfcmim_code.py", "ihp/SVaricap_code.py"),
    "diode": ("ihp/dantenna_code.py", "ihp/dpantenna_code.py", "ihp/schottky_code.py", "ihp/esd_code.py"),
    "io": ("ihp/bondpad_code.py",),
    "mos_hv": ("ihp/nmosHV_code.py", "ihp/pmosHV_code.py"),
    "mos_lv": ("ihp/nmos_code.py", "ihp/pmos_code.py"),
    "resistor": ("ihp/rhigh_code.py", "ihp/rppd_code.py", "ihp/rsil_code.py", "ihp/tap1_code.py", "ihp/ptap1_code.py"),
    "utility": ("ihp/utility_functions.py", "ihp/isolbox_code.py"),
}

REQUIRED = (
    "libs.tech/klayout/python/sg13g2_pycell_lib",
    "libs.tech/klayout/python/sg13g2_pycell_lib/callbacks",
    "libs.tech/klayout/python/sg13g2_pycell_lib/native_pcells",
    "libs.tech/klayout/tech/drc",
    "libs.tech/klayout/tech/lvs",
    "libs.tech/netgen/ihp-sg13g2_setup.tcl",
    "libs.tech/ngspice/models",
    "libs.ref/sg13g2_stdcell",
    "libs.ref/sg13g2_io",
    "libs.ref/sg13g2_sram",
)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--private-pdk", type=Path, required=True)
    ap.add_argument("--pack", type=Path, default=Path(__file__).resolve().parents[1])
    ap.add_argument("--out", type=Path, default=None)
    ap.add_argument("--json", action="store_true", help="retain machine-readable output")
    args = ap.parse_args()
    upstream = args.private_pdk.resolve()
    pack = args.pack.resolve()
    inventory = json.loads((pack / "frontend/models/device_families.json").read_text(encoding="utf-8"))
    families = {d["family"] for d in inventory["devices"]}
    errors: list[str] = []
    required = {}
    for rel in REQUIRED:
        path = upstream / rel
        required[rel] = path.exists()
        if not path.exists():
            errors.append(f"missing required bridge path: {rel}")
    family_checks = {}
    pycell_root = upstream / "libs.tech/klayout/python/sg13g2_pycell_lib"
    for family in sorted(families):
        candidates = FAMILY_FILES.get(family, ())
        found = [rel for rel in candidates if (pycell_root / rel).is_file()]
        family_checks[family] = {"candidates": list(candidates), "found": found, "ok": bool(found)}
        if not found:
            errors.append(f"no official PyCell bridge found for family: {family}")
    model_files = inventory["model_files"]
    model_root = pack / "frontend/models/libs.tech/ngspice/models"
    model_ok = {name: (model_root / name).is_file() for name in model_files}
    missing_models = [name for name, ok in model_ok.items() if not ok]
    errors.extend(f"missing packaged model: {name}" for name in missing_models)
    source_files = sorted((pycell_root / "ihp").glob("*.py")) + sorted((pycell_root / "native_pcells").glob("*.py"))
    compile_errors = []
    with tempfile.TemporaryDirectory(prefix="ihp-sg13g2-pycell-") as tmp:
        for source in source_files:
            target = Path(tmp) / (source.stem + ".pyc")
            try:
                py_compile.compile(str(source), cfile=str(target), doraise=True)
            except py_compile.PyCompileError as exc:
                compile_errors.append(f"{source.name}: {exc.msg}")
    if compile_errors:
        errors.extend(f"official PyCell compile failure: {item}" for item in compile_errors)
    report = {
        "schema": "ihp-sg13g2-official-bridge/1",
        "pdk": "ihp_sg13g2",
        "upstream": "${PLAIN_ANALOG_PRIVATE_PDK_HOME}/ihp_sg13g2",
        "verification_scope": [
            "required upstream path presence",
            "official PyCell family entry-point presence",
            "official PyCell Python source compilation",
            "packaged Ngspice model-file presence",
        ],
        "runtime_signoff_matrices": [
            "verification/native_devices_matrix.json",
            "verification/application_matrix.json",
            "verification/stdcells_matrix.json",
            "verification/complex_matrix.json",
        ],
        "families": family_checks,
        "required_paths": required,
        "model_files": {"expected": len(model_files), "present": len(model_files) - len(missing_models), "ok": not missing_models},
        "pycell_sources": {"expected": len(source_files), "compiled": len(source_files) - len(compile_errors), "ok": not compile_errors, "errors": compile_errors},
        "ok": not errors,
        "errors": errors,
    }
    output = args.out or pack / "verification/official_bridge_matrix.json"
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8", newline="\r\n")
    print(json.dumps({"ok": report["ok"], "families": len(family_checks), "models": len(model_files), "out": str(output)}, indent=2))
    return 0 if report["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())

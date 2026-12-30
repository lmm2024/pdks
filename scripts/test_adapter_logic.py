"""Run switch vectors with a model overlay or a standalone unpacked release."""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess

from openpdk.test_logic import simulate

ROOT = Path(__file__).resolve().parents[1]


def verify(node, overlay, pack=None):
    models = overlay.resolve() / "libs.tech/ngspice"
    if node == "sky130A":
        vdd = 1.8
        includes = [f'.lib "{models.as_posix()}/sky130.lib.spice" tt']
    else:
        vdd = 5.0
        includes = [f'.include "{models.as_posix()}/design.ngspice"',
                    f'.lib "{models.as_posix()}/sm141064.ngspice" typical']
    return simulate((pack or ROOT / node) / "stdcells", vdd, includes)


def smoke(node, pack):
    manifest = json.loads((pack / "pdk.json").read_bytes())
    models = manifest["capabilities"]["models"]
    if manifest["id"] != node or manifest["pack_kind"] != "complete" or models["status"] != "ready":
        raise ValueError("Expected a complete model pack")
    result = subprocess.run([os.getenv("NGSPICE_CLI", "ngspice"), "-b", "smoke.cir"],
                            cwd=pack, capture_output=True, timeout=120)
    log = (result.stdout + result.stderr).decode("utf8", "replace")
    values = {k: float(v) for k, v in re.findall(r"(?im)^(supply|voh|vol|recovered)\s*=\s*([-+.e0-9]+)", log)}
    if result.returncode or len(values) != 4:
        raise RuntimeError("Missing inverter measurements\n" + log[-800:])
    vdd = values["supply"]
    if not (vdd > 0 and abs(values["vol"]) < 0.2*vdd and
            all(abs(values[k]-vdd) < 0.2*vdd for k in ("voh", "recovered"))):
        raise RuntimeError(f"Unexpected inverter levels: {values}")
    return values


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("node", choices=["sky130A", "gf180mcuD"])
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("overlay", nargs="?", type=Path, help="Variant root containing libs.tech/ngspice")
    source.add_argument("--unpacked", type=Path, help="Extracted pack root with models and logic")
    args = parser.parse_args()
    if args.unpacked:
        print(json.dumps(smoke(args.node, args.unpacked)))
        args.overlay = args.unpacked / "frontend/models"
    print(json.dumps(verify(args.node, args.overlay, args.unpacked)))

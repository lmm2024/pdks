"""Run the shared switch vectors with an installed open_pdks variant."""
import argparse
import json
from pathlib import Path

from openpdk.test_logic import simulate

ROOT = Path(__file__).resolve().parents[1]


def verify(node, overlay):
    models = overlay.resolve() / "libs.tech/ngspice"
    if node == "sky130A":
        vdd = 1.8
        includes = [f'.lib "{models.as_posix()}/sky130.lib.spice" tt']
    else:
        vdd = 5.0
        includes = [f'.include "{models.as_posix()}/design.ngspice"',
                    f'.lib "{models.as_posix()}/sm141064.ngspice" typical']
    return simulate(ROOT / node / "stdcells", vdd, includes)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("node", choices=["sky130A", "gf180mcuD"])
    parser.add_argument("overlay", type=Path, help="Variant root containing libs.tech/ngspice")
    args = parser.parse_args()
    print(json.dumps(verify(args.node, args.overlay)))

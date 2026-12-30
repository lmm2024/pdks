"""Exercise the SKY130 macro map with the project template and pa-verify."""
import argparse
import json
from pathlib import Path
import subprocess
import sys
import tempfile

import klayout.db as db

PACK = Path(__file__).resolve().parents[1] / "sky130A"
MAP = PACK / "verification/lvs/device_map.json"


def fixtures(tmp):
    inv = "sky130_fd_sc_hd__inv_1"
    yield inv, PACK / f"stdcells/gds/{inv}.gds", """A VGND VNB VPB VPWR Y
X1 Y A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X2 Y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15""", "VNB"

    layout = db.Layout()
    layout.read(str(PACK / "backend/samples/passives.gds"))
    for top, metal, source in (
        ("mim_6x6", 71, "a b\nX1 a b sky130_fd_pr__cap_mim_m3_1 w=6 l=6"),
        ("pres_w0p35_l4_n3", 68, """a b VSS
X1 a p VSS sky130_fd_pr__res_xhigh_po_0p35 w=0.35 l=4
X2 p q VSS sky130_fd_pr__res_xhigh_po_0p35 w=0.35 l=4
X3 q b VSS sky130_fd_pr__res_xhigh_po_0p35 w=0.35 l=4"""),
    ):
        cell = layout.cell(top)
        # Add labels at existing pin rectangles. All physical masks stay intact.
        pins = cell.shapes(layout.layer(metal, 16))
        assert pins.size() == 2
        for name, pin in zip("ab", pins.each()):
            cell.shapes(layout.layer(metal, 5)).insert(db.Text(name, db.Trans(pin.bbox().center())))
        gds = tmp / f"{top}.gds"
        cell.write(str(gds))
        yield top, gds, source, "VSS"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--template", type=Path, required=True, help="Project template checkout")
    parser.add_argument("--pa-verify", default="pa-verify")
    args = parser.parse_args()
    sys.path.insert(0, str(args.template.resolve() / "scripts"))
    from run_flow import _apply_lvs_device_map

    cli = [args.pa_verify]
    if args.pa_verify.endswith(".py"):
        cli = [sys.executable, "-B", args.pa_verify]
    with tempfile.TemporaryDirectory() as folder:
        tmp = Path(folder)
        for top, gds, source, substrate in fixtures(tmp):
            raw, mapped = tmp / "input.spi", tmp / "lvs.spi"
            original = f"* Macro regression\n.subckt {top} {source}\n.ends {top}\n"
            raw.write_text(original, encoding="ascii")
            _apply_lvs_device_map(raw, MAP, mapped)
            assert raw.read_text(encoding="ascii") == original
            options = []
            if top.startswith("pres_"):
                # The deck combines layout resistors in series by default.
                options = ["--var", "schematic_simplify=true"]
            cmd = [
                *cli, "lvs", "--pdk", PACK, "--gds", gds, "--top", top,
                "--schematic", mapped, "--var", f"lvs_sub={substrate}",
                "--report", tmp / f"{top}.lvsdb", "--extracted", tmp / f"{top}.ext", *options, "--json",
            ]
            report = json.loads(subprocess.check_output(cmd))
            assert report["ok"] and report["matched"], report
            print(f"{top} MATCH")
            if top.startswith("pres_"):
                raw.write_text(original.replace("res_xhigh", "res_high"), encoding="ascii")
                _apply_lvs_device_map(raw, MAP, mapped)
                failure = subprocess.run(cmd, stdout=subprocess.PIPE)
                report = json.loads(failure.stdout)
                assert failure.returncode and not report["matched"] and report["mismatches"] > 0
                print(f"{top} wrong resistor class detected")


if __name__ == "__main__":
    main()

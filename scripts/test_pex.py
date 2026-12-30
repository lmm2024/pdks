"""Check RC extraction with real PCell masks and an installed pa-verify CLI."""
import argparse
import json
from pathlib import Path
import subprocess
import sys
import tempfile

import klayout.db as db

from interconnect import synthetic

ROOT = Path(__file__).resolve().parents[1]


def read(path):
    return json.loads(path.read_bytes())


def extract(cli, tmp, pack, gds, *, schematic=None, control=False):
    out = tmp / "result.sp"
    cmd = [*cli, "pex", "--pdk", pack, "--gds", gds, "--mode", "rc", "--out", out, "--json"]
    if schematic:
        cmd += ["--schematic", schematic]
    if control:
        stack = read(pack / "verification/pex/stack.json")
        stack["exclude_device_regions"] = stack["exclude_device_regions"][:1]
        override = tmp / "gate-only.json"
        override.write_text(json.dumps(stack), encoding="utf8")
        cmd += ["--stack", override]
    result = json.loads(subprocess.check_output(cmd))
    assert result["ok"] and result["mode"] == "rc"
    return result, out.read_text(encoding="utf8")


def sample_cell(pack, sample, prefix):
    layout = db.Layout()
    layout.read(str(pack / f"backend/samples/{sample}.gds"))
    cap, = (c for c in layout.each_cell() if c.name.lower().startswith(prefix))
    return layout, cap


def check_mom(cli, tmp, pack):
    spec = read(pack / "process.json")
    assert synthetic(spec) == read(pack / "verification/pex/stack.json")
    # The single-metal sample keeps its explicit capacitor and the two
    # separately named nets on opposite sides of the poly resistor.
    result, spice = extract(cli, tmp, pack, pack / "backend/samples/rc.gds",
                            schematic=pack / "backend/laylark/app/rc.spi")
    assert set(result["per_net_res_ohm"]) == {"vin", "vout"}, result
    assert spice.count(" mom ") == 1 and "R_pex_ref " not in spice

    # Compare each external lead of the full M1..M4 comb against the
    # same wire alone. Each layer is measured on its own distinct nets.
    layout, cap = sample_cell(pack, "main", "mom_")
    marker = layout.layer(*spec["layers"]["MOM"])
    assert cap.shapes(marker).size() == 1
    wires = layout.create_cell("WIRES")
    fw = round(spec["d"]["mom_fw"] / layout.dbu)
    names = []
    for i in range(1, 5):
        layer = layout.layer(*spec["layers"][f"M{i}"])
        assert not cap.shapes(layer).is_empty()
        for end, y in enumerate((0, cap.bbox().top - fw)):
            name = f"wire_{i}_{end}"
            names.append(name)
            wires.shapes(layer).insert(db.Box(-4 * fw, y, 0, y + fw))
            wires.shapes(layer).insert(db.Text(name, -2 * fw, y + fw // 2))
    gds = tmp / "comb.gds"
    wires.write(str(gds))
    reference, _ = extract(cli, tmp, pack, gds)
    wires.insert(db.CellInstArray(cap.cell_index(), db.Trans()))
    wires.write(str(gds))
    actual, _ = extract(cli, tmp, pack, gds)
    for metric in ("per_net_res_ohm", "per_net_cap_fF"):
        for name in names:
            assert actual[metric][name] == reference[metric][name], (pack.name, metric, name)


def check_mim(cli, tmp, pack, top_layer):
    layout, cap = sample_cell(pack, "passives", "mim_")
    layer = layout.layer(*top_layer)
    pads = db.Region(cap.begin_shapes_rec(layer)).merged()
    left, right = sorted((p.bbox() for p in pads.each()), key=lambda b: b.left)
    for port, box in (("plate", left), ("rim", right)):
        cap.shapes(layer).insert(db.Text(port, db.Trans(box.center())))
    gds = tmp / "mim.gds"
    cap.write(str(gds))
    result, _ = extract(cli, tmp, pack, gds)
    assert {"plate", "rim"} <= result["per_net_cap_fF"].keys(), result


def check_poly(cli, tmp, pack, metal):
    layout, res = sample_cell(pack, "passives", "pres_")
    layer = layout.layer(*metal)
    # The series fixture has two single pads and two wider bridges.
    pads = db.Region(res.begin_shapes_rec(layer)).merged()
    a, b, *bridges = sorted((p.bbox() for p in pads.each()), key=lambda box: box.width())
    assert len(bridges) == 2 and a.width() == b.width() < bridges[0].width()
    for name, pad in (("rp", a), ("rn", b)):
        res.shapes(layer).insert(db.Text(name, db.Trans(pad.center())))
    gds = tmp / "poly.gds"
    res.write(str(gds))
    previous, _ = extract(cli, tmp, pack, gds, control=True)
    current, _ = extract(cli, tmp, pack, gds)
    ends = {"rp", "rn"}
    assert any(set(net.split(",")) == ends for net in previous["per_net_res_ohm"]), previous
    assert ends <= current["per_net_res_ohm"].keys(), current
    assert current["nets_extracted"] == previous["nets_extracted"] + 3, current


def check_logic(cli, tmp, pack):
    table = read(pack / "stdcells/catalog.json")["cells"]
    for name, view in table.items():
        gds = pack / "stdcells" / view["gds"]
        actual, _ = extract(cli, tmp, pack, gds)
        previous, _ = extract(cli, tmp, pack, gds, control=True)
        for metric in ("nets_extracted", "per_net_res_ohm", "per_net_cap_fF", "total_cap_fF"):
            assert actual[metric] == previous[metric], (name, metric)
    print(f"{pack.name}: {len(table)} standard-cell RC comparisons passed")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pa-verify", default="pa-verify", help="Executable or Python entry point")
    tool = parser.parse_args().pa_verify
    cli = [sys.executable, "-B", tool] if tool.endswith(".py") else [tool]
    with tempfile.TemporaryDirectory() as folder:
        tmp = Path(folder)
        for pack in sorted(ROOT.glob("mock[0-9]*")):
            check_mom(cli, tmp, pack)
            print(f"{pack.name}: MOM and RC fixture passed")
        for node, layer in (("sky130A", (71, 20)), ("gf180mcuD", (81, 0))):
            check_mim(cli, tmp, ROOT / node, layer)
            print(f"{node}: MIM terminals remain separate")
        for node, metal in (("sky130A", (68, 20)), ("gf180mcuD", (34, 0))):
            check_poly(cli, tmp, ROOT / node, metal)
            print(f"{node}: poly resistor short reproduced and removed")
        check_logic(cli, tmp, ROOT / "mock180")

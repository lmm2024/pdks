"""Build one fixed-height cell row per synthetic process."""
import argparse
import json
import shutil
import subprocess
import tempfile
from pathlib import Path

import klayout.db as db
from logic import FUNCTIONS, network, pins, ports, symbols, write

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT/"scripts/openpdk"
UNITS = {"mock180": .4, "mock130": .32, "mock90": .24, "mock65": .18, "mock40": .14, "mock28": .10}


def tech_config(entry="main"):
    return dict(schema="laylark.eval_config", schema_version="0.2", entry_root="logic",
                entry_file="main.lyk", entry_name=entry, roots={
                    "logic": dict(path=".", mounts={"pdk": "pdk"}),
                    "pdk": dict(path="../backend/laylark/tech", maturity="placeholder")})


def make_data(unit, length):
    table = {}
    for part in FUNCTIONS:
        fets = network(part)
        signals = sorted({net for _, d, g, s, _ in fets for net in (d, g, s)} - {"VDD", "VSS"})
        order = ["VSS", *signals, "VDD"] if fets else []
        tracks = {k: round((12+i)*2*unit, 6) for i, k in enumerate(order)}
        width = round((5+3*len(fets))*2*unit, 6)
        devices = [[model, d, g, s, round((2 if model=="nch" else 4)*drive*unit, 6), length]
                   for model, d, g, s, drive in fets]
        table[part] = [ports(part), devices, tracks, width]
    height = round((24+max(len(v[2]) for v in table.values()))*2*unit, 6)
    return table, height


def emit_spice(table):
    lines = ["* Synthetic CMOS. Dimensions are in micrometres with explicit suffixes."]
    for name, (port_list, devices, _, _) in table.items():
        lines.append(f".subckt {name} " + " ".join(port_list))
        for j, (model,d,g,s,w,l) in enumerate(devices):
            b = "VDD" if model=="pch" else "VSS"
            lines.append(f"M{j} {d} {g} {s} {b} {model} w={w}u l={l}u")
        lines += [f".ends {name}", ""]
    return "\n".join(lines)


def build(dst, config):
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp)/"out"
        flags = ["--check-level", "full", "--fail-on", "violation,unchecked"]
        for cmd in (["build", "--config", config, "--out-dir", out, "--check", *flags],
                    ["assert", out/"layout.gds", out/"check-evidence.json", "--out", out/"replay.json", *flags]):
            proc = subprocess.run(["laylark", *cmd], cwd=dst, capture_output=True)
            if proc.returncode:
                raise ValueError((proc.stderr+proc.stdout).decode("utf8","replace")[:1200])
        if json.loads((out/"check-report.json").read_bytes()) != json.loads((out/"replay.json").read_bytes()):
            raise ValueError("replay mismatch")
        ly = db.Layout()
        ly.read(str(out/"layout.gds"))
        return ly


def generate(node):
    pack = ROOT/node
    spec = json.loads((pack/"process.json").read_bytes())
    dst = pack/"stdcells"
    dst.mkdir(exist_ok=True)
    unit = UNITS[node]
    # The centered gate uses an even number of grid steps.
    l = max(spec["d"]["default_l"], spec["d"]["po_w"])
    table, height = make_data(unit, l)
    write(dst/"circuits.lyk", "from __future__ import laylark_0_2\n\n"
          f"UNIT = {unit}\nROW = {height}\nCELLS = " + json.dumps(table,indent=4))
    shutil.copyfile(SOURCE/"standard.lyk", dst/"cells.lyk")
    shutil.copyfile(SOURCE/"test_logic.py", dst/"test_logic.py")
    shutil.copyfile(SOURCE/"logic.md", dst/"README.md")
    write(dst/"main.lyk", 'from __future__ import laylark_0_2\n\nload("cells.lyk", "stdcell")\n'
          'load("@pdk/tech.lyk", "Tech")\n\n\n@entry(tech=Tech, dbu=Tech.dbu, grid=Tech.grid)\ndef main():\n'
          + "\n".join(f'    place(stdcell("{part}"))' for part in table))
    write(dst/"eval-config.json",json.dumps(tech_config(),indent=2))
    write(dst/"cells.sp",emit_spice(table))
    package = symbols(dst,node)
    ly = build(dst, "eval-config.json")
    if set(c.name for c in ly.top_cells()) != set(table):
        raise ValueError("expected all cell names as GDS roots")
    entries = {}
    (dst/"gds").mkdir(exist_ok=True)
    for name,(keys,devices,tracks,width) in table.items():
        # Flat views avoid name collisions between independent imports.
        out = db.Layout()
        out.dbu = ly.dbu
        cell = out.create_cell(name)
        cell.copy_tree(ly.cell(name))
        cell.flatten(True)
        opt = db.SaveLayoutOptions()
        opt.gds2_write_timestamps = False
        cell.layout().write(str(dst/"gds"/(name+".gds")),opt)
        entries[name] = dict(ports=keys, inputs=pins(name)[0], outputs=pins(name)[1],
                             width_um=width, height_um=height, devices=len(devices),
                             gds=f"gds/{name}.gds", master=name)
    write(dst/"catalog.json",json.dumps(dict(schema="plain-analog-stdcells/1",pdk_id=node,
          package=package, cells=entries),indent=2))
    print(node,len(entries),"cells",height,"um",flush=True)


if __name__=="__main__":
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("nodes",nargs="*")
    for node in ap.parse_args().nodes or UNITS:
        generate(node)

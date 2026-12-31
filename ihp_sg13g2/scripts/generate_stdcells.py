#!/usr/bin/env python3
from __future__ import annotations
import argparse, hashlib, json, re, shutil
from pathlib import Path
import klayout.db as kdb

CELL_MAP = {
    "INV_X1": ("sg13g2_inv_1", ["A"], ["Y"]),
    "INV_X2": ("sg13g2_inv_2", ["A"], ["Y"]),
    "INV_X4": ("sg13g2_inv_4", ["A"], ["Y"]),
    "BUF_X1": ("sg13g2_buf_1", ["A"], ["X"]),
    "BUF_X2": ("sg13g2_buf_2", ["A"], ["X"]),
    "NAND2": ("sg13g2_nand2_1", ["A", "B"], ["Y"]),
    "NAND3": ("sg13g2_nand3_1", ["A", "B", "C"], ["Y"]),
    "NOR2": ("sg13g2_nor2_1", ["A", "B"], ["Y"]),
    "NOR3": ("sg13g2_nor3_1", ["A", "B", "C"], ["Y"]),
    "AND2": ("sg13g2_and2_1", ["A", "B"], ["X"]),
    "OR2": ("sg13g2_or2_1", ["A", "B"], ["X"]),
    "XOR2": ("sg13g2_xor2_1", ["A", "B"], ["X"]),
    "XNOR2": ("sg13g2_xnor2_1", ["A", "B"], ["Y"]),
    "MUX2": ("sg13g2_mux2_1", ["A0", "A1", "S"], ["X"]),
    "DFF": ("sg13g2_dfrbp_1", ["D", "CLK"], ["Q"]),
    "DFFR": ("sg13g2_dfrbpq_1", ["D", "CLK", "RESET_B"], ["Q"]),
    "DLATCH": ("sg13g2_dlhq_1", ["D", "GATE"], ["Q"]),
    "TIEHI": ("sg13g2_tiehi", [], ["L_HI"]),
    "TIELO": ("sg13g2_tielo", [], ["L_LO"]),
    "TAP": ("sg13g2_fill_1", [], []),
    "FILL": ("sg13g2_fill_2", [], []),
}
LAYERS = {"Metal1": (8, 0), "Metal2": (10, 0), "Metal3": (30, 0),
          "Metal4": (50, 0), "Metal5": (67, 0), "TopMetal1": (126, 0),
          "TopMetal2": (134, 0)}

def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()

def parse_lef(path: Path):
    text = path.read_text(encoding="utf-8", errors="ignore")
    result = {}
    for match in re.finditer(r"(?ms)^MACRO\s+(\S+)\s*(.*?)(?=^END\s+\1\s*$)", text):
        name, body = match.group(1), match.group(2)
        size = re.search(r"\bSIZE\s+([0-9.]+)\s+BY\s+([0-9.]+)\s*;", body)
        if not size:
            continue
        pins = {}
        for pm in re.finditer(r"(?ms)^\s*PIN\s+(\S+)\s*(.*?)(?=^\s*END\s+\1\s*$)", body):
            pin, pinbody = pm.group(1), pm.group(2)
            rects = []
            for rm in re.finditer(r"(?ms)\bLAYER\s+(\S+)\s*;.*?\bRECT\s+([0-9.eE+-]+)\s+([0-9.eE+-]+)\s+([0-9.eE+-]+)\s+([0-9.eE+-]+)\s*;", pinbody):
                rects.append((rm.group(1), *[float(rm.group(i)) for i in range(2, 6)]))
            if rects:
                pins[pin] = rects
        result[name] = {"w": float(size.group(1)), "h": float(size.group(2)), "pins": pins}
    return result

def split_lef(path: Path, out_dir: Path, logical_by_master: dict[str, str]) -> None:
    """Write one standalone LEF library per installed logical cell.

    The IHP source distributes one LEF library containing all 84 masters. The
    PlainAnalog stdcell contract used by GF180 and SKY130 also exposes a
    per-cell LEF view, so retain the official header/site definition and emit
    one macro at a time for the installed 21-cell subset.
    """
    text = path.read_text(encoding="utf-8", errors="ignore")
    macro_re = re.compile(r"(?ms)^MACRO\s+(\S+)\s*.*?^END\s+\1\s*$")
    macros = {m.group(1): m.group(0).strip() for m in macro_re.finditer(text)}
    site_end = re.search(r"(?ms)^SITE\s+CoreSite\s*.*?^END\s+CoreSite\s*$", text)
    if not site_end:
        raise RuntimeError("missing CoreSite definition in official LEF")
    header = text[:site_end.end()].rstrip()
    for master, logical in logical_by_master.items():
        if master not in macros:
            raise RuntimeError(f"missing LEF macro {master}")
        (out_dir / f"{logical}.lef").write_text(
            header + "\n\n" + macros[master] + "\n\nEND LIBRARY\n",
            encoding="utf-8",
        )

def extract_subckt(text: str, master: str) -> str:
    pattern = re.compile(r"(?ms)^\.SUBCKT\s+" + re.escape(master) + r"\b.*?^\.ENDS(?:\s+" + re.escape(master) + r")?\s*$")
    found = pattern.search(text)
    if not found:
        raise RuntimeError(f"missing CDL subckt {master}")
    return found.group(0).strip() + "\n"

def ngspice_subckt(block: str) -> str:
    # IHP CDL uses M-prefixed instances that target official subcircuit model
    # names. Ngspice requires X prefixes when the target is a subcircuit.
    return re.sub(r"(?m)^([mM])(?=\S+\s)", "X", block)

def catalog_from_lef(info):
    cells = {}
    for logical, (master, inputs, outputs) in CELL_MAP.items():
        physical = info[master]
        native = list(physical["pins"])
        ports = inputs + outputs + ["VDD", "VSS"]
        access = []
        for pin in ports:
            for layer_name, x0, y0, x1, y1 in physical["pins"].get(pin, []):
                if layer_name in LAYERS:
                    ld, dt = LAYERS[layer_name]
                    access.append([pin, ld, dt, x0, y0, x1, y1])
        cells[logical] = {
            "master": master, "ports": ports, "inputs": inputs, "outputs": outputs,
            "native_ports": native, "actual": ports, "width_um": physical["w"],
            "height_um": physical["h"], "gds": f"gds/{logical}.gds",
            "lef": f"lef/{logical}.lef", "cdl": f"cdl/{logical}.cdl", "access": access,
        }
    return {"schema": "plain-analog-stdcells/1", "pdk_id": "ihp_sg13g2",
            "package": "logic-ihp-sg13g2", "cells": cells}

def write_data(path: Path, catalog):
    used = {(0, 0), (1, 0), (5, 0), (6, 0), (8, 0), (8, 2), (8, 25),
            (10, 0), (10, 2), (10, 25), (14, 0), (19, 0), (31, 0),
            (63, 0), (99, 31), (189, 4)}
    for cell in catalog["cells"].values():
        used.update((row[1], row[2]) for row in cell["access"])
    lines = ["from __future__ import laylark_0_2", "", "LAYERS = {"]
    lines += [f"    ({ld}, {dt}): layer({ld}, {dt})," for ld, dt in sorted(used)]
    lines += ["}", "", "CELLS = {"]
    for name, cell in catalog["cells"].items():
        lines.append(f"    {name!r}: [{cell['master']!r}, {cell['width_um']!r}, {cell['height_um']!r}, {cell['access']!r}],")
    lines += ["}", ""]
    path.write_text("\n".join(lines), encoding="utf-8")

def write_symbols(path: Path, catalog):
    lines = ['@RNL(type="header") {', '  @VERSION("0.4");', '  @PACKAGE(name="logic-ihp-sg13g2", version="1.0");']
    for name, cell in catalog["cells"].items():
        terminals = ", ".join(json.dumps(port) for port in cell["ports"])
        lines.append(f'  @DEVICE(name="*", model="{name}", terminals=[{terminals}]);')
    lines += ["}", "", "@RNL {"]
    for name, cell in catalog["cells"].items():
        inputs, outputs = cell["inputs"], cell["outputs"]
        lines.append(f"  ${name} = @DEFINE-SYMBOL {{")
        for index, pin in enumerate(inputs):
            y = (len(inputs) - 1 - 2 * index) * 3
            lines += [f'    %{pin} = (-8, {y}) @PIN(terminal="{pin}", direction="left");', f'    @LINE {{(-8, {y}) (-5, {y})}};']
        for index, pin in enumerate(outputs):
            y = (len(outputs) - 1 - 2 * index) * 3
            lines += [f'    %{pin} = (8, {y}) @PIN(terminal="{pin}", direction="right");', f'    @LINE {{(5, {y}) (8, {y})}};']
        lines += ['    %VDD = (0, 6) @PIN(terminal="VDD", direction="up");', '    @LINE {(0, 6) (0, 3)};', '    %VSS = (0, -6) @PIN(terminal="VSS", direction="down");', '    @LINE {(0, -6) (0, -3)};', '    @LINE {(-5, 3) (5, 3) (5, -3) (-5, -3) (-5, 3)};', f'    ? @TEXT("{name}", key="function", halign="middle") => @PLACE(0, 0);', "  };", f"  # @SELECT-INSTANCE(model=\"{name}\", recursive=true) => @SET-SYMBOL ${name};"]
    lines += ["}", ""]
    path.write_text("\n".join(lines), encoding="utf-8")

def write_verilog(path: Path, catalog):
    lines = ["// Technology-independent functional models for IHP SG13G2 core cells."]
    for name, cell in catalog["cells"].items():
        ports = cell["inputs"] + cell["outputs"] + ["VDD", "VSS"]
        decl = [f'{"input" if p in cell["inputs"] else "output" if p in cell["outputs"] else "inout"} {p}' for p in ports]
        lines.append(f"module {name}({', '.join(decl)});")
        out = cell["outputs"][0] if cell["outputs"] else None
        expr = {"INV_X1": "~A", "INV_X2": "~A", "INV_X4": "~A", "BUF_X1": "A", "BUF_X2": "A", "NAND2": "~(A & B)", "NAND3": "~(A & B & C)", "NOR2": "~(A | B)", "NOR3": "~(A | B | C)", "AND2": "A & B", "OR2": "A | B", "XOR2": "A ^ B", "XNOR2": "~(A ^ B)", "MUX2": "S ? A1 : A0", "TIEHI": "1'b1", "TIELO": "1'b0"}.get(name)
        if name == "DFF": lines.append("  always @(posedge CLK) Q <= D;")
        elif name == "DFFR": lines.append("  always @(posedge CLK or negedge RESET_B) Q <= !RESET_B ? 1'b0 : D;")
        elif name == "DLATCH": lines.append("  always @* if (GATE) Q <= D;")
        elif out and expr: lines.append(f"  assign {out} = {expr};")
        lines.append("endmodule")
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")

def main():
    parser = argparse.ArgumentParser(); parser.add_argument("--private-pdk", type=Path, required=True); parser.add_argument("--pack", type=Path, required=True)
    args = parser.parse_args(); src = args.private_pdk / "libs.ref" / "sg13g2_stdcell"; out = args.pack / "stdcells"
    for directory in (out, out / "gds", out / "lef", out / "cdl"): directory.mkdir(parents=True, exist_ok=True)
    lef, gds, cdl = src / "lef" / "sg13g2_stdcell.lef", src / "gds" / "sg13g2_stdcell.gds", src / "cdl" / "sg13g2_stdcell.cdl"
    catalog = catalog_from_lef(parse_lef(lef)); cdl_text = cdl.read_text(encoding="utf-8", errors="ignore")
    (out / "catalog.json").write_text(json.dumps(catalog, indent=2) + "\n", encoding="utf-8")
    shutil.copy2(gds, out / "gds" / gds.name); shutil.copy2(lef, out / "lef" / lef.name)
    split_lef(lef, out / "lef", {cell["master"]: logical for logical, cell in catalog["cells"].items()})
    source_layout = kdb.Layout(); source_layout.read(str(gds))
    for logical, cell in catalog["cells"].items():
        options = kdb.SaveLayoutOptions(); options.select_cell(source_layout.cell(cell["master"]).cell_index())
        source_layout.write(str(out / "gds" / f"{logical}.gds"), options)
    license_source = args.private_pdk / "LICENSE"
    if not license_source.exists():
        license_source = args.pack / "LICENSE"
    shutil.copy2(license_source, out / "LICENSE")
    blocks = []
    for logical, cell in catalog["cells"].items():
        official = extract_subckt(cdl_text, cell["master"]); block = ngspice_subckt(official); blocks.append(f"* Logical cell {logical}; official master {cell['master']}\n{block}"); (out / "cdl" / f"{logical}.cdl").write_text(official, encoding="utf-8")
    (out / "cells.sp").write_text("* IHP SG13G2 official standard-cell CDL views.\n" + "\n".join(blocks), encoding="utf-8")
    write_verilog(out / "cells.v", catalog); write_symbols(out / "symbols.rnl", catalog); write_data(out / "data.lyk", catalog)
    (out / "cells.lyk").write_text('''from __future__ import laylark_0_2\nload("data.lyk", "CELLS", "LAYERS")\nclass LogicTech(BaseTech):\n    dbu = 1 * nm\n    grid = 1 * nm\n@cell(tech=LogicTech, name="{part}")\ndef stdcell(part: str) -> Structure:\n    master, w, h, pads = CELLS[part]\n    place(gds_file("gds/" + part + ".gds", root=master, layers=LAYERS))\n    for key, ld, dt, x0, y0, x1, y1 in pads:\n        use = "power" if key == "VDD" else ("ground" if key == "VSS" else "signal")\n        place(pin(key, layer=layer(ld, dt), shape=box((x0, y0), (x1, y1)), use=use), render_pin=False)\n    set_bbox(box((0, 0), (w, h)))\n    assert_count(sel.self_pins(own_only=True), len(pads), name="accesses")\n''', encoding="utf-8")
    (out / "main.lyk").write_text('from __future__ import laylark_0_2\nload("cells.lyk", "stdcell", "LogicTech")\n@entry(tech=LogicTech, dbu=LogicTech.dbu, grid=LogicTech.grid)\ndef main():\n' + ''.join(f"    place(stdcell({name!r}))\n" for name in catalog["cells"]), encoding="utf-8")
    (out / "eval-config.json").write_text(json.dumps({"schema":"laylark.eval_config","schema_version":"0.2","entry_root":"logic","entry_file":"main.lyk","entry_name":"main","roots":{"logic":{"path":"."}}}, indent=2) + "\n", encoding="utf-8")
    (out / "example.sp").write_text("* IHP SG13G2 standard-cell example\n.include cells.sp\nXinv Y A VDD VSS sg13g2_inv_1\n.end\n", encoding="utf-8")
    sources = {"schema":"plain-analog-stdcells-sources/1","repo":"https://github.com/IHP-GmbH/IHP-Open-PDK","revision":"84374023ee8b4b126bebbba67fcbada0a9c0ff0b","files":{"gds/sg13g2_stdcell.gds":{"path":"libs.ref/sg13g2_stdcell/gds/sg13g2_stdcell.gds","sha256":sha(gds)},"lef/sg13g2_stdcell.lef":{"path":"libs.ref/sg13g2_stdcell/lef/sg13g2_stdcell.lef","sha256":sha(lef)},"cells.sp":{"path":"libs.ref/sg13g2_stdcell/cdl/sg13g2_stdcell.cdl","sha256":sha(cdl)}}}
    (out / "sources.json").write_text(json.dumps(sources, indent=2) + "\n", encoding="utf-8")
    (out / "README.md").write_text(f"# IHP SG13G2 standard-cell package\n\nThis package exposes {len(catalog['cells'])} portable PlainAnalog core-cell names with RNL, Laylark, SPICE/CDL, per-cell GDS, per-cell LEF and Verilog views. Physical data come from the pinned official IHP SG13G2 library at commit 84374023ee8b4b126bebbba67fcbada0a9c0ff0b. The original merged LEF is retained as `lef/sg13g2_stdcell.lef`, while each installed logical cell also has an independent LEF file. The official library contains 84 cells and remains available through the external-tree mount described by the parent PDK README.\n", encoding="utf-8")

if __name__ == "__main__":
    main()






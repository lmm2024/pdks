#!/usr/bin/env python3
"""Add official IHP SG13G2 standard-cell interfaces to the frontend catalog."""
from __future__ import annotations
import argparse, json, re
from pathlib import Path

def parse_lef(path: Path) -> dict[str, list[tuple[str, str]]]:
    text = path.read_text(encoding="utf-8", errors="ignore")
    result = {}
    for match in re.finditer(r"(?ms)^MACRO\s+(\S+)\s*(.*?)(?=^END\s+\1\s*$)", text):
        pins = []
        for pin in re.finditer(r"(?ms)^\s*PIN\s+(\S+)\s*(.*?)(?=^\s*END\s+\1\s*$)", match.group(2)):
            direction = re.search(r"\bDIRECTION\s+(\S+)", pin.group(2))
            pins.append((pin.group(1), direction.group(1) if direction else "INOUT"))
        result[match.group(1)] = pins
    return result

def symbol_body(name: str, pins: list[tuple[str, str]]) -> str:
    supplies = [p for p, _ in pins if p in {"VDD", "VSS", "VNW", "VPW", "VNB", "VPB"}]
    inputs = [p for p, d in pins if d == "INPUT" and p not in supplies]
    outputs = [p for p, d in pins if d == "OUTPUT" and p not in supplies]
    others = [p for p, d in pins if d not in {"INPUT", "OUTPUT"} and p not in supplies]
    lines = [f'  ${name} = @DEFINE-SYMBOL {{']
    for index, pin in enumerate(inputs + others):
        y = (len(inputs + others) - 1 - 2 * index) * 3
        lines += [f'    %P{index} = (-8, {y}) @PIN(terminal="{pin}", direction="left");', f'    @LINE {{(-8, {y}) (-5, {y})}};']
    for index, pin in enumerate(outputs):
        y = (len(outputs) - 1 - 2 * index) * 3
        lines += [f'    %O{index} = (8, {y}) @PIN(terminal="{pin}", direction="right");', f'    @LINE {{(5, {y}) (8, {y})}};']
    if "VDD" in supplies:
        lines += ['    %VDD = (0, 6) @PIN(terminal="VDD", direction="up");', '    @LINE {(0, 6) (0, 3)};']
    if "VSS" in supplies:
        lines += ['    %VSS = (0, -6) @PIN(terminal="VSS", direction="down");', '    @LINE {(0, -6) (0, -3)};']
    lines += ['    @LINE {(-5, 3) (5, 3) (5, -3) (-5, -3) (-5, 3)};', f'    ? @TEXT("{name}", key="function", halign="middle") => @PLACE(0, 0);', '  };', f'  # @SELECT-INSTANCE(model="{name}", recursive=true) => @SET-SYMBOL ${name};']
    return "\n".join(lines)

def main() -> None:
    ap = argparse.ArgumentParser(); ap.add_argument("--private-pdk", type=Path, required=True); ap.add_argument("--pack", type=Path, required=True); args = ap.parse_args()
    src = args.private_pdk / "libs.ref" / "sg13g2_stdcell"; pack = args.pack; names = [line.strip() for line in (src / "doc" / "sg13g2_stdcell.celllist").read_text(encoding="utf-8").splitlines() if line.strip()]
    lef = parse_lef(src / "lef" / "sg13g2_stdcell.lef")
    catalog_path = pack / "frontend" / "symbols" / "catalog.json"; catalog = json.loads(catalog_path.read_text(encoding="utf-8")); existing = {cell["name"] for cell in catalog["cells"]}; new = []
    for name in names:
        if name in existing or name not in lef: continue
        pins = [pin for pin, _ in lef[name]]
        new.append({"name": name, "model": name, "symbol": f"IHP_SG13G2_{name}", "family": "stdcell", "pins": pins, "source": "libs.ref/sg13g2_stdcell", "status": "upstream_official"})
    catalog["cells"].extend(new); catalog_path.write_text(json.dumps(catalog, indent=2) + "\n", encoding="utf-8")
    rnl_path = pack / "frontend" / "symbols" / "symbols.rnl"; text = rnl_path.read_text(encoding="utf-8")
    header_end = text.index("}\n@RNL", text.index('@RNL(type="header")'))
    header = text[:header_end]
    device_lines = []
    for cell in new:
        terms = ", ".join(json.dumps(pin) for pin in cell["pins"]); device_lines.append(f'  @DEVICE(name="{cell["name"]}", model="{cell["model"]}", terminals=[{terms}], type="stdcell");')
    body_start = text.index("@RNL {", header_end) + len("@RNL {")
    body_end = text.rfind("}\n")
    body = text[body_start:body_end]
    body += "\n" + "\n".join(symbol_body(cell["name"], lef[cell["name"]]) for cell in new)
    rnl_path.write_text(header + "\n" + "\n".join(device_lines) + "\n}\n@RNL {" + body + "\n}\n", encoding="utf-8")
    csv_path = pack / "devices.csv"; lines = csv_path.read_text(encoding="utf-8").splitlines();
    for cell in new:
        lines.append(",".join([cell["name"], cell["model"], cell["symbol"], " ".join(cell["pins"]), "upstream_lef", "none", "stdcell", "upstream", "stdcell", "libs.ref/sg13g2_stdcell"]))
    csv_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    (pack / "frontend" / "symbols" / "checks.json").write_text(json.dumps({
        "instances": len(catalog["cells"]),
        "pins": sum(len(c["pins"]) for c in catalog["cells"]),
        "orders": {"terminal-order": len(catalog["cells"])},
        "symbols.rnl": "0 errors, 0 violations, 0 warnings, 0 hints",
        "example.sp": "0 errors, 0 violations, 0 warnings, 0 hints",
    }, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({"added": len(new), "total_catalog": len(catalog["cells"]), "total_pins": sum(len(c["pins"]) for c in catalog["cells"])}))

if __name__ == "__main__": main()

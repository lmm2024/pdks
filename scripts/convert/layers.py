"""Convert literal ASCII technology, stream map and display tables. No evaluation."""
import argparse
from decimal import Decimal
import json
from pathlib import Path
import re


def tables(text):
    root = []
    stack = [root]
    for token in re.findall(r'"(?:\\.|[^"\\])*"|;[^\n]*|//[^\n]*|[()]|[^\s();"]+', text):
        if token.startswith((";", "//")):
            continue
        if token == "(":
            item = []
            stack[-1].append(item)
            stack.append(item)
        elif token == ")":
            if len(stack) == 1:
                raise ValueError("unexpected closing parenthesis")
            stack.pop()
        else:
            stack[-1].append(token.strip('"'))
    if len(stack) != 1:
        raise ValueError("unclosed table")
    result = {}

    def visit(seq):
        for i, item in enumerate(seq):
            if isinstance(item, list):
                if i and isinstance(seq[i-1], str):
                    result.setdefault(seq[i-1], []).extend(x for x in item if isinstance(x, list))
                visit(item)
    visit(root)
    return result


def stream(text):
    mapping = {}
    for line in text.splitlines():
        fields = re.split(r"#|;|//", line)[0].split()
        if not fields:
            continue
        if len(fields) != 4:
            raise ValueError("expected layer purpose stream-layer datatype")
        pair = tuple(fields[:2])
        ld = tuple(map(int, fields[2:]))
        if not all(0 <= k <= 65535 for k in ld):
            raise ValueError("stream number out of range")
        if mapping.setdefault(pair, ld) != ld or list(mapping.values()).count(ld) > 1:
            raise ValueError(f"ambiguous stream mapping at {pair}")
    if not mapping:
        raise ValueError("empty stream map")
    return mapping


def palette(mapping, tech, display, title):
    packets = {(r[0], r[1]): r[2] for r in tech.get("techDisplays", [])}
    colors = {r[1]: "#%02x%02x%02x" % tuple(map(int, r[2:5])) for r in display.get("drDefineColor", [])}
    fills = {r[1]: r[2] for r in display.get("drDefineStipple", [])}
    strokes = {r[1]: r[2:4] for r in display.get("drDefineLineStyle", [])}
    specs = {r[1]: r[2:5] for r in display.get("drDefinePacket", [])}
    patterns = {"solid": {"bitmap": ["*"*16]*16}, "outline": {"bitmap": ["."*16]*16}}
    lines = {"solid": {"dash": "*"}}
    rows, warnings = [], []
    for index, (pair, ld) in enumerate(mapping.items()):
        packet = packets.get(pair)
        fill, line, color = specs.get(packet, ("solid", "solid", ""))
        name = " ".join(pair)
        if color not in colors:
            warnings.append(f"{name}: missing packet/color, used fallback")
        pattern = fill if fill in patterns else "solid"
        if fill in fills:
            bits = fills[fill]
            if not bits or not all(isinstance(row,list) and row and set(row) <= {"0","1"} for row in bits):
                raise ValueError(f"invalid stipple {fill}")
            bitmap = ["".join("*" if row[x % len(row)]=="1" else "." for x in range(16))
                      for row in (bits[i % len(bits)] for i in range(16))]
            pattern = "fill" + str(list(fills).index(fill))
            patterns[pattern] = {"bitmap": bitmap}
        elif fill not in patterns:
            warnings.append(f"{name}: missing fill, used solid")
        stroke, width = "solid", 1
        if line in strokes:
            width, bits = strokes[line]
            stroke = "line" + str(list(strokes).index(line))
            if not bits or len(bits) > 32 or not set(bits) <= {"0","1"}:
                raise ValueError(f"invalid dash for {line}")
            lines[stroke] = {"dash": "".join("*" if bit == "1" else "." for bit in bits)}
        elif line != "solid":
            warnings.append(f"{name}: missing line, used solid")
        fallback = ("#55cc88", "#fa756a", "#76acff", "#ffcb65")[index % 4]
        rows.append(dict(source={"ld": list(ld)}, name=name, pattern=pattern,
                         line=stroke, width=int(width), color=colors.get(color, fallback)))
    return dict(format="laylark-layer-styles/1", title=title, base="dark",
                patterns=patterns, lines=lines, layers=rows), warnings


def convert(techfile, layermap, drf, output):
    tech = tables(techfile.read_text(encoding="utf8"))
    mapping = stream(layermap.read_text(encoding="utf8"))
    display = tables(drf.read_text(encoding="utf8")) if drf else {}
    styles, warnings = palette(mapping, tech, display, "Imported layer pairs")
    defined = {r[0] for r in tech.get("techLayers", [])}
    units = [int(r[2]) for r in tech.get("viewTypeUnits", []) if r[0] == "maskLayout"
             and r[1] in ("micron", "micrometer", "um")]
    grids = tech.get("mfgGridResolution", [])
    if len(units) != 1 or len(grids) != 1:
        raise ValueError("expected maskLayout micron units and one mfgGridResolution")
    dbu, grid = units[0], Decimal(grids[0][0])
    if dbu <= 0 or not grid.is_finite() or grid <= 0 or (grid*dbu)%1:
        raise ValueError("grid must be a positive integer number of DBUs")
    names = set()
    declarations = []
    for (layer, purpose), (number, datatype) in mapping.items():
        if layer not in defined:
            warnings.append(f"{layer}: name absent from techLayers")
        field = "l_" + re.sub("[^a-zA-Z0-9_]", "_", layer+"_"+purpose)
        if field in names:
            raise ValueError(f"colliding field {field}")
        names.add(field)
        declarations.append(f"    {field} = layer({number}, {datatype})")
    code = f'''from __future__ import laylark_0_2


class Tech(BaseTech):
    tool_config = {{"viewer": "viewer.styles.json"}}
    dbu = 1 / {dbu}
    grid = {grid:f}
''' + "\n".join(declarations) + "\n"
    output.mkdir(parents=True, exist_ok=True)
    for file in ("tech.lyk", "viewer.styles.json"):
        if (output/file).exists():
            raise ValueError("choose a fresh output directory")
    (output/"tech.lyk").write_bytes(code.encode())
    (output/"viewer.styles.json").write_bytes((json.dumps(styles,indent=2)+"\n").encode())
    return dict(layers=len(names), dbu_per_um=dbu, grid_um=float(grid), warnings=warnings)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--techfile", required=True, type=Path)
    parser.add_argument("--layermap", required=True, type=Path)
    parser.add_argument("--drf", type=Path)
    parser.add_argument("--out", required=True, type=Path)
    args = parser.parse_args()
    try:
        print(json.dumps(convert(args.techfile, args.layermap, args.drf, args.out), indent=2))
    except (ValueError, IndexError, TypeError, OSError, ArithmeticError) as error:
        parser.error(str(error))

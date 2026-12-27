"""Scan explicit SPICE files into a reviewable device table and RNL box symbols."""
import argparse
import csv
import json
from pathlib import Path
import re

MODELS = {"nmos": ("M","D G S B"), "pmos": ("M","D G S B"), "d": ("D","A K"),
          "npn": ("Q","C B E"), "pnp": ("Q","C B E"), "r": ("R","P N"), "c": ("C","P N")}


def logical_lines(path):
    pending = ""
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        line = re.split(r"\s+\$|;|//", line.strip())[0].strip()
        if not line or line.startswith("*"):
            continue
        if line.startswith("+"):
            pending += " " + line[1:].strip()
        else:
            if pending:
                yield pending
            pending = line
    if pending:
        yield pending


def scan(paths):
    found, warnings = {}, set()
    for path in paths:
        for line in logical_lines(path):
            tokens = line.split()
            keyword = tokens[0].lower()
            if keyword in (".include", ".inc", ".lib"):
                warnings.add(f"{keyword} directive not expanded")
            if keyword not in (".model", ".subckt"):
                continue
            if len(tokens) < 3:
                raise ValueError("missing model type or subcircuit ports")
            name = tokens[1]
            if not re.fullmatch(r"[a-zA-Z_][\w.$-]*", name, re.ASCII):
                raise ValueError("unsupported model identifier")
            if keyword == ".model":
                family = tokens[2].split("(")[0].lower()
                if family not in MODELS:
                    warnings.add(f"skipped {name}: unknown model type {family}")
                    continue
                letter, order = MODELS[family]
                terms = order.split()
            else:
                letter, family, terms = "X", "subckt", []
                for i, t in enumerate(tokens[2:], 2):
                    if t.lower().rstrip(":") in ("params", "param") or "=" in t or tokens[i+1:i+2]==["="]:
                        break
                    terms.append(t)
                if not terms or len(set(t.lower() for t in terms)) != len(terms):
                    raise ValueError(f"{name}: missing or duplicate ports")
                if any(not re.fullmatch(r"[a-zA-Z0-9_!.$<>:+\[\]-]+", t) for t in terms):
                    raise ValueError(f"{name}: unsupported port syntax")
            entry = (name, family, letter, terms)
            if found.setdefault(name.lower(), entry)[1:] != entry[1:]:
                raise ValueError(f"conflicting declarations of {name}")
    if not found:
        raise ValueError("no supported .model or .subckt definitions")
    return list(found.values()), sorted(warnings)


def symbol_box(symbol, terms):
    half = (len(terms)+1)//2
    lines = [f"  ${symbol} = @DEFINE-SYMBOL {{",
             f"    (0, 0) @RECTANGLE(width=8, height={2*half+2});"]
    pins = []
    for i, term in enumerate(terms):
        sign = -1 if i < half else 1
        direction = "left" if sign < 0 else "right"
        x, y = 5*sign, half-1-2*(i%half)
        lines.extend([f'    %t{i} = ({x}, {y}) @PIN(terminal={json.dumps(term)}, direction="{direction}");',
                      f'    @LINE {{({x}, {y}) ({sign*4}, {y})}};'])
        pins.append(dict(name=term, x=x, y=y, direction="inout"))
    lines.append('    ? @TEXT("${name}", key="name") => @PLACE(0, 0);')
    return lines + ["  };"], pins


def convert(paths, out, package):
    if not re.fullmatch("[a-zA-Z][a-zA-Z0-9-]*", package):
        raise ValueError("choose a simple package name")
    entries, warnings = scan(paths)
    header = ['@RNL(type="header") {', '  @VERSION("0.4");', f'  @PACKAGE(name="{package}", version="0.1");']
    body, rows, cells, positions = [], [], [], []
    example = ["* Unconnected symbol fixture for review.",
               f'* @RNL(type="header") {{ @VERSION("0.4"); @USE-PACKAGE(name="{package}", version="0.1", path="symbols.rnl"); }}']
    for i, (name, family, letter, terms) in enumerate(entries, 1):
        symbol = "BOX_" + str(i) + "_" + re.sub(r"\W", "_", name)
        kind = {"r":"resistor","c":"capacitor","d":"diode"}.get(family,family)
        typed = f', type="{kind}"' if family in ("nmos","pmos","r","c","d") else ""
        header.append(f'  @DEVICE(name="*", model="{name}", terminals={json.dumps(terms)}{typed});')
        lines, pins = symbol_box(symbol, terms)
        body.extend(lines)
        body.append(f'  # @SELECT-INSTANCE(model="{name}", recursive=true) => @SET-SYMBOL ${symbol};')
        source = "subckt" if letter == "X" else "inferred"
        rows.append([name,name,symbol," ".join(terms),source,"","","review"])
        cells.append(dict(cell=name, model=name, terminals=terms, pins=pins, family=family,
                          order=source, symbol=symbol, selectors=[name]))
        tag = f"{letter}{i}"
        example.append(tag + " " + " ".join(f"n{i}_{k}" for k in range(len(terms))) + " " + name)
        if letter in ("R", "C"):
            positions.append(f'*   #{tag} @SET-SYMBOL(terminals={json.dumps(terms)}) ${symbol};')
        positions.append(f"*   #{tag} @PLACE({14*i}, 0);")
    symbols = out / "frontend/symbols"
    files = {symbols/"symbols.rnl":"\n".join(header+["}", "@RNL {"]+body+["}"]),
             symbols/"catalog.json":json.dumps(dict(package=package,version="0.1",count=len(cells),cells=cells),indent=2),
             symbols/"example.sp":"\n".join(example+["* @RNL {"]+positions+["* }",".end"])}
    if any(f.exists() for f in (*files, out/"devices.csv")):
        raise ValueError("choose a fresh staging directory")
    symbols.mkdir(parents=True, exist_ok=True)
    for file, value in files.items():
        file.write_bytes((value+"\n").encode())
    with (out/"devices.csv").open("w",encoding="utf8",newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow("cell model rnl_symbol terminal_order order_source callback_key laylark_method join".split())
        w.writerows(rows)
    return dict(package=package,version="0.1",count=len(cells),pins=sum(len(c["pins"])for c in cells),
                warnings=warnings)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, nargs="+")
    parser.add_argument("--package", default="pdk-import")
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    try:
        print(json.dumps(convert(args.input, args.out, args.package), indent=2))
    except (ValueError,OSError) as exc:
        parser.error(str(exc))

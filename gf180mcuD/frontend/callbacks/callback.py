"""Native, display-free open_pdks parameter callbacks using the bundled Tcl subset."""
import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PDK = "gf180mcuD"
NS = "gf180mcu"
CELLS = json.loads((HERE / "vendor/checked-cells.json").read_bytes())["cells"]
FIXED = {"class", "compatible", "lmin", "wmin", "lmax", "wmax", "rho", "dw",
         "term", "sterm", "carea", "cperi", "caplen"}
RECALC = {"resistor": ("res", {"l", "w", "val", "nx", "snake"}),
          "capacitor": ("cap", {"l", "w", "val"}),
          "diode": ("diode", {"l", "w", "area", "peri"})}


def runtime():
    try:
        import tkinter
    except ImportError as exc:
        raise RuntimeError("Install Python Tcl support (python3-tk on Debian or Ubuntu)") from exc
    t = tkinter.Tcl()
    t.tk.wantobjects(False)
    t.eval("rename puts original_puts\nproc puts {args} {lappend ::messages [lindex $args end]}")
    t.eval((HERE / "vendor/parameters.tcl").read_text(encoding="utf8"))
    return t


def solve(cell, changes=(), t=None):
    if cell not in CELLS:
        raise ValueError("unknown callback cell: " + str(cell))
    t = t or runtime()
    prefix = NS + "::" + cell
    t.eval("set ::messages {}")
    params = t.call(prefix + "_defaults")
    for field, value in changes:
        value = str(int(value) if isinstance(value, bool) else value)
        if field in FIXED or not int(t.call("dict", "exists", params, field)):
            raise ValueError("unknown or fixed parameter: " + field)
        if not re.fullmatch(r"[a-zA-Z0-9_.+-]+", value):
            raise ValueError("expected a scalar Tcl input")
        params = t.call("dict", "replace", params, field, value)
        if int(t.call("dict", "exists", params, "class")):
            kind = t.call("dict", "get", params, "class")
            if kind in RECALC and field in RECALC[kind][1]:
                params = t.call(NS + "::" + RECALC[kind][0] + "_recalc", field, params)
    params = t.call(prefix + "_check", params)
    values = {key: t.call("dict", "get", params, key)
              for key in t.splitlist(t.call("dict", "keys", params))}
    if not values:
        raise ValueError("empty callback result")
    return dict(cell=cell, changes=changes, values=values,
                warnings=list(t.splitlist(t.getvar("messages"))))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("operation", choices=["list", "info", "solve", "verify"])
    parser.add_argument("--cell")
    src = parser.add_mutually_exclusive_group()
    src.add_argument("--set", action="append", default=[])
    src.add_argument("--input", type=Path)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    data = dict(schema_version="1.0", operation=args.operation, provider=PDK, engine="Python / Tcl")
    try:
        if bool(args.cell) != (args.operation in ("info", "solve")):
            raise ValueError("provide --cell for info or solve")
        if args.operation != "solve" and (args.input or args.set):
            raise ValueError("edits require solve")
        if args.operation == "list":
            result = dict(cells=CELLS)
        elif args.operation == "verify":
            t = runtime()
            for cell in CELLS:
                solve(cell, t=t)
            ref = json.loads((HERE / "tested.json").read_bytes())["result"]
            got = solve(ref["cell"], ref["changes"], t)["values"]
            if got != ref["values"]:
                raise ValueError("reference mismatch: " + str({k: v for k,v in got.items()
                                                                if ref["values"].get(k)!=v}))
            result = dict(defaults=len(CELLS), checked_fields=len(got))
        elif args.operation == "info":
            result = dict(cell=args.cell, units="um", defaults=solve(args.cell)["values"])
        else:
            edits = json.loads(args.input.read_bytes()) if args.input else [s.split("=", 1) for s in args.set]
            result = solve(args.cell, edits)
        data.update(status="ok", result=result)
    except Exception as exc:
        data.update(status="error", error=str(exc))
    text = json.dumps(data, indent=2)
    if args.output:
        args.output.write_bytes((text + "\n").encode())
    else:
        print(text)
    return int(data["status"] != "ok")


if __name__ == "__main__":
    sys.exit(main())

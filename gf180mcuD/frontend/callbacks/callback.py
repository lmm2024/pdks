"""Delegate gf180mcuD device parameter callbacks to the packaged open_pdks Magic Tcl runner."""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def main(argv: list[str] | None = None) -> int:
    args = sys.argv[1:] if argv is None else argv
    if args and args[0] == "info":
        parser = argparse.ArgumentParser()
        parser.add_argument("--cell", required=True)
        cell = parser.parse_args(args[1:]).cell
        catalog = json.loads((HERE / "vendor/checked-cells.json").read_bytes())
        reply = dict(schema_version="1.0", operation="info", provider=HERE.parents[1].name,
                     engine="Magic Tcl", status="ok")
        if cell not in catalog["cells"]:
            reply.update(status="error", error="unknown callback cell: " + cell)
        else:
            reply["result"] = dict(cell=cell, units="um", magic_version=catalog["magic_version"],
                                   defaults_source="Use solve with no edits and a mounted Magic technology.")
        print(json.dumps(reply, indent=2))
        return int(reply["status"] != "ok")
    runner = HERE / "vendor" / "magic_callback.py"
    return subprocess.call([sys.executable, "-B", str(runner), *args])


if __name__ == "__main__":
    sys.exit(main())

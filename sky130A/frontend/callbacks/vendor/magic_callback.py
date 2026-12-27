"""Call the packaged open_pdks Magic Tcl parameter checks. Use micrometres for dimensions."""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
PDK, = [p.stem for p in (HERE / "magic").glob("*.tcl") if "-" not in p.stem]
NS = "sky130" if PDK.startswith("sky130") else "gf180mcu"
RC = HERE.parents[2] / "verification" / "drc" / (PDK + ".magicrc")

# Inspect the actual Tcl generator registry, skipping commented-out definitions.
COMMON = r"""
proc invoke_device {cell changes} {
    set base "::${::ns}::$cell"
    if {![llength [info procs ${base}_defaults]] || ![llength [info procs ${base}_check]]} {
        error "no defaults/check pair for $cell"
    }
    set params [${base}_defaults]
    foreach {field value} $changes {
        if {![dict exists $params $field]} {error "no parameter $field for $cell"}
        dict set params $field $value
        if {[dict exists $params class]} {
            set kind [dict get $params class]
            if {$kind eq "resistor" && $field in {l w val nx snake}} {
                set params [${::ns}::res_recalc $field $params]
            } elseif {$kind eq "capacitor" && $field in {l w val}} {
                set params [${::ns}::cap_recalc $field $params]
            } elseif {$kind eq "diode" && $field in {l w area peri}} {
                set params [${::ns}::diode_recalc $field $params]
            }
        }
    }
    set params [${base}_check $params]
    if {![dict size $params]} {error "empty result for $cell"}
    return $params
}
proc callback_main {} {
    global cell ns changes
    if {[tech name] ne $::expected} {error "unexpected Magic technology"}
    if {$cell eq ""} {
        foreach item [lsort [info procs "::${ns}::*_defaults"]] {
            set key [string range [namespace tail $item] 0 end-9]
            if {![llength [info procs "::${ns}::${key}_check"]]} {continue}
            if {[catch {invoke_device $key {}} msg]} {
                puts "@@SKIP $key [binary encode hex $msg]"
            } else {
                puts "@@CELL $key"
            }
        }
    } else {
        dict for {key val} [invoke_device $cell $changes] {
            puts "@@VALUE $key [binary encode hex $val]"
        }
    }
    puts "@@DONE"
}
if {[catch {callback_main} err]} {puts "@@FAIL $err"}
quit -noprompt
"""


def run(cell, changes):
    words = []
    if cell and not re.fullmatch(r"\w+", cell, flags=re.ASCII):
        raise ValueError("invalid cell")
    if not isinstance(changes, list):
        raise ValueError("--input needs [[parameter,value], ...]")
    for key, value in changes:
        if key in {"class", "compatible", "lmin", "wmin", "lmax", "wmax", "rho", "dw",
                   "term", "sterm", "carea", "cperi", "caplen"}:
            raise ValueError("model metadata cannot be set: " + key)
        if isinstance(value, bool):
            value = int(value)
        for token in [key, str(value)]:
            if not re.fullmatch(r"[a-zA-Z0-9_.+-]+", token):
                raise ValueError("expected a scalar Tcl input")
            words.append(token)
    tcl = f"set ns {NS}\nset expected {PDK}\nset cell {{{cell}}}\nset changes {{{' '.join(words)}}}\n" + COMMON
    cmd, rc = [], str(RC)
    if os.name == "nt":
        cmd = ["wsl", "-d", os.environ.get("PDK_WSL_DISTRO", "Ubuntu-22.04"), "-e"]
        rc = f"/mnt/{RC.drive[0].lower()}" + RC.as_posix()[2:]
    result = subprocess.run([*cmd, "magic", "-dnull", "-noconsole", "-rcfile", rc],
                            input=tcl.encode("ascii"), capture_output=True, timeout=90)
    lines = result.stdout.decode("utf8", errors="replace").splitlines()
    warnings = result.stderr.decode("utf8", errors="replace").strip().splitlines()
    if result.returncode or "@@DONE" not in lines:
        raise RuntimeError("\n".join(lines[-4:] + warnings[-4:]))
    skipped, values, names = {}, {}, []
    for line in lines:
        if line.startswith("@@CELL "):
            names.append(line.split()[1])
        if line.startswith(("@@SKIP ", "@@VALUE ")):
            tag, key, val = line.split(" ", 2)
            (skipped if tag == "@@SKIP" else values)[key] = bytes.fromhex(val).decode("utf8", errors="replace")
    if not cell:
        if not names:
            raise RuntimeError("no device generators found")
        return dict(cells=names, skipped=skipped, warnings=warnings)
    return dict(cell=cell, changes=changes, values=values, warnings=warnings)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("operation", choices=["list", "solve"])
    parser.add_argument("--cell", default="")
    src = parser.add_mutually_exclusive_group()
    src.add_argument("--set", action="append", default=[])
    src.add_argument("--input", type=Path)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    envelope = dict(schema_version="1.0", operation=args.operation, provider=PDK, engine="Magic Tcl")
    try:
        if bool(args.cell) != (args.operation == "solve"):
            raise ValueError("use --cell only for solve")
        pairs = json.loads(args.input.read_bytes()) if args.input else [kv.split("=", 1) for kv in args.set]
        if args.operation == "list" and pairs:
            raise ValueError("use --set or --input only for solve")
        envelope.update(status="ok", result=run(args.cell, pairs))
    except (OSError, TypeError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
        envelope.update(status="error", error=str(error))
    data = json.dumps(envelope, indent=2, ensure_ascii=True)
    if args.output:
        args.output.write_bytes((data + "\n").encode("utf8"))
    else:
        print(data)
    return int(envelope["status"] != "ok")


if __name__ == "__main__":
    sys.exit(main())

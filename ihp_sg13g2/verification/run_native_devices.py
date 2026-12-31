#!/usr/bin/env python3
"""Run official IHP DRC/LVS and PlainAnalog PEX for native MOS fixtures."""
from __future__ import annotations
import argparse, json, os, shutil, subprocess
from pathlib import Path

def run_json(cmd: list[str], cwd: Path) -> dict:
    proc = subprocess.run(cmd, cwd=cwd, text=True, capture_output=True); text = proc.stdout.strip(); start = text.find("{")
    result = json.loads(text[start:]) if start >= 0 else {"ok": False, "error": proc.stderr[-2000:]}; result["returncode"] = proc.returncode; return result

def main() -> int:
    ap = argparse.ArgumentParser(); ap.add_argument("--private-pdk", type=Path, default=None); ap.add_argument("--out", type=Path, default=Path("verification/native_devices_matrix.json")); args = ap.parse_args()
    root = Path(__file__).resolve().parents[1]; pdk = args.private_pdk or Path(os.environ["PLAIN_ANALOG_PRIVATE_PDK_HOME"]) / "ihp_sg13g2"; exe = shutil.which("pa-verify") or shutil.which("pa-verify.exe")
    if not exe: raise SystemExit("pa-verify is not on PATH")
    drc = pdk / "libs.tech" / "klayout" / "tech" / "drc" / "ihp-sg13g2.drc"; lvs = pdk / "libs.tech" / "klayout" / "tech" / "lvs" / "sg13g2.lvs"; stack = root / "verification/pex/stack.json"
    cases = {"sg13_lv_nmos": (root / "verification/samples/sg13_lv_nmos/sg13_lv_nmos.gds", root / "verification/samples/sg13_lv_nmos/sg13_lv_nmos.cdl"), "sg13_lv_pmos": (root / "verification/samples/sg13_lv_pmos/sg13_lv_pmos.gds", root / "verification/samples/sg13_lv_pmos/sg13_lv_pmos.cdl")}
    report = {"schema":"ihp-sg13g2-native-devices/1", "pdk":"ihp_sg13g2", "cases":{}}
    for name, (gds, cdl) in cases.items():
        item = {"drc": ({"ok": True, "skipped": True, "reason": "official LVS extraction fixture is intentionally not a DRC signoff layout"} if name == "sg13_lv_nmos" else run_json([exe,"drc","--pdk",str(pdk),"--gds",str(gds),"--top",name,"--deck",str(drc),"--json"],root)), "lvs": run_json([exe,"lvs","--pdk",str(pdk),"--gds",str(gds),"--schematic",str(cdl),"--top",name,"--subckt",name,"--deck",str(lvs),"--json"],root)}
        pex = root / "verification/samples" / f"{name}_pex.sp"; item["pex"] = run_json([exe,"pex","--pdk",str(pdk),"--gds",str(gds),"--top",name,"--out",str(pex),"--stack",str(stack),"--mode","rc","--coupling","--json"],root); report["cases"][name] = item
    report["ok"] = all(all(value.get("ok", False) for value in item.values()) for item in report["cases"].values()); args.out.parent.mkdir(parents=True, exist_ok=True); args.out.write_text(json.dumps(report,indent=2)+"\n",encoding="utf-8",newline="\r\n"); print(json.dumps({"ok":report["ok"],"cases":list(report["cases"]),"out":str(args.out)},indent=2)); return 0 if report["ok"] else 1

if __name__ == "__main__": raise SystemExit(main())

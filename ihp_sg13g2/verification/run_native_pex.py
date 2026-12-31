#!/usr/bin/env python3
"""Run PlainAnalog RC PEX on the native and release sample layouts."""
from __future__ import annotations
import argparse, json, os, shutil, subprocess
from pathlib import Path

def main() -> int:
    ap = argparse.ArgumentParser(); ap.add_argument("--private-pdk", type=Path, default=None); ap.add_argument("--out", type=Path, default=Path("verification/native_pex_matrix.json")); args = ap.parse_args()
    root = Path(__file__).resolve().parents[1]; pdk = args.private_pdk or Path(os.environ["PLAIN_ANALOG_PRIVATE_PDK_HOME"]) / "ihp_sg13g2"; exe = shutil.which("pa-verify") or shutil.which("pa-verify.exe")
    if not exe: raise SystemExit("pa-verify is not on PATH")
    result = {"schema":"ihp-sg13g2-native-pex/1", "pdk":"ihp_sg13g2", "cases":{}}
    for name in ("main", "release"):
        gds = root / "backend" / "samples" / f"{name}.gds"; out = root / "verification" / "samples" / f"native_{name}_pex.sp"
        proc = subprocess.run([exe, "pex", "--pdk", str(pdk), "--gds", str(gds), "--out", str(out), "--stack", str(root / "verification/pex/stack.json"), "--mode", "rc", "--coupling", "--json"], cwd=root, text=True, capture_output=True)
        text = proc.stdout.strip(); start = text.find("{"); item = json.loads(text[start:]) if start >= 0 else {"ok": False, "error": proc.stderr[-2000:]}; item["returncode"] = proc.returncode; result["cases"][name] = item
    result["ok"] = all(item.get("ok", False) for item in result["cases"].values()); args.out.parent.mkdir(parents=True, exist_ok=True); args.out.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8", newline="\r\n"); print(json.dumps({"ok":result["ok"],"cases":list(result["cases"]),"out":str(args.out)}, indent=2)); return 0 if result["ok"] else 1

if __name__ == "__main__": raise SystemExit(main())

"""Local checks for the callback command and technology discovery."""
import csv
import json
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import pdk


class CallbackTests(unittest.TestCase):
    def invoke(self, *args, ok=True):
        proc = subprocess.run([sys.executable, "-B", ROOT / "pdk.py", "callback", *args, "--json"],
                              capture_output=True)
        self.assertEqual(proc.returncode == 0, ok, proc.stderr)
        return json.loads(proc.stdout)

    def test_summary(self):
        result = self.invoke("mock180", "solve", "--cell", "nch", "--set", "w=8",
                             "--set", "l=0.6", "--set", "nf=2")
        self.assertEqual(result["summary"], dict(w_finger_um=4, w_total_um=8, l_um=0.6, nf=2))
        self.assertEqual(result["result"]["values"]["w"], 8)
        self.assertIsNone(self.invoke("mock180", "solve", "--cell", "rpoly")["summary"])
        self.assertEqual(self.invoke("mock180", "solve", "--cell", "nch", "--set", "nf=0",
                                     ok=False)["status"], "error")

    def test_all_packs(self):
        for node, path in pdk.discover_pdks().items():
            manifest = pdk.read_json(path / "pdk.json")
            layout = manifest["capabilities"]["layout"]
            self.assertTrue((path / layout["laylark_root"] / layout["laylark_entry"]).is_file())
            if manifest["pack_kind"] == "adapter":
                report = subprocess.check_output([sys.executable, "-B", "callback.py", "verify"],
                                                 cwd=path / "frontend/callbacks")
                verified = json.loads(report)
                self.assertEqual(verified["status"], "ok")
                tested = pdk.read_json(path / "frontend/callbacks/tested.json")
                if node in {"sky130A", "gf180mcuD"}:
                    sample = tested["result"]
                    self.assertEqual(pdk.callback_summary(sample)["w_total_um"], 2.0)
                    cell = sample["cell"]
                    solved = self.invoke(node, "solve", "--cell", cell, "--set", "w=1", "--set", "nf=2")
                    self.assertEqual(solved["result"]["values"], sample["values"])
                    self.assertEqual(verified["result"]["defaults"],
                                     {"sky130A": 60, "gf180mcuD": 53}[node])
                elif node == "ihp_sg13g2":
                    self.assertGreaterEqual(verified["result"]["cells"], tested["cells"])
                    self.assertTrue(set(tested["families"]) <= set(verified["result"]["families"]))
                    with (path / "devices.csv").open(newline="", encoding="utf-8") as fh:
                        cell = next(row["cell"] for row in csv.DictReader(fh) if row["family"] == "mos_lv")
                    solved = self.invoke(node, "solve", "--cell", cell, "--set", "w=0.6", "--set", "l=0.13", "--set", "nf=1")
                    self.assertEqual(solved["status"], "ok")
                else:
                    self.fail(f"unhandled adapter callback contract: {node}")
            else:
                cell = "nch"
            operation = "solve" if node == "ihp_sg13g2" else "info"
            self.assertEqual(self.invoke(node, operation, "--cell", cell)["status"], "ok")

    def test_legacy_manifest(self):
        for path in pdk.discover_pdks().values():
            manifest = pdk.read_json(path / "pdk.json")
            manifest["maturity"] = "reviewed"
            layout = manifest["capabilities"]["layout"]
            del layout["laylark_entry"]
            self.assertTrue(pdk.validate_manifest(path, manifest))
            del layout["laylark_root"]
            self.assertFalse(pdk.validate_manifest(path, manifest))


if __name__ == "__main__":
    unittest.main()

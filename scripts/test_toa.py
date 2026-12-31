"""Offline regression tests for TOA technology indices, source drift and archive portability."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import pdk


class TechnologyTests(unittest.TestCase):
    def test_root_index(self):
        packs = pdk.discover_pdks()
        index = ROOT / "library.source.jsonl"
        self.assertEqual(index.read_bytes(), pdk._toa_index(packs))
        rows = [r for r in pdk._source_rows(index) if r.get("latest")]
        objects = {r["object"] for r in rows}
        self.assertEqual(len(objects), len(packs))
        verified = pdk._toa(ROOT, "verify", "--types", index.name)
        self.assertTrue(objects <= {r["name"] for r in verified if r["kind"] == "object" and r["ok"]})
        pdk._toa(ROOT, "check", ".", "--types")
        for name, pack in packs.items():
            with self.subTest(name=name):
                anchor = pdk.read_json(pack / "pdk.json")["toa"]
                oid = anchor["laylark_tech"]
                self.assertEqual(anchor, dict(laylark_tech=oid, object_path="toa/" + oid,
                                              library_root="toa", label=name + "-tech"))
                self.assertFalse((pack / "toa/.gitattributes").exists())
                self.assertFalse((pack / "toa/library.source.jsonl").exists())
                sidecar, = pdk._source_rows(pack / ("toa/" + oid + ".source.jsonl"))
                self.assertEqual(sidecar["sources"], [{"git": "https://github.com/plain-analog/pdks.git",
                                                       "path": name + "/" + anchor["object_path"]}])

    def test_fail_on_drift(self):
        with tempfile.TemporaryDirectory() as tmp:
            pack = Path(tmp) / "mock180"
            shutil.copytree(ROOT / pack.name, pack)
            info = pdk.read_json(pack / "pdk.json")
            source = pack / "backend/laylark/tech/tech.lyk"
            original = source.read_bytes()
            source.write_bytes(original + b"\n")
            with self.assertRaisesRegex(ValueError, "drift"):
                pdk.check_toa(pack, info, False)
            source.write_bytes(original)
            info["toa"]["object_path"] = "toa/lay_" + "0" * 40
            with self.assertRaisesRegex(ValueError, "binding"):
                pdk.check_toa(pack, info, False)
            info["toa"]["laylark_tech"] = "lay_" + "0" * 40
            with self.assertRaisesRegex(RuntimeError, "missing"):
                pdk.check_toa(pack, info, False)

    def test_standalone_pack(self):
        # The unpacked pack must resolve without the multi-pack index or the source checkout.
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp)
            manager = work / "pdk.py"
            shutil.copyfile(ROOT / "pdk.py", manager)
            subprocess.run([sys.executable, "-B", ROOT / "pdk.py", "pack", "mock180", "--out", work],
                           check=True, capture_output=True)
            with tarfile.open(next(work.glob("*.tar.gz"))) as archive:
                archive.extractall(work, filter="data")
            result = subprocess.check_output([sys.executable, "-B", manager, "check", "mock180",
                                              "--hashes", "--json"], cwd=work)
            self.assertTrue(json.loads(result)["ok"])
            pack = work / "mock180"
            self.assertFalse((pack / "toa/library.source.jsonl").exists())
            check = pdk.check_toa(pack, pdk.read_json(pack / "pdk.json"), True)
            self.assertTrue(check["consumer"]["locked"])


if __name__ == "__main__":
    unittest.main()

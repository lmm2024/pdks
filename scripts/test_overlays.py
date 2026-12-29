"""Offline checks of the adapter release metadata and selective model import."""
import hashlib
import io
import json
from pathlib import Path
import sys
import tarfile
import tempfile
import unittest
from unittest.mock import patch

try:
    from compression import zstd
except ImportError:
    import zstandard as zstd

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import pdk


class ModelTests(unittest.TestCase):
    def test_release_pins(self):
        for pack in ("sky130A", "gf180mcuD"):
            spec = pdk.read_json(ROOT / pack / "upstream.json")["volare"]
            tag = f"{spec['pdk_family']}-{spec['commit']}"
            self.assertEqual(spec["variant"], pack)
            self.assertEqual(spec["tag"], tag)
            self.assertEqual(spec["command"], f"python -B pdk.py fetch-models {pack}")
            self.assertTrue(spec["assets"])
            for asset in spec["assets"]:
                self.assertTrue(asset["url"].startswith(f"https://github.com/chipfoundry/volare/releases/download/{tag}/"))
                self.assertRegex(asset["sha256"], "^[0-9a-f]{64}$")

    def test_fetch(self):
        with tempfile.TemporaryDirectory() as tmp:
            pack = Path(tmp) / "sky130A"
            (pack / "frontend").mkdir(parents=True)
            spec = pdk.read_json(ROOT / pack.name / "upstream.json")
            overlay = spec["overlays"][0]
            expected = [Path(p).relative_to("frontend/models") for p in overlay["entries"]]
            expected.append(Path("libs.ref/sky130_fd_pr/spice/example.spice"))
            buf = io.BytesIO()
            with tarfile.open(fileobj=buf, mode="w") as tar:
                for name in [f"sky130A/{p.as_posix()}" for p in expected] + [
                    "sky130B/libs.tech/ngspice/wrong.spice", "sky130A/libs.tech/other/example"
                ]:
                    item = tarfile.TarInfo(name)
                    item.size = 1
                    tar.addfile(item, io.BytesIO(b"*"))
            payload = zstd.compress(buf.getvalue())
            asset = spec["volare"]["assets"][0]
            spec["volare"]["assets"] = [asset]
            manifest = pack / "upstream.json"
            manifest.write_text(json.dumps(spec), encoding="utf8")
            with patch("urllib.request.urlopen", return_value=io.BytesIO(payload)):
                with self.assertRaisesRegex(ValueError, "SHA-256 mismatch"):
                    pdk.fetch_models(pack)
            self.assertFalse((pack / "frontend/models").exists())
            asset["sha256"] = hashlib.sha256(payload).hexdigest()
            manifest.write_text(json.dumps(spec), encoding="utf8")
            with patch("urllib.request.urlopen", return_value=io.BytesIO(payload)):
                target = pdk.fetch_models(pack)
            self.assertCountEqual([p.relative_to(target) for p in target.rglob("*") if p.is_file()], expected)
            with self.assertRaisesRegex(RuntimeError, "already exists"):
                pdk.fetch_models(pack)


if __name__ == "__main__":
    unittest.main()

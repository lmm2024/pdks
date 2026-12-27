"""End-to-end starter and converter tests. Run from a checkout with both CLIs."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import pdk


class StarterTests(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.work = Path(scratch.name)

    def python(self, script, *args, fail=False):
        run = subprocess.run([sys.executable, "-B", ROOT/script, *args], cwd=self.work,
                             capture_output=True, text=True)
        self.assertEqual(run.returncode != 0, fail, run.stdout + run.stderr)
        return run.stdout

    def test_starter(self):
        for kind in ("complete", "adapter", "synthetic"):
            key = "lab-" + kind
            self.python("pdk.py", "init", key, "--kind", kind, "--out", self.work)
            self.python("pdk.py", "init", key, "--kind", kind, "--out", self.work, fail=True)
            result = self.python("pdk.py", "check", self.work/key, "--tools", "--hashes", "--json")
            self.assertTrue(json.loads(result)["ok"])
            readme = self.work/key/"README.md"
            readme.write_bytes(readme.read_bytes()+b"\n")
            self.python("pdk.py", "check", self.work/key, "--hashes", fail=True)
            self.python("pdk.py", "hashes", self.work/key, "--write")
            self.python("pdk.py", "check", self.work/key, "--hashes")

    def test_spice(self):
        file = self.work/"cards.sp"
        file.write_text("""* Explicit pins and inferred primitives
.model mn nmos(level=8)
.model mn nmos(level=8)
.model mp pmos
.model poly r
.model plate c
.model junction d
.model bip npn
.model ignored unknown
.subckt amp ip im out
+ bias vdd vss params: nf=1
.ends amp
""")
        out = self.work/"staging"
        result = json.loads(self.python("scripts/convert/spice.py", file, "--out", out))
        self.assertEqual((result["count"], result["pins"]), (7, 23))
        self.assertTrue(result["warnings"])
        for f in ("symbols.rnl","example.sp"):
            r = pdk.run_cmd([pdk.resolve_tool("rnl","RNL_CLI"),"check",f], out/"frontend/symbols")
            self.assertIn(b"0 errors, 0 violations, 0 warnings", r.stdout+r.stderr)
        file.write_text(".subckt bad a b\n.ends\n.subckt bad b a\n.ends\n")
        self.python("scripts/convert/spice.py", file, "--out", self.work/"duplicate", fail=True)

    def test_layers(self):
        tech, mapping, drf = (self.work/f for f in ("techfile","layermap","display.drf"))
        tech.write_text('''controls(viewTypeUnits((maskLayout "micron" 1000)) mfgGridResolution((0.005)))
layerDefinitions(techLayers((Wire 2 W)) techDisplays((Wire drawing signal t t t t t)))''')
        mapping.write_text("Wire drawing 47 3\n")
        drf.write_text("""drDefineColor((display sky 22 120 210))
drDefineStipple((display dots ((1 0) (0 1))))
drDefineLineStyle((display dash 1 (1 1 0 0)))
drDefinePacket((display signal dots dash sky sky))""")
        out = self.work/"converted"
        args = ["--techfile",tech,"--layermap",mapping,"--drf",drf]
        result = json.loads(self.python("scripts/convert/layers.py", *args, "--out", out))
        self.assertFalse(result["warnings"])
        self.assertIn("layer(47, 3)", (out/"tech.lyk").read_text())
        style = pdk.read_json(out/"viewer.styles.json")
        self.assertEqual(style["layers"][0]["color"], "#1678d2")
        (out/"main.lyk").write_text('''from __future__ import laylark_0_2

load("tech.lyk", "Tech")

@cell(tech=Tech, name="demo")
def sample() -> Structure:
    place(box((0, 0), (4, 1)), layer=tech().l_Wire_drawing)

@entry(tech=Tech, dbu=Tech.dbu, grid=Tech.grid)
def main():
    place(sample())
''')
        cli = pdk.resolve_tool("laylark","LAYLARK_CLI")
        pdk.run_cmd([cli,"check","--deep","main.lyk"], out)
        pdk.run_cmd([cli,"render","main.lyk","--styles","viewer.styles.json","-o","check.png"], out)
        mapping.write_text("Wire drawing 47 3\nOther drawing 47 3\n")
        self.python("scripts/convert/layers.py", *args, "--out", self.work/"ambiguous", fail=True)


if __name__ == "__main__":
    unittest.main()

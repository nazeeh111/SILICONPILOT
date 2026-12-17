"""Run from the package root after dune build."""
import json
import subprocess
import tempfile
import unittest
from pathlib import Path

import check
from measure import COMPILER, violations


class Regression(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.p = json.loads(Path("examples/smooth.json").read_text())

    def compile(self, cfg, code=0, name="rtl"):
        src, path = self.root/"input.json", self.root/name
        src.write_text(json.dumps(self.p))
        r = subprocess.run([COMPILER,src,path,*map(str,cfg)],capture_output=True)
        self.assertEqual(r.returncode,code,r.stderr)
        return path

    def test_bound_and_rejection(self):
        path = self.compile((0,1,0,1),2)
        self.assertFalse((path/"design.v").exists())
        self.assertEqual(json.loads((path/"report.json").read_text())["bound_q8"],32768)
        self.assertFalse(check.trace(self.p,0,1,0,1,path)["numerical_ok"])
        self.p.update(max_latency=1,min_msps=100)
        path = self.compile((8,1,0,1),2,"rate")
        self.assertEqual(json.loads((path/"report.json").read_text())["failed"],
                         ["max_latency","min_msps"])
        self.assertEqual(violations(dict(comb=3001,dsp=9),49,self.p),
                         ["comb","dsp","clock"])

    def test_bad_input(self):
        self.compile((9,1,0,1),1)
        self.p.update(taps=[-257])
        self.compile((4,1,0,1),1)
        self.p.update(taps=[1],unexpected=True)
        self.compile((4,1,0,1),1)

    def test_rtl(self):
        self.p.update(max_latency=32,min_msps=1,max_error_q8=1000000)
        for i,(taps,d,op,cfg) in enumerate([
                ([256],1,"fir",(8,1,0,1)),
                ([-256],16,"correlate",(0,1,1,2)),
                ([0],1,"fir",(8,1,0,2)),
                ([-128,128,127,-127],2,"fir",(0,3,1,2)),
                ([-256,256]*8,1,"correlate",(8,1,1,1)),
                ([31,-9,0,75,-5],3,"correlate",(5,2,0,2))]):
            with self.subTest(i=i):
                self.p.update(taps=taps,op=op,decimate=d)
                path = self.compile(cfg,name=str(i))
                stats = check.trace(self.p,*cfg,path)
                self.assertGreater(stats["stalled"],0)
                self.assertLessEqual(stats["peak_error_q8"],stats["bound_q8"])
                check.simulate(path)

    def test_detects_corruption(self):
        cfg = (4,2,1,2)
        path = self.compile(cfg)
        check.trace(self.p,*cfg,path)
        check.simulate(path)
        tb = path/"tb.v"
        tb.write_text(tb.read_text().replace("signalforge_top dut(.*);",
                      "signalforge_top dut(.*); initial force dut.out_data = 0;"))
        subprocess.run(["iverilog","-g2012","-o","bad.vvp","design.v","tb.v"],
                       cwd=path,check=True)
        result = subprocess.run(["vvp","bad.vvp"],cwd=path,capture_output=True)
        self.assertNotEqual(result.returncode,0)
        self.assertIn(b"cycle=",result.stdout)


if __name__ == "__main__":
    unittest.main()

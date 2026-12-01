"""Reconstructed guide Appendix B corpus: check expected, reference and IR behaviour."""
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from verify import execute_c, stage_case, WORK, LOG

expected = {
    "lv1_0_main": 0, "lv1_1_comments": 3, "lv1_3_int_oct": 0o1234 % 256,
    "lv1_4_int_hex": 0x133FAB % 256, "lv3_07_add": 3, "lv3_11_mul": 8,
    "lv3_15_mod": 3, "lv4_00_const": 1, "lv4_05_var_init": 1, "lv4_13_complex": 251,
    "lv5_5_scope": 8, "lv6_0_if": 1, "lv6_3_nested_if": 7, "lv7_00_while": 10,
    "lv7_07_break": 2, "lv8_00_int_func": 0, "lv8_07_recursion": 6765 % 256,
    "lv8_09_globals": 0, "lv8_11_short_circuit": 0,
}
outputs = {"lv8_09_globals": "0 10 11 1\n", "lv8_11_short_circuit": "0\n"}
data = ROOT / "tests/guide19"
assert {p.stem for p in data.glob("*.sy")} == set(expected)
WORK.mkdir(parents=True, exist_ok=True)
LOG.mkdir(exist_ok=True)
results = []
for name, status in expected.items():
    src = data / (name + ".sy")
    spec = {"in": "", "out": outputs.get(name, ""), "exit": status}
    reference = execute_c(src, name, spec, True)
    ir = stage_case(src, "ir")
    path = WORK / ("guide-" + name + ".c")
    path.write_text(ir)
    actual = execute_c(path, name, spec, False)
    results.append({"case": name, "reference": reference, "ir_run": actual})
    print(f"PASS {name}: exit={actual['exit']} stdout={actual['stdout']!r}")
(LOG / "guide19.json").write_text(json.dumps(results, indent=2, ensure_ascii=False) + "\n")
print(f"{len(results)} guide examples passed")

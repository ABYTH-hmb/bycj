"""Project 4 executable checks. Re-run from anywhere under the VM."""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "course"
WORK = ROOT / "build" / "verify"
LOG = ROOT / "logs"
DRIVER = ROOT / "sysyc"
RUNTIME = DATA / "sylib-mini.c"


def run(args, input_data=""):
    return subprocess.run(args, input=input_data, text=True, capture_output=True, timeout=15)


def require(result):
    if result.returncode:
        raise RuntimeError(f"{result.args}: {result.stderr}")
    return result.stdout


def read(path):
    return json.loads(path.read_text())


def samples():
    for c in read(ROOT / "tests/student.json"):
        yield "student", ROOT / "testbench/testcases/student" / (c["name"] + ".sy"), c
    for c in read(DATA / "cases.json"):
        path = DATA / "testbench/testcases/student" / (c["name"] + ".sy")
        yield "course", path, dict(c, **{"in":path.with_suffix(".in").read_text(),
                                         "out":path.with_suffix(".out").read_text()})


def execute_c(source, standard, c, reference):
    exe = WORK / ("reference" if reference else "derived")
    flags = ["-include", str(DATA/"sylib.h")] if reference else ["-Werror=implicit-function-declaration"]
    require(run(["cc", "-std=c11", "-O0", "-fwrapv", "-ffp-contract=off", *flags, "-x", "c", source,
                 RUNTIME, "-lm", "-o", exe]))
    res = run([exe], c["in"])
    if (res.stdout, res.returncode) != (c["out"], c["exit"]):
        raise AssertionError(f'{standard}: expected {(c["out"],c["exit"])}; got {(res.stdout,res.returncode)} {res.stderr}')
    return {"stdout":res.stdout,"exit":res.returncode}


def verify_price_boundary():
    source = ROOT / "testbench/testcases/student/price.sy"
    ir = LOG / "student-price.ir"
    observed = []
    for units, cost in ((5, 15), (6, 16)):
        case = {"in": f"{units}\n", "out": f"{cost}\n", "exit": cost}
        observed.append({
            "input": case["in"],
            "expected": {"stdout": case["out"], "exit": cost},
            "reference": execute_c(source, "price reference boundary", case, True),
            "ir_run": execute_c(ir, "price IR boundary", case, False),
        })
    (LOG / "price-boundary.json").write_text(json.dumps(observed, indent=2) + "\n")
    print("PASS price if-else boundary (inputs 5 and 6)")


def stage_case(path, stage, error="", line=None):
    res = run([DRIVER, stage, path])
    if not error:
        out = require(res)
        if not out.strip():
            raise AssertionError(f"empty {stage} output for {path.name}")
        return out
    pattern = rf"Error type {error} at Line " + (rf"{line}\b" if line else r"\d+")
    if res.returncode == 0 or res.stdout.strip() or not re.search(pattern, res.stderr):
        raise AssertionError(f"{path.name}: expected {pattern} and empty stdout, got {res}")
    return res.stderr


def test_all(full):
    WORK.mkdir(parents=True, exist_ok=True)
    LOG.mkdir(exist_ok=True)
    results = []
    for suite, source, case in samples():
        item = {"suite":suite,"case":case["name"],"input":case["in"],
                "reference":execute_c(source, case["name"], case, True)}
        if full:
            for stage in ("tokens", "ast", "check", "ir"):
                out = stage_case(source, stage)
                dest = LOG / f'{suite}-{case["name"]}.{stage}'
                dest.write_text(out)
            item["ir_run"] = execute_c(dest, case["name"], case, False)
        results.append(item)
        print(f'PASS {suite}/{case["name"]} {item}')
    if full:
        verify_price_boundary()
        for name, code, line, source in read(ROOT/"tests/negative.json"):
            p = WORK / f"{name}.sy"
            p.write_text(source)
            msg = stage_case(p, "ir", code, line).strip()
            results.append({"case":name,"source":source,"diagnostic":msg})
            print(f"PASS {name} {msg}")
        for stage, cases in read(ROOT/"tests/stages.json").items():
            for index, source in enumerate(cases,1):
                p = WORK / f"{stage}-{index}.sy"
                p.write_text(source)
                expected = {"ast":{7:"B"},"ir":{1:"13",3:"10",4:"9"}}.get(stage,{}).get(index,"")
                out = stage_case(p, stage, expected)
                (LOG/f"T{index}.{stage}").write_text(out)
                if stage == "ir" and not expected:
                    spec = {"in":"","out":"","exit":{2:1,5:1,6:2,7:120}[index]}
                    execute_c(LOG/f"T{index}.{stage}",p.name,spec,False)
                results.append({"case":p.stem,"stage":stage,"expected_error":expected})
                print(f"PASS {p.stem}")
    summary = LOG / ("results.json" if full else "reference.json")
    summary.write_text(json.dumps(results, ensure_ascii=False, indent=2))
    print(f'PASS {len(results)} checks ({summary.name})')


if __name__ == "__main__":
    if sys.argv[1:] not in (["all"], ["reference"]):
        sys.exit("usage: verify.py all|reference")
    test_all(sys.argv[1] == "all")

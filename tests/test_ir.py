"""Exercise the public compiler driver, structurally inspect IR, then run it."""
import argparse
import json
import os
import re
import subprocess
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[1]
CASES = {
    "function": ("10\n", 10, [r"int32_t fn_\d+\(int32_t v_\d+\)", r"= fn_\d+\("]),
    "array": ("0x1.8p+2\n", 6, [r"float \* ir_t\d+ = v_\d+ \+", r"ptrdiff_t ir_t\d+ = ir_t\d+ \* 3", r"= \(int32_t\)"]),
    "short": ("1 2\n", 1, [r"goto ir_rhs\d+;", r"ir_rhs\d+: ;\n\s+int32_t ir_t\d+ = fn_\d+\(\);"]),
    "mixed": ("12 0x1p+2 0\n", 16, [r"goto ir_while\d+;", r"goto ir_exit\d+;", r"0x1\.800000p0f"]),
    "zero": ("", 7, [r"static int32_t v_\d+\[1\] = \{0\};", r"int32_t v_\d+\[1\];"]),
}


def command(argv, **kwargs):
    result = subprocess.run(argv, capture_output=True, text=True, timeout=30, **kwargs)
    if result.returncode:
        raise RuntimeError(f"{argv} exited with {result.returncode}\n{result.stderr}")
    return result.stdout


def behavior(path):
    result = subprocess.run([path], capture_output=True, text=True, timeout=5)
    return result.stdout, result.returncode


def check(case, root, driver):
    stdout, rc, patterns = CASES[case]
    work = root / "build" / "ir-tests"
    logs = root / "logs" / "ir"
    work.mkdir(parents=True, exist_ok=True)
    logs.mkdir(parents=True, exist_ok=True)
    fixture = root / "tests" / "ir" / (case + ".sy")
    ir = command([driver, "ir", fixture])
    for pattern in patterns:
        if not re.search(pattern, ir):
            raise AssertionError(f"{case}: missing IR instruction matching {pattern}")
    irfile = logs / (case + ".c")
    irfile.write_text(ir)
    exe = work / case
    cc = os.getenv("CC", "cc")
    flags = [cc, "-std=c11", "-O0", "-fwrapv", "-ffp-contract=off"]
    runtime = root / "course" / "sylib-mini.c"
    command([*flags, "-pedantic-errors", "-Werror=implicit-function-declaration",
             "-Werror=incompatible-pointer-types", "-fsyntax-only", irfile])
    command([*flags, irfile, runtime, "-lm", "-o", exe])
    actual = behavior(exe)
    if actual != (stdout, rc):
        raise AssertionError(f"{case}: expected {(stdout, rc)!r}, got {actual!r}")
    reference = None
    if case != "zero":  # Zero logical extent is valid in SysY but is not ISO C11.
        refexe = work / (case + "-reference")
        command([*flags, "-include", root / "course" / "sylib.h",
                 "-x", "c", fixture, runtime, "-lm", "-o", refexe])
        reference = behavior(refexe)
        if reference != actual:
            raise AssertionError(f"{case}: reference {reference!r}, IR {actual!r}")
    return dict(case=case, stdout=actual[0], exit=actual[1], reference=reference,
                structural_checks=patterns)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, default=PROJECT)
    parser.add_argument("--driver", type=Path)
    args = parser.parse_args()
    root = args.root.resolve()
    driver = args.driver.resolve() if args.driver else root / "sysyc"
    rows = []
    for name in CASES:
        row = check(name, root, driver)
        rows.append(row)
        print(f"PASS IR/{name} stdout={row['stdout']!r} exit={row['exit']}")
    (root / "logs" / "ir" / "results.json").write_text(json.dumps(rows, indent=2))

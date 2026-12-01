"""Regression for independent TAC passes, register pressure and ABI saves."""
import json
from pathlib import Path
import re
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parents[1]
LOG = ROOT / "logs/optional/regalloc"
SOURCE = """int count;
int next(int x) { count = count+1; return x+count; }
int sum6(int a,int b,int c,int d,int e,int f) { return a+b+c+d+e+f; }
int loop(int n) {
    int i=0, total=0;
    while (i<n) {
        total=total+sum6(next(i),next(1),next(2),next(3),next(4),next(5));
        i=i+1;
    }
    return total;
}
int main() {
    int r=loop(getint());
    putint(r); putch(32); putint(count); putch(10); return r;
}
"""


def run(cmd, **kwargs):
    return subprocess.run(cmd, text=True, capture_output=True, timeout=60, **kwargs)


def stage(mode, path):
    result = run([ROOT / "sysyc", mode, path])
    if result.returncode:
        raise RuntimeError(f"{mode} {path}: {result.stderr}")
    return result.stdout


def check_passes(work):
    path = work / "one.sy"
    path.write_text("int main(){int x=3;int y=x+5;return y;}\n")
    baseline = stage("ir", path)
    prop = stage("ir-prop", path)
    assert " = (3) + (5);" in prop and " = (3) + (5);" not in baseline
    combined = stage("ir-opt", path)
    assert "return 8;" in combined
    path.write_text("int main(){return 46341*46341;}\n")
    assert " = -2147479015;" in stage("ir-fold", path)
    path.write_text("int main(){int z=0;return 3/z;}\n")
    assert "(3) / (0)" in stage("ir-opt", path)
    path.write_text("int main(){if(0)putint(99);putint(1);return 0;}\n")
    dead = stage("ir-dce", path)
    assert "putint(99);" not in dead and "putint(1);" in dead
    path.write_text('int main(){int x=8;putf("value = ir_t1 %d",x);return 0;}\n')
    string_operand = '"' + "".join(f"\\{c:03o}" for c in b"value = ir_t1 %d") + '"'
    assert string_operand in stage("ir-opt", path)
    path.write_text("int main(){float x=2.0;return x*3.0;}\n")
    assert " * " in stage("ir-opt", path).split("/* SysY main */")[1]
    print("PASS separate propagation/folding/dead-branch passes and protected operands")


def regalloc(work):
    path = LOG / "pressure.sy"
    path.write_text(SOURCE)
    trace = stage("reg-trace", path)
    (LOG / "pressure.trace").write_text(trace)
    assert "spill(stack)" in trace
    assert all(f" -> s{i}" in trace for i in range(1, 4))
    kernel = ["ir_t" + n for n in re.findall(r"^  ir_t(\d+) neighbors=.* -> spill\(stack\)$", trace, re.M)]
    assert kernel

    # The oracle is independent of the IR emitter. In iteration i, next has
    # returned 6*i+1 through 6*i+6 plus its argument; the six arguments sum to i+15.
    records = []
    for mode in ("asm", "asm-color", "asm-opt"):
        asm = stage(mode, path)
        assembly = LOG / (mode + ".s")
        assembly.write_text(asm)
        if mode == "asm-color":
            for r, offset in zip(("s1", "s2", "s3"), (-24, -32, -40)):
                assert f"sd {r}, {offset}(s0)" in asm and f"ld {r}, {offset}(s0)" in asm
            for name in kernel:
                assert f"# vstore {name}\n" in asm and f"# vload {name}\n" in asm
        exe = work / mode
        built = run(["riscv64-linux-gnu-gcc", "-march=rv64gc", "-mabi=lp64d", "-static",
                     assembly, ROOT / "course/sylib-mini.c", "-lm", "-o", exe])
        if built.returncode:
            raise RuntimeError(built.stderr)
        for n in (0, 1, 2, 3, 7):
            want = sum(37*i + 36 for i in range(n))
            result = run(["qemu-riscv64", exe], input=f"{n}\n")
            assert (result.stdout, result.returncode) == (f"{want} {6*n}\n", want % 256)
            records.append(dict(mode=mode, input=n, stdout=result.stdout, exit=result.returncode))
            print(f"{mode} input={n} stdout={result.stdout!r} exit={result.returncode}")
    (LOG / "results.json").write_text(json.dumps(records, indent=2) + "\n")
    print(f"PASS 15 RV64 executions, three colors, {len(kernel)} spills, calls and loop backedges")


if __name__ == "__main__":
    LOG.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory() as temp:
        check_passes(Path(temp))
        regalloc(Path(temp))

"""Run the C0 profile through its normal compiler entry points and compare observable results."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--compiler", type=Path, default=ROOT / "sysyc")
parser.add_argument("--runtime", type=Path, default=ROOT / "course/sylib-mini.c")
parser.add_argument("--rv", action="store_true", help="also run the O0 and optimized RV64 assembly")
args = parser.parse_args()
compiler = args.compiler.resolve()
runtime = args.runtime.resolve()

programs = {
    "sum_even": ((ROOT / "tests/c0/sum_even.c0").read_text(), 12),
    "bool-variable": ("int main(){bool b=2<3; b=!b||true; if(b)return 42;else return 3;}", 42),
    "while-decrement": ("int main(){int i=3;int j=1;while(i>0){j*=i; i--;}return j;}", 6),
    "nested-comment": ("/* outer /* inner */ tail */ int main(){return 0xFFFFFFFF;}", -1),
    "int32-wrap": ("int main(){int x=2147483647; x++;return x;}", -2147483648),
    "sub-assign": ("int main(){int x=30;x-=7;x*=3;x+=1;return x;}", 70),
    "nested-nearest-else": ("int main(){if(true)if(false)return 1;else return 2;return 3;}", 2),
    "short-circuit": ("bool spin(){return spin();}int main(){if(false&&spin())return 3;if(true||spin())return 9;return 1;}", 9),
    "for-empty-init-step": ("int main(){int i=1;for(;i<4;){i+=1;}return i;}", 4),
    "distinct-scopes": ("int main(){int x=0;{int i=2;x+=i;}{bool i=true;if(i)x+=3;}return x;}", 5),
    "void-and-parameters": ("void f(int n,bool b){if(b)return;}int main(){f(4,false);return 7;}", 7),
}
bad = {
    "integer-condition": ("int main(){if(1)return 1;return 2;}", "expected bool"),
    "bool-arithmetic": ("int main(){return true+1;}", "expected int"),
    "mix-equality": ("int main(){if(1==false)return 1;return 0;}", "expected int"),
    "wrong-return": ("bool f(){return 1;}int main(){return 1;}", "expected bool"),
    "wrong-arg": ("bool f(bool a){return a;}int main(){f(1);return 0;}", "expected bool"),
    "wrong-arity": ("int f(int a){return a;}int main(){return f();}", "too few arguments"),
    "undeclared": ("int main(){return x;}", "undeclared variable"),
    "missing-return": ("int f(bool b){if(b)return 1;}int main(){return 0;}", "not every path"),
    "uninitialized": ("int main(){int x;return x;}", "definite initialization"),
    "branch-init": ("int f(bool c){int x;if(c)x=3;return x;}int main(){return f(false);}",
                    "definite initialization"),
    "shadow": ("int main(){int x=3;{int x=2;}return x;}", "overlapping variable scopes"),
    "for-local": ("int main(){for(int i=0;i<3;i++){}return i;}", "undeclared variable"),
    "for-step-decl": ("int main(){for(int i=0;i<3;int j=2){}return 0;}", "declaration not permitted"),
    "for-no-condition": ("int main(){for(;;){}return 0;}", "expected scalar expression"),
    "non-c0-continue": ("int main(){while(true)continue;return 1;}", "expected scalar expression"),
    "non-c0-break": ("int main(){while(true)break;return 1;}", "expected scalar expression"),
    "postfix-in-expr": ("int main(){int x=2;return x++;}", "expected ;"),
    "bool-increment": ("int main(){bool x=true;x++;return 0;}", "expected int"),
    "wrong-entry": ("bool main(){return true;}", "requires int main"),
    "illegal-octal": ("int main(){return 010;}", "leading zeros"),
    "oversized-dec": ("int main(){return 2147483649;}", "out of range"),
    "oversized-hex": ("int main(){return 0x100000000;}", "out of range"),
    "contract-rejected": ("//@requires true;\nint main(){return 0;}", "contracts are outside"),
    "unknown-library": ("int main(){putint(9);return 0;}", "undeclared function"),
    "synced-call-namespace": ("int f(){return 0;}int main(){int f=1;return f();}", "local variable"),
}


def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True, timeout=8)


with tempfile.TemporaryDirectory() as folder_name:
    folder = Path(folder_name)
    source = folder / "program.c0"
    for name, (text, expected) in programs.items():
        source.write_text(text)
        ast = run([compiler, "c0-ast", source])
        assert ast.returncode == 0 and "func c0f_main" in ast.stdout, (name, ast.stderr)
        if name == "sum_even":
            for node in ("while", "call c0f_even", "binary +", "ref c0v_sum"):
                assert node in ast.stdout, (name, node)
        modes = ["c0-ir"] + (["c0-asm", "c0-asm-opt"] if args.rv else [])
        for mode in modes:
            lowered = run([compiler, mode, source])
            assert lowered.returncode == 0, (name, mode, lowered.stderr)
            native = mode == "c0-ir"
            code = folder / ("generated.c" if native else "generated.s")
            code.write_text(lowered.stdout)
            exe = folder / "program"
            compiler_flags = (["cc", "-std=c11", "-Werror=implicit-function-declaration", "-fwrapv"]
                              if native else ["riscv64-linux-gnu-gcc", "-static"])
            linked = run([*compiler_flags, code, runtime, "-lm", "-o", exe])
            assert linked.returncode == 0, (name, mode, linked.stderr)
            observed = run([exe] if native else ["qemu-riscv64", exe])
            assert (observed.stdout, observed.returncode) == (f"{expected}\n", 0), (name, mode, observed)
            print(f"PASS {name} {mode} stdout={observed.stdout!r} exit=0")
    for name, (text, error) in bad.items():
        source.write_text(text)
        result = run([compiler, "c0-ir", source])
        assert result.returncode == 1 and result.stdout == "" and error in result.stderr, (name, result)
        print(f"PASS {name} rejected: {result.stderr.splitlines()[0]}")
print(f"PASS {len(programs)} C0 execution and {len(bad)} C0 rejection cases")

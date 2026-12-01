"""Run LP64D interoperability and storage edge cases on the actual RV64 target."""
import argparse
import json
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
CC = ["riscv64-linux-gnu-gcc", "-march=rv64gc", "-mabi=lp64d", "-static"]


def run(command):
    return subprocess.run(command, check=True, text=True, capture_output=True).stdout


def main():
    options = argparse.ArgumentParser(description=__doc__)
    options.add_argument("--compiler", type=Path, default=ROOT / "sysyc")
    options.add_argument("--mode", default="asm")
    options.add_argument("--output", type=Path, default=ROOT / "logs/rv-abi.json")
    args = options.parse_args()
    compiler = args.compiler.resolve()
    results = []
    with TemporaryDirectory(prefix="forth-rv-abi-") as folder:
        work = Path(folder)
        source, asm, cfile = (work / n for n in ("test.sy", "test.s", "harness.c"))
        program = work / "program"

        def generate(s):
            source.write_text(s, encoding="utf-8")
            return run([compiler, args.mode, source])

        def verify(name, assembly, expected, c_source=None):
            asm.write_text(assembly, encoding="utf-8")
            files = [asm]
            if c_source:
                cfile.write_text(c_source, encoding="utf-8")
                files.append(cfile)
            run([*CC, *files, ROOT / "course/sylib-mini.c", "-lm", "-o", program])
            proc = subprocess.run(["qemu-riscv64", program], text=True, capture_output=True,
                                  timeout=10, check=False)
            if (proc.stdout, proc.returncode) != expected:
                raise AssertionError((name, expected, proc.stdout, proc.returncode, proc.stderr))
            results.append({"case": name, "stdout": proc.stdout, "exit": proc.returncode})
            print(f"PASS {name}: stdout={proc.stdout!r} exit={proc.returncode}")

        # Nine floats consume the complete fa register bank and one integer
        # register. Nine subsequent integers cross over from a registers to stack.
        params = [("float", f"f{i}", f"{i}.5") for i in range(9)]
        params += [("int", f"i{i}", str(-90 + 7*i)) for i in range(9)]
        signature = ", ".join(f"{ty} {name}" for ty, name, value in params)
        values = ", ".join(value for ty, name, value in params)
        checks = "\n".join(f"if ({name} != {value}) return {100 + i};"
                           for i, (ty, name, value) in enumerate(params))
        result = "7.5"
        body = checks + "\nreturn " + result + ";"
        sy = (f"float mix({signature}) {{ {body} }}\n"
              f"int main() {{ if (mix({values}) == {result}) return 7; return 1; }}\n")
        assembly = generate(sy)
        # Resolve the internal symbol by the IR's source-name annotation;
        # no test depends on a fixed compiler symbol number.
        ir = run([compiler, "ir", source])
        symbol = re.search(r"float (fn_\d+)\([^)]*\) \{ /\* SysY mix \*/", ir).group(1)

        def without_function(name):
            pattern = rf"(?m)^\.globl {name}\n\.type {name}, @function\n[\s\S]*?^\.size {name}, \.-{name}\s*$"
            text, count = re.subn(pattern, "", assembly)
            if count != 1:
                raise AssertionError(f"Expected one separately declared function {name}")
            return text

        # Each direction uses a real separately compiled C peer. Two mutually
        # compatible bugs in our own caller and callee cannot pass both checks.
        c_caller = (f"extern float target({signature}) __asm__(\"{symbol}\");\n"
                    f"int main(void) {{ return target({values}) == {result} ? 7 : 1; }}\n")
        verify("C caller -> generated callee, mixed registers/stack and float return",
               without_function("main"), ("", 7), c_caller)
        c_callee = (f"float target({signature}) __asm__(\"{symbol}\");\n"
                    f"float target({signature}) {{ {body} }}\n")
        verify("generated caller -> C callee, mixed registers/stack and float return",
               without_function(symbol), ("", 7), c_callee)

        cases = [
            ("large frame and >12-bit offsets",
             "int main(){int a[1600]={1,2};float b[900]={2.,1.};a[1599]=11;b[899]=3.;"
             "return a[1599]+b[899]+a[0]+b[0]+a[32]+b[188];}", 17),
            ("signed zero and unordered floating comparisons",
             "int main(){float a=-0.;float b=0./0.;if(a)return 1;if(!b)return 2;"
             "if(b==b)return 3;if(b!=b)return 11;return 4;}", 11),
            ("subarray parameter and visible write through an alias",
             "int setrow(int a[],int x){a[0]=x;return a[1];}"
             "int main(){int a[2][2]={{1,2},{3,4}};int v=setrow(a[1],6);"
             "return v+a[1][0];}", 10),
        ]
        for name, source_text, status in cases:
            verify(name, generate(source_text), ("", status))

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

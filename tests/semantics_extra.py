"""Focused SysY semantic contract checks. Run with the path to a built compiler."""
from pathlib import Path
import subprocess
import sys
import tempfile


CASES = [
    ("entry_missing", 13, "int g;"),
    ("entry_type", 13, "float main(){return 0.0;}"),
    ("entry_params", 13, "int main(int n){return n;}"),
    ("scalar_arg_type", 9, "int f(float n){return n;} int main(){return f(1);}"),
    ("scalar_arg_ok", 0, "int f(float n){return n;} int main(){return f(1.0);}"),
    ("int_array_init", 12, "int main(){int a[1]={1.5};return a[0];}"),
    ("float_array_init", 0, "int main(){float a[1]={1};return a[0];}"),
    ("scalar_conversion", 0, "int main(){int n=3.5;float m=n;return m;}"),
    ("nonconstant_global", 13, "int a=2; int b=a+1; int main(){return b;}"),
    ("negative_extent", 13, "int main(){int a[-1];return 0;}"),
    ("zero_extent", 0, "int main(){int a[2][0]={{},{}};return 0;}"),
    ("zero_extent_overfull", 13, "int main(){int a[2][0]={{},{},{}};return 0;}"),
    ("array_sliced_arg", 0, "int f(int a[]){return a[1];} int main(){int a[2][2]={{1},{2}};return f(a[1]);}"),
    ("array_stride_mismatch", 9, "int f(int a[][2]){return 1;} int main(){int a[1][3];return f(a);}"),
    ("const_array_index", 0, "const int m[3][2]={1,2,{3},5};int main(){int a[m[1][0]];return m[1][1];}"),
    ("format_ok", 0, 'int main(){putf("%d %c %f",3,10,1.5);return 0;}'),
    ("format_type", 9, 'int main(){putf("%f",2);return 0;}'),
    ("format_missing", 9, 'int main(){putf("%d");return 0;}'),
    ("format_extra", 9, 'int main(){putf("test",2);return 0;}'),
    ("format_unknown", 9, 'int main(){putf("%n",2);return 0;}'),
    ("format_trailing_percent", 9, 'int main(){putf("x%");return 0;}'),
    ("format_octal_percent", 0, r'int main(){putf("\045d",2);return 0;}'),
    ("format_octal_mismatch", 9, r'int main(){putf("\045f",2);return 0;}'),
]


def main():
    binary = Path(sys.argv[1] if len(sys.argv) > 1 else "./sysyc").resolve()
    with tempfile.TemporaryDirectory() as folder:
        for name, code, source in CASES:
            sy = Path(folder) / (name + ".sy")
            sy.write_text(source, encoding="utf-8")
            proc = subprocess.run([binary, "check", sy], capture_output=True, text=True)
            if code:
                ok = proc.returncode != 0 and not proc.stdout and f"Error type {code} at Line" in proc.stderr
            else:
                ok = proc.returncode == 0 and "SYMBOL" in proc.stdout
            if not ok:
                raise SystemExit(f"FAIL {name}: exit={proc.returncode}, stderr={proc.stderr}, stdout={proc.stdout}")
            print("PASS", name)
    print(f"SEMANTIC EDGE TESTS: {len(CASES)} PASS")


if __name__ == "__main__":
    main()

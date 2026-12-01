"""Check the optional multi-error front end and definite-initialization analysis."""
import subprocess
import sys
import tempfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DRIVER = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / "sysyc"


def check(folder, label, mode, source, expected=()):
    path = folder / (label + ".sy")
    path.write_text(source, encoding="utf-8")
    result = subprocess.run([DRIVER, mode, path], capture_output=True,
                            text=True, timeout=5, check=False)
    lines = result.stderr.splitlines()
    if result.returncode != (1 if expected else 0) or len(lines) != len(expected) or any(
            part not in line for part, line in zip(expected, lines)):
        raise AssertionError(f"{label} [{mode}] got {result.returncode}, {lines}; expected {expected}")
    if mode in ("diagnose", "lint") and result.stdout:
        raise AssertionError(f"{label}: unexpected standard output {result.stdout!r}")
    print(f"PASS {label} [{mode}]")
    for line in lines:
        print("  " + line)


def run():
    malformed = """int main() {
  @; int x = ;
  int y = ;  中;
  return 0;
}"""
    recovery = [
        ("mixed-four-errors", "diagnose", malformed,
         ["type A at Line 2: column 3", "type B at Line 2: column 14",
          "type B at Line 3: column 11", "type A at Line 3: column 14"]),
        ("strict-first-error", "ast", malformed, ["type A at Line 2: column 3"]),
        ("statement-resync", "diagnose", "int f() { int x=; } int main(){ return +; }",
         ["type B at Line 1", "type B at Line 1"]),
        ("unterminated-at-eof", "diagnose", "int main(){} /*",
         ["unterminated block comment"]),
        ("numeric-boundaries", "diagnose", "int main(){09;1e+;return 0;}",
         ["malformed numeric literal", "malformed numeric literal"]),
        ("escape-and-unicode", "diagnose", 'int main(){putf("bad\\z");中;return 0;}',
         ["unknown format-string escape", "invalid source character"]),
        ("unexpected-eof", "diagnose", "int main(){ int x = ", ["unexpected 'EOF'"]),
        ("empty-source", "diagnose", "", ["unexpected 'EOF'"]),
        ("valid-front-end", "diagnose", "int main(){return 0;}", []),
        ("reduction-errors", "diagnose", "int main(){return !4;return !2;}",
         ["logical ! requires a condition", "logical ! requires a condition"]),
        ("global-resync", "diagnose", "int a=;float b=;int main(){return 0;}",
         ["type B at Line 1", "type B at Line 1"]),
        ("close-brace-resync", "diagnose", "int f(){int x=} int main(){return +;}",
         ["unexpected '}'", "unexpected ';'"]),
    ]
    flow = [
        ("scalar-read", "int x; return x;", ["'x' may be uninitialized"]),
        ("self-init", "int x=x+1; return x;", ["'x' may be uninitialized"]),
        ("unknown-branch", "int x;if(getint())x=1;return x;", ["'x' may be uninitialized"]),
        ("both-branches", "int x;if(getint())x=1;else x=2;return x;", []),
        ("branch-returns", "int x;if(getint())return 4;else x=2;return x;", []),
        ("zero-loop", "int x;while(getint()){x=1;}return x;", ["'x' may be uninitialized"]),
        ("break-initialized", "int x;while(1){if(getint())continue; x=3;break;} return x;", []),
        ("break-uninitialized", "int x;while(1){if(getint())break;x=2;break;}return x;",
         ["'x' may be uninitialized"]),
        ("loop-local", "int i=0;while(i<5){int x;putint(x);x=5;i=i+1;}return i;",
         ["'x' may be uninitialized"]),
        ("shadow", "int x=3;{int x;putint(x);}return x;", ["'x' may be uninitialized"]),
        ("partial-array", "int a[2][2];a[1][0]=1;return a[1][1];", ["'a[...]' may be uninitialized"]),
        ("known-array-element", "int a[2][2];a[1][0]=1;return a[1][0];", []),
        ("full-array", "int a[2];a[0]=1;a[1]=2;return a[getint()];", []),
        ("dynamic-store", "int a[2];a[getint()]=1;return a[1];", ["'a[...]' may be uninitialized"]),
        ("implicit-array-zero", "int a[2][2]={{3}};return a[1][1];", []),
        ("short-circuit", "int x;if(0&&x)return 3;if(1||x)return 2;return x;", []),
        ("const-condition", "const int c=1;int x;if(c)x=1;return x;", []),
        ("unreachable", "int x;while(1){continue;}return x;", []),
        ("two-reads", "int a,b;if(getint())putint(a);else putint(b);return 0;",
         ["'a' may be uninitialized", "'b' may be uninitialized"]),
        ("whole-some-join", "int a[2];if(getint()){a[0]=1;a[1]=2;}else a[1]=2;return a[1];", []),
        ("undefined-lvalue-index", "int a[2];int i;a[i]=2;return 0;", ["'i' may be uninitialized"]),
    ]
    with tempfile.TemporaryDirectory() as name:
        folder = Path(name)
        for label, mode, source, expected in recovery:
            check(folder, label, mode, source, expected)
        for label, body, expected in flow:
            check(folder, label, "lint", "int main(){" + body + "}", expected)
        check(folder, "global-and-params", "lint",
              "int g;int f(int a[], int x){return a[x]+g;}int main(){int a[1]={};return f(a,0);}")
    print(f"PASS {len(recovery)} recovery/strict and {len(flow) + 1} data-flow cases")


if __name__ == "__main__":
    run()

#!/usr/bin/env python3
"""Independent lexer/parser acceptance tests. Run from any directory."""
from pathlib import Path
import argparse
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--compiler", type=Path, default=ROOT / "sysyc")
parser.add_argument("--verbose", action="store_true", help="show full tokens and ASTs for report evidence")
args = parser.parse_args()
compiler = args.compiler.resolve()
count = 0


def check(label, mode, source, *, tokens=None, contains=(), error=None, inspect=None):
    global count
    with tempfile.TemporaryDirectory() as tmp:
        p = Path(tmp) / "input.sy"
        p.write_bytes(source.encode())
        run = subprocess.run([str(compiler), mode, p], capture_output=True, text=True)
    if error:
        assert run.returncode and error in run.stderr and not run.stdout, (label, run)
    else:
        assert run.returncode == 0, (label, run.stderr)
        if tokens is not None:
            found = [v.split(maxsplit=2)[1] for v in run.stdout.splitlines()]
            assert found == tokens.split() + ["EOF"], (label, found)
        for fragment in contains:
            assert fragment in run.stdout, (label, fragment, run.stdout)
        if inspect:
            inspect(run.stdout)
    count += 1
    print(f"PASS {label}")
    if args.verbose:
        print(source)
        print((run.stderr if error else run.stdout).rstrip())


def tree_shape(text):
    # Nested if must be the second child of outer if; else belongs to inner if.
    lines = text.splitlines()
    kinds = [(len(s)-len(s.lstrip()), s.split()[0]) for s in lines]
    i = kinds.index((6,"if")); j = kinds.index((8,"if"))
    assert i < j and kinds[j+1:j+4] == [(10,"ref"),(10,"return"),(12,"int")]
    assert kinds[j+4] == (10,"return")


check("4.2 T1 minimal", "tokens", "int main(){return 0;}", tokens="int IDENT ( ) { return INT_CONST ; }")
check("4.2 T2 const/array", "tokens", "const int N=10;int a[N];",
      tokens="const int IDENT = INT_CONST ; int IDENT [ IDENT ] ;")
check("4.2 T3 signed expression", "tokens", "if(x>0)y=1;else y=-1;",
      tokens="if ( IDENT > INT_CONST ) IDENT = INT_CONST ; else IDENT = - INT_CONST ;")
check("4.2 T4 while", "tokens", "while(i<100)i=i+1;",
      tokens="while ( IDENT < INT_CONST ) IDENT = IDENT + INT_CONST ;")
check("4.2 T5 recursion", "tokens", "int fact(int n){if(n<=1)return 1;return n*fact(n-1);}",
      tokens="int IDENT ( int IDENT ) { if ( IDENT <= INT_CONST ) return INT_CONST ; return IDENT * IDENT ( IDENT - INT_CONST ) ; }")
check("4.2 T6 decimal/hex float", "tokens", "float p=3.14;float q=1e2;float r=0x1.8p+1;",
      tokens="float IDENT = FLOAT_CONST ; float IDENT = FLOAT_CONST ; float IDENT = FLOAT_CONST ;")
check("4.2 T7 indexing", "tokens", "int x[10];x[0]=1;x[9]=100;",
      tokens="int IDENT [ INT_CONST ] ; IDENT [ INT_CONST ] = INT_CONST ; IDENT [ INT_CONST ] = INT_CONST ;")
check("4.2 comments, CRLF, Unicode columns", "tokens", "//整行\r\n/*中*/  int ab;",
      contains=["2:8 int int","2:12 IDENT ab"])
check("4.2 complete keyword and operator matching", "tokens", "int_x==int&&voided!=float || !a",
      tokens="IDENT == int && IDENT != float || ! IDENT")
check("4.2 numeric boundaries", "tokens", "0xFFFFFFFF 0377 .5 2. 08.e2 0X.Fp-1 0xe+1",
      tokens="INT_CONST INT_CONST FLOAT_CONST FLOAT_CONST FLOAT_CONST FLOAT_CONST INT_CONST + INT_CONST")
for val in ("0x","0x1.","0x.p1","1e+","09","0x1p","4ff","4294967296","1e99"):
    check("4.2 reject numeric "+val, "tokens", val, error="Error type A at Line 1: column 1")
check("4.2 illegal character","tokens","int main(){\n  ~;}",error="Error type A at Line 2: column 3")
check("4.2 unterminated block comment","tokens","\n /*a",error="Error type A at Line 2: column 2")

check("4.3 T1 function/return","ast","int main(){return 0;}",
      contains=["program ","func main","type int","params ","block ","return ","int 0"])
check("4.3 T2 declaration and assignment","ast","int main(){int a,b;a=1;b=2;return a+b;}",
      contains=["var a","var b","assign ","binary +"])
check("4.3 T3 if/else","ast","int main(){int x=1,y;if(x>0)y=1;else y=2;return y;}",
      contains=["if ","binary >","int 2"])
check("4.3 T4 while","ast","int main(){int i=0;while(i<10)i=i+1;return i;}",
      contains=["while ","binary <","binary +"])
check("4.3 T5 recursive function","ast","int fact(int n){if(n<=1)return 1;return n*fact(n-1);}",
      contains=["func fact","param n","binary <=","call fact"])
check("4.3 T6 multidimensional initializer","ast","int main(){float a[2][3]={{1.5},{2.5}};return a[1][0];}",
      contains=["type float","dims ","list ","float 2.5","ref a"])
check("4.3 T7 missing initializer","ast","int main(){int x=;return 0;}",error="Error type B at Line 1")
check("4.3 nearest else","ast","int main(){if(a)if(b)return 1;else return 2;return 3;}",inspect=tree_shape)
check("4.3 arithmetic precedence","ast","int main(){return 1+2*3;}",
      contains=["        binary +","          binary *"])
check("4.3 reject comparison in Exp","ast","int main(){return 1<2;}",error="Error type B")
check("4.3 reject ! in Exp","ast","int main(){return !0;}",error="Error type B")
check("4.3 allow ! in Cond","ast","int main(){if (!0) return 1; return 0;}",contains=["unary !"])
check("4.3 condition context through arithmetic parentheses","ast","int main(){if ((!0)) return 1;return 0;}",
      contains=["unary !"])
check("4.3 ordinary Exp through parentheses","ast","int main(){return ((!0));}",error="Error type B")
check("4.3 reject top-level statement","ast","a=1;",error="Error type B")
check("4.3 unsized formal and comma declarator","ast","void f(float a[][3]){int x,y;return;}",
      contains=["param a","empty ","int 3","var x","var y"])
check("4.3 special format argument","ast",'int main(){putf("%d\\n",1);return 0;}',contains=["call putf","string "])
check("4.3 reject ordinary string expression","ast",'int main(){return "x";}',error="Error type B")
print(f"{count} front-end cases passed")

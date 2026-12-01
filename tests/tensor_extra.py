"""Exercise the bounded SysY2026 extension on the reference and RV64 paths."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parents[1]
ARCHIVE = "b49c7f4496435474d33c6226b355e0e7548b1643a478091a912e6bf5c1864d2f"
SOURCE = ("https://gitlab.eduxiji.net/api/v4/projects/csc1%2Fnscscc%2Fcompiler2026/"
          "repository/blobs/410f1df193987522e019cdfc6eac1007dbadd223/raw")


def archive_digest(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def official_cache():
    cache = ROOT / "build/official-tensor-2026.tar.gz"
    if cache.is_file() and archive_digest(cache) == ARCHIVE:
        return cache
    cache.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=cache.parent, delete=False) as temp:
        partial = Path(temp.name)
    try:
        with urlopen(SOURCE, timeout=60) as response, partial.open("wb") as dest:
            shutil.copyfileobj(response, dest)
        if archive_digest(partial) != ARCHIVE:
            raise ValueError("Unexpected organizer archive SHA-256 after download")
        partial.replace(cache)
    finally:
        partial.unlink(missing_ok=True)
    return cache


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compiler", type=Path, default=ROOT / "sysyc")
    corpus = parser.add_mutually_exclusive_group()
    corpus.add_argument("--official", action="store_true",
                        help="use verified cached organizer inputs, downloading them on first use")
    corpus.add_argument("--official-archive", type=Path, help="read this verified organizer archive")
    parser.add_argument("--output", type=Path, default=ROOT / "logs/tensor.json")
    args = parser.parse_args()
    compiler = args.compiler.resolve()
    here = ROOT / "tests/tensor"
    positive = [
        ("matrix with scalar evaluated once", (here / "matrix.sy").read_text(), "59 65\n140 155\n", 1),
        ("matrix assignment aliases input", "int main(){tensor int a[2][2]={{1,2},{3,4}};"
         "a=a@a;return a[0][0]+a[0][1]+a[1][0]+a[1][1];}", "", 54),
        ("float elementwise and unary", "int main(){tensor float a[2][2]={{1.,2.},{3.,4.}};"
         "tensor float b[2][2]=-(a*2.0)+1.0;return -b[0][1]-b[1][1];}", "", 10),
        ("rank one remainder, division and subtraction", "int main(){tensor int a[2]={7,17};"
         "tensor int b[2]=a%5+2*(a/5)-1;return b[0]+b[1];}", "", 10),
        ("shadow names and preserve source literals",
         'int main(){int __tensor_1=4;tensor int a[1]={3};{int a=2;__tensor_1=__tensor_1+a;}'
         'tensor int b[1]=a+__tensor_1; /* tensor float @ */ return b[0];}', "", 9),
    ]
    negative = [
        ("incompatible matmul", (here / "bad_shape.sy").read_text(), "MxN"),
        ("rank-mismatched addition", "int main(){tensor int a[1];tensor int b[1][1];a=a+b;return 0;}", "shapes"),
        ("scalar element type mismatch", "int main(){tensor int a[2];a=a+1.;return 0;}", "same element type"),
        ("tensor to scalar", "int main(){tensor int a[2];int x=a;return x;}", "every index"),
        ("scalar to tensor", "int main(){tensor int a[2];a=2;return 0;}", "assignment"),
        ("partial element", "int main(){tensor int a[2][3];return a[1];}", "every index"),
        ("zero dimension", "int main(){tensor int a[0];return 0;}", "positive"),
        ("unsupported tensor parameter", "int f(tensor int a[]){return 0;}int main(){return 0;}", "formal"),
        ("float remainder", "int main(){tensor float a[2];a=a%2.;return 0;}", "requires int"),
    ]
    archive = official_cache() if args.official else args.official_archive
    if archive:
        if archive_digest(archive) != ARCHIVE:
            raise ValueError("Unexpected organizer archive SHA-256")
        with tarfile.open(archive) as tar:
            cases = sorted(m.name for m in tar if "/h_functional/test0" in m.name
                           and "_tensor_" in m.name and m.name.endswith(".sy"))
            if len(cases) != 9:
                raise AssertionError(cases)
            for path in cases:
                source = tar.extractfile(path).read().decode()
                result = tar.extractfile(path[:-3] + ".out").read().decode().splitlines(keepends=True)
                positive.append((Path(path).stem, source, "".join(result[:-1]), int(result[-1])))

    records = []
    with tempfile.TemporaryDirectory() as directory:
        work = Path(directory)
        sy, ir, asm, exe = [work / name for name in ("input.sy", "test.c", "test.s", "program")]
        for name, source, expected, status in positive:
            sy.write_text(source)
            for mode, generated, commands, runner in [
                ("tensor-ir", ir, ["cc", "-std=c11", "-fwrapv", "-ffp-contract=off"], []),
                ("tensor-asm", asm, ["riscv64-linux-gnu-gcc", "-march=rv64gc", "-mabi=lp64d", "-static"],
                 ["qemu-riscv64"]),
                ("tensor-asm-opt", asm, ["riscv64-linux-gnu-gcc", "-march=rv64gc", "-mabi=lp64d", "-static"],
                 ["qemu-riscv64"]),
            ]:
                p = subprocess.run([compiler, mode, sy], text=True, capture_output=True, check=True)
                generated.write_text(p.stdout)
                subprocess.run([*commands, generated, ROOT / "course/sylib-mini.c", "-lm", "-o", exe], check=True)
                run = subprocess.run([*runner, exe], text=True, capture_output=True, timeout=10)
                if (run.stdout, run.returncode) != (expected, status):
                    raise AssertionError((name, mode, repr(run.stdout), run.returncode, expected, status))
            print(f"PASS {name}: C11 / RV64 / RV64 optimized, stdout={expected!r} exit={status}")
            records.append({"case": name, "modes": ["tensor-ir", "tensor-asm", "tensor-asm-opt"],
                            "stdout": expected, "exit": status})
        for name, source, message in negative:
            sy.write_text(source)
            p = subprocess.run([compiler, "tensor-ir", sy], text=True, capture_output=True)
            if p.returncode == 0 or p.stdout or message not in p.stderr or "column" not in p.stderr:
                raise AssertionError((name, p))
            records.append({"case": name, "diagnostic": p.stderr.strip()})
            print(f"PASS {name}: {p.stderr.strip()}")
        sy.write_text(positive[0][1])
        p = subprocess.run([compiler, "ir", sy], text=True, capture_output=True)
        if p.returncode == 0 or p.stdout:
            raise AssertionError("The SysY2022 grammar must stay independent")
        records.append({"case": "SysY2022 mode rejects tensor input", "diagnostic": p.stderr.strip()})
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(records, indent=2) + "\n")
    print(f"{len(positive)} positive cases x 3 execution modes = {3 * len(positive)} runs; "
          f"{len(negative)} diagnostic rejections + 1 SysY2022 mode rejection")


if __name__ == "__main__":
    main()

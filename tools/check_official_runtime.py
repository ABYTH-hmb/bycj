"""Verify a compiled SysY program against the 2022 organizer runtime on native Linux."""
import argparse
import hashlib
from pathlib import Path
import subprocess
import urllib.request


PROJECT = Path(__file__).resolve().parents[1]
API = "https://gitlab.eduxiji.net/api/v4/projects/csc1%2Fnscscc%2Fcompiler2022/repository/blobs/"
FILES = {
    "sylib.c": ("dc3d92c99e3ea623ba859cbeb2d9013367bf5003",
                "e107cdefe003f1efbff2d62a07da66db4d496d5dd20e46128338ce39c26fba30"),
    "sylib.h": ("de9066babd7c8d54706488ce5dbd274b2885b467",
                "addec63cea1fd692f1435aa0ced0997c20a8a89029f7d7ae27f8cdbfcf7ed0a6"),
}


def cached_source(folder, name, blob, checksum):
    dest = folder / name
    if dest.is_file():
        data = dest.read_bytes()
    else:
        with urllib.request.urlopen(API + blob + "/raw", timeout=20) as response:
            data = response.read()
    if hashlib.sha256(data).hexdigest() != checksum:
        raise SystemExit(f"Checksum mismatch for {name}. Expected SHA-256 {checksum}")
    if not dest.is_file():
        dest.write_bytes(data)
    print("SHA256", name, checksum, flush=True)


def main():
    args = argparse.ArgumentParser()
    args.add_argument("--compiler", type=Path, default=PROJECT / "sysyc")
    args.add_argument("--build", type=Path, default=PROJECT / "build" / "official-runtime-2022")
    opt = args.parse_args()
    folder = opt.build.resolve()
    folder.mkdir(parents=True, exist_ok=True)
    for name, (blob, checksum) in FILES.items():
        cached_source(folder, name, blob, checksum)

    src = PROJECT / "tests" / "official_runtime.sy"
    ir = subprocess.run([str(opt.compiler.resolve()), "ir", str(src)], capture_output=True, check=True).stdout
    irfile = folder / "program.ir.c"
    irfile.write_bytes(ir)
    exe = folder / "program"
    subprocess.run(["cc", "-std=c11", "-O0", str(irfile), str(folder / "sylib.c"), "-o", str(exe)], check=True)
    run = subprocess.run([str(exe)], input="7\n", text=True, capture_output=True)
    if run.stdout != "n=7 tag=A f=1.500000\n" or run.returncode != 7:
        raise SystemExit(f"Output/exit mismatch: stdout={run.stdout!r}, exit={run.returncode}")
    if "Timer@0002-0005:" not in run.stderr or "TOTAL:" not in run.stderr:
        raise SystemExit("Invalid timer source locations: " + run.stderr)
    print("stdout =", repr(run.stdout))
    print("exit   =", run.returncode)
    print(run.stderr, end="")
    print("OFFICIAL SYSY2022 RUNTIME: PASS")


if __name__ == "__main__":
    main()

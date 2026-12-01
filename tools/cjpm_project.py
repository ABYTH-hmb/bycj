"""Build an independent CJPM package from the shared compiler sources."""
from pathlib import Path
import json
import shutil
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parents[1]
BUILD=ROOT/"build"
LOG=ROOT/"logs/optional"


def main():
    BUILD.mkdir(exist_ok=True)
    LOG.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(dir=BUILD) as directory:
        project=Path(directory)
        src=project/"src"
        src.mkdir()
        (project/"cjpm.toml").write_text(
            '[package]\nname = "sysyc"\nversion = "1.0.0"\ncjc-version = "1.0.5"\n'
            'output-type = "executable"\n[dependencies]\n')
        for path in sorted((ROOT/"src").glob("*.cj")):
            (src/path.name).write_text("package sysyc\n\n"+path.read_text())
        subprocess.run(["cjpm","build"],cwd=project,check=True)
        exe=project/"target/release/bin/main"
        if not exe.is_file():
            raise RuntimeError(f"CJPM 1.0.5 did not generate {exe}")
        checks=[]
        for name in ("price","row_score"):
            sample=ROOT/"testbench/testcases/student"/(name+".sy")
            for stage in ("tokens","ast","check","ir","asm","asm-opt"):
                expected=subprocess.check_output([str(ROOT/"sysyc"),stage,sample])
                actual=subprocess.check_output([str(exe),stage,sample])
                assert expected==actual and actual,(name,stage)
                checks.append(f"{name}: {stage}")
        shutil.copy2(exe,BUILD/"sysyc-cjpm.new")
        (BUILD/"sysyc-cjpm.new").replace(BUILD/"sysyc-cjpm")
    version=subprocess.check_output(["cjpm","-v"],text=True).strip()
    (LOG/"cjpm.json").write_text(json.dumps({"tool":version,"equal_outputs":checks},indent=2)+"\n")
    print(version, "PASS",len(checks),"outputs equal to direct cjc build")


if __name__=="__main__":
    main()

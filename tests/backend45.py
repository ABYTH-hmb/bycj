"""Run compiler-generated RV64 objects against a native reference and the spec."""
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
from verify import samples
from check_official_runtime import FILES, cached_source

BUILD=ROOT/"build"/"backend45"
LOG=ROOT/"logs"/"optional"/"backend"
ARCH=["-march=rv64gc","-mabi=lp64d"]
CC="riscv64-linux-gnu-gcc"
MODES=["asm","asm-prop","asm-fold","asm-dce","asm-color","asm-tac-opt","asm-opt"]


def invoke(args, **kwargs):
    result=subprocess.run(args,text=True,capture_output=True,timeout=50,**kwargs)
    if result.returncode:
        raise RuntimeError(f"{args}: {result.stderr}")
    return result.stdout


def performance(exe, work, stdin, expected):
    # Each single-step trace record executes one guest instruction. Count only
    # user functions emitted by our compiler, excluding libc and runtime I/O.
    nm=invoke(["riscv64-linux-gnu-nm","-S","--defined-only",exe])
    ranges=[]
    for line in nm.splitlines():
        match=re.fullmatch(r"([0-9a-f]+) ([0-9a-f]+) [Tt] (main|fn_\d+)",line)
        if match:
            start,size=(int(x,16) for x in match.groups()[:2])
            ranges.append((start,start+size))
    trace=work/"qemu.trace"
    result=subprocess.run(["qemu-riscv64","-singlestep","-d","exec,nochain","-D",trace,exe],
                          input=stdin,text=True,capture_output=True,timeout=30)
    assert (result.stdout,result.returncode)==expected
    count=0
    with trace.open() as rows:
        for line in rows:
            pc=re.search(r"\[[0-9a-f]+/([0-9a-f]+)/",line)
            if pc and any(a<=int(pc[1],16)<b for a,b in ranges):
                count+=1
    trace.unlink()
    assert count>0 and ranges
    return {"function_bytes":sum(b-a for a,b in ranges),"guest_instructions":count}


def test(case):
    name,source,stdin,stdout,exit_code,starter,runtime=case
    expected=(stdout,exit_code)
    work=BUILD/name
    log=LOG/name
    work.mkdir(parents=True,exist_ok=True)
    log.mkdir(parents=True,exist_ok=True)
    if isinstance(source,Path):
        program=source
    else:
        program=log/"input.sy"
        program.write_text(source+"\n")
    cfile,header=runtime
    native=work/"reference"
    # The 2022 organizer header declares timer arrays as tentative definitions.
    invoke(["cc","-include",header,"-std=c11","-O0","-fcommon","-fwrapv","-ffp-contract=off",
            "-x","c",program,cfile,"-lm","-o",native])
    ref=subprocess.run([native],input=stdin,text=True,capture_output=True,timeout=8)
    assert (ref.stdout,ref.returncode)==expected, (name,"reference",ref.stdout,ref.returncode)
    if starter:
        for stage in ("ir","ir-opt"):
            (log/(stage+".c")).write_text(invoke([ROOT/"sysyc",stage,program]))
    results={}
    for mode in MODES if starter else ("asm","asm-opt"):
        asm=log/(mode+".s")
        asm.write_text(invoke([ROOT/"sysyc",mode,program]))
        exe=work/mode
        obj=BUILD/(cfile.stem+".o")
        invoke([CC,*ARCH,"-static",asm,obj,"-lm","-o",exe])
        run=subprocess.run(["qemu-riscv64",exe],input=stdin,text=True,capture_output=True,timeout=15)
        if (run.stdout,run.returncode)!=expected:
            raise AssertionError((name,mode,expected,run.stdout,run.returncode,run.stderr))
        if name=="official-runtime":
            assert "Timer@0002-0005:" in run.stderr and "TOTAL:" in run.stderr
        stats={"stdout":run.stdout,"exit":run.returncode}
        if starter and mode in ("asm","asm-opt"):
            stats.update(performance(exe,work,stdin,expected))
        results[mode]=stats
    return {"case":name,"input":stdin,"reference":{"stdout":ref.stdout,"exit":ref.returncode},"modes":results}


def main():
    BUILD.mkdir(parents=True,exist_ok=True)
    LOG.mkdir(parents=True,exist_ok=True)
    simple=(ROOT/"course/sylib-mini.c",ROOT/"course/sylib.h")
    cache=ROOT/"build/official-runtime-2022"
    cache.mkdir(parents=True,exist_ok=True)
    for name,(blob,digest) in FILES.items():
        cached_source(cache,name,blob,digest)
    official=(cache/"sylib.c",cache/"sylib.h")
    for cfile,_ in (simple,official):
        invoke([CC,*ARCH,"-O0","-c",cfile,"-o",BUILD/(cfile.stem+".o")])
    cases=[]
    for spec in json.loads((ROOT/"tests/rv45.json").read_text()):
        cases.append((spec["id"],spec["src"],spec.get("in",""),spec.get("out",""),spec["exit"],
                      spec["id"] in [f"T{i}" for i in range(1,8)],simple))
    for suite,source,c in samples():
        cases.append((suite+"-"+source.stem,source,c["in"],c["out"],c["exit"],False,simple))
    for r in json.loads((ROOT/"logs/guide19.json").read_text()):
        ref=r["reference"]
        cases.append(("guide-"+r["case"],ROOT/"tests/guide19"/(r["case"]+".sy"),
                      "",ref["stdout"],ref["exit"],False,simple))
    cases.append(("official-runtime",ROOT/"tests/official_runtime.sy","7\n","n=7 tag=A f=1.500000\n",7,False,official))
    with ThreadPoolExecutor(max_workers=3) as pool:
        results=[]
        for row in pool.map(test,cases):
            results.append(row)
            print(f"PASS {row['case']}  stdout={row['reference']['stdout']!r}  exit={row['reference']['exit']}",flush=True)
    (LOG/"results.json").write_text(json.dumps(results,indent=2)+"\n")
    print(f"PASS {len(results)} programs, {sum(len(r['modes']) for r in results)} linked RV64 runs")


if __name__=="__main__":
    main()

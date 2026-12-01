"""Exercise JSON CFG conversion, error rejection and all three Graphviz views."""
import copy
import json
from pathlib import Path
import subprocess
import sys
import xml.etree.ElementTree as ET

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
from graphs import as_c, cfg_from_tac


def main():
    work=ROOT/"build/cfg-check"
    out=ROOT/"logs/optional/graphs"
    work.mkdir(parents=True,exist_ok=True)
    out.mkdir(parents=True,exist_ok=True)
    sample=ROOT/"testbench/testcases/student/price.sy"
    args=[sys.executable,str(ROOT/"tools/graphs.py")]
    source=subprocess.check_output([str(ROOT/"sysyc"),"ir",sample],text=True)
    cfg=cfg_from_tac(source)
    cfg_file=out/"price.cfg.json"
    cfg_file.write_text(json.dumps(cfg,indent=2)+"\n")
    subprocess.run([*args,"check",cfg_file],check=True)
    subprocess.run([*args,"draw",sample,"--out",out],check=True)
    for name in ("ast","ir","asm"):
        root=ET.parse(out/(name+".svg")).getroot()
        nodes=root.findall(".//{*}g[@class='node']")
        edges=root.findall(".//{*}g[@class='edge']")
        assert len(nodes)>1 and edges
        print(f"PASS Graphviz {name}: {len(nodes)} nodes, {len(edges)} edges")
    for name,stdin,want,status in (("price","5\n","15\n",15),("price","8\n","22\n",22),
                                  ("gates","","2\n",2),("row_score","","59\n",9),("digit_sum","3075\n","15\n",15)):
        path=sample.with_name(name+".sy")
        src=subprocess.check_output([str(ROOT/"sysyc"),"ir",path],text=True)
        cfile=work/(name+".c")
        cfile.write_text(as_c(cfg_from_tac(src)))
        exe=work/name
        subprocess.run(["cc","-std=c11","-Werror=implicit-function-declaration","-fwrapv","-ffp-contract=off",
                        cfile,ROOT/"course/sylib-mini.c","-lm","-o",exe],check=True)
        run=subprocess.run([exe],input=stdin,text=True,capture_output=True,timeout=8)
        assert (run.stdout,run.returncode)==(want,status)
        print(f"PASS TAC -> CFG -> C11 {name} input={stdin!r} stdout={want!r} exit={status}")
    for flaw in ("duplicate block","unknown target","embedded jump","undefined operand"):
        damaged=copy.deepcopy(cfg)
        blocks=damaged["functions"][0]["blocks"]
        if flaw=="duplicate block":
            blocks[1]["name"]=blocks[0]["name"]
        elif flaw=="unknown target":
            blocks[0]["end"]={"op":"jump","to":"absent"}
        elif flaw=="embedded jump":
            blocks[0]["code"].append("goto absent;")
        else:
            blocks[0]["code"].append("v_99999 = 1;")
        invalid=work/"invalid.json"
        invalid.write_text(json.dumps(damaged))
        result=subprocess.run([*args,"check",invalid],capture_output=True)
        assert result.returncode!=0 and b"PASS" not in result.stdout
        print("PASS rejected",flaw)


if __name__=="__main__":
    main()

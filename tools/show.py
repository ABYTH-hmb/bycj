"""Display the stored stage-by-stage evidence after make test."""
import sys
from verify import ROOT, LOG, read

stage = {"4.1":"reference","4.2":"tokens","4.3":"ast","4.4":"ir","4.5":"learn45",
         "4.5-opt":"backend"}.get(next(iter(sys.argv[1:]),""))
if not stage:
    sys.exit("usage: python3 tools/show.py 4.1|4.2|4.3|4.4|4.5|4.5-opt [1..7]")
if stage == "reference":
    for case in read(ROOT/"tests/student.json"):
        print((ROOT/"testbench/testcases/student"/(case["name"]+".sy")).read_text())
        print(case)
    for item in read(LOG/"results.json"):
        if item.get("suite") == "student":
            print(item["case"], "reference=", item["reference"], "ir_run=", item["ir_run"])
elif stage == "learn45":
    print((ROOT/"docs/learn45.md").read_text(), (LOG/"learn45.json").read_text())
elif stage == "backend":
    folder=LOG/"optional/backend"
    if not (folder/"results.json").exists():
        sys.exit("Run make optional first.")
    ids=[f"T{i}" for i in range(1,8)]
    if len(sys.argv)>2:
        choice=sys.argv[2].removeprefix("T")
        if "T"+choice not in ids:
            sys.exit("Choose a test from 1 to 7.")
        ids=["T"+choice]
    rows={r["case"]:r for r in read(folder/"results.json")}
    for key in ids:
        for title,file in [("SysY input","input.sy"),("baseline TAC","ir.c"),
                           ("optimized TAC","ir-opt.c"),("baseline RV64","asm.s"),
                           ("optimized RV64","asm-opt.s")]:
            print(f"=== 4.5 {key} / {title} ===")
            print((folder/key/file).read_text())
        print("reference",rows[key]["reference"])
        for mode,result in rows[key]["modes"].items():
            print(mode,result)
else:
    for i, source in enumerate(read(ROOT/"tests/stages.json")[stage], 1):
        if len(sys.argv)>2 and str(i)!=sys.argv[2]:
            continue
        print(f"=== {sys.argv[1]} T{i} ===\n{source}\n[{stage}]")
        print((LOG/f"T{i}.{stage}").read_text())

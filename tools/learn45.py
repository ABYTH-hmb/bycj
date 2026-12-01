"""Execute supplied before/after leaf functions with the same RV64 driver."""
import json
from pathlib import Path
from verify import DATA, ROOT, WORK, LOG, run, require


def main():
    WORK.mkdir(parents=True, exist_ok=True)
    LOG.mkdir(exist_ok=True)
    kit = DATA / "共同分析45"
    observations = []
    reference = WORK / "learn45-reference"
    require(run(["cc","-std=c11","-include",DATA/"sylib.h","-x","c",kit/"source.sy",
                 DATA/"sylib-mini.c","-o",reference]))
    driver = WORK / "rv-driver.c"
    driver.write_text('#include <stdio.h>\nint f(int);\nint main(void){int x;if(scanf("%d",&x)!=1)return 1;printf("%d\\n",f(x));return 0;}\n')
    variants = {"source": [reference]}
    for tag in ["before","after"]:
        exe = WORK / ("rv-"+tag)
        require(run(["riscv64-linux-gnu-gcc","-march=rv64gc","-mabi=lp64d","-static",driver,
                     kit/f"f-{tag}-rv64.s","-o",exe]))
        variants[tag] = ["qemu-riscv64",exe]
    for x in [-13,0,5,30]:
        row = {"input":x}
        for tag, cmd in variants.items():
            output = require(run(cmd,f"{x}\n"))
            if output != f"{x+12}\n":
                raise ValueError((x,tag,output))
            row[tag] = output.strip()
        observations.append(row)
        print(row)
    (LOG/"learn45.json").write_text(json.dumps(observations,indent=2))


if __name__ == "__main__":
    main()

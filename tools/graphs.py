"""Export the compiler's AST and real control-flow graphs, or check CFG IR."""
import argparse
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
IDENT = r"[A-Za-z_]\w*"
FUN = re.compile(r"^((?:void|float|int32_t)\s+(\w+)\(.*\))\s*\{\s*/\* SysY (\w+) \*/$")
BRANCH = re.compile(r"if \((.+)\) goto (\w+); else goto (\w+);")


def block(name):
    return {"name": name, "code": [], "end": {}}


def cfg_from_tac(text):
    cfg = {"format": "sysy-cfg/1", "declarations": [], "functions": []}
    func = None
    for raw in text.splitlines():
        line = raw.strip()
        if func is None:
            found = FUN.fullmatch(line)
            if not found:
                if line:
                    cfg["declarations"].append(raw)
                continue
            current = block("entry")
            func = {"name": found[2], "source": found[3], "signature": found[1], "blocks": [current]}
            cfg["functions"].append(func)
            continue
        if raw == "}":
            if not current["end"]:
                current["end"] = {"op": "falloff"}
            func = None
            continue
        if not line or line in ("{", "}"):
            continue
        label = re.fullmatch(r"(\w+):\s*;", line)
        if label or current["end"]:
            name = label[1] if label else f"after_{len(func['blocks'])}"
            if not current["end"]:
                current["end"] = {"op": "jump", "to": name}
            current = block(name)
            func["blocks"].append(current)
            if label:
                continue
        branch = BRANCH.fullmatch(line)
        jump = re.fullmatch(r"goto (\w+);", line)
        ret = re.fullmatch(r"return(?: (.+))?;", line)
        if branch:
            current["end"] = {"op": "branch", "cond": branch[1], "yes": branch[2], "no": branch[3]}
        elif jump:
            current["end"] = {"op": "jump", "to": jump[1]}
        elif ret:
            current["end"] = {"op": "return", "value": ret[1] or ""}
        else:
            current["code"].append(line)
    if func is not None:
        raise ValueError("unterminated TAC function")
    validate(cfg)
    return cfg


def targets(end):
    if end["op"] == "branch":
        return [("true", end["yes"]), ("false", end["no"])]
    if end["op"] == "jump":
        return [("", end["to"])]
    return []


def validate(cfg):
    if cfg.get("format") != "sysy-cfg/1" or not cfg.get("functions"):
        raise ValueError("expected sysy-cfg/1 functions")
    seen = set()
    for f in cfg["functions"]:
        name = f["name"]
        if name in seen or not re.fullmatch(IDENT, name) or not re.fullmatch(
                rf"(?:int32_t|void|float) {name}\([^{{}};\n]*\)", f["signature"]):
            raise ValueError(f"invalid or duplicate function {name}")
        seen.add(name)
        blocks = f["blocks"]
        labels = {b["name"] for b in blocks}
        if not blocks or blocks[0]["name"] != "entry" or len(labels) != len(blocks):
            raise ValueError(f"{name}: missing entry or duplicate block")
        for i,b in enumerate(blocks):
            if not re.fullmatch(IDENT, b["name"]):
                raise ValueError(f"invalid block name {b['name']}")
            end = b["end"]
            op = end["op"]
            if op not in ("jump", "branch", "return", "falloff"):
                raise ValueError(f"{name}: invalid terminator {op}")
            if op == "falloff" and i != len(blocks)-1:
                raise ValueError(f"{name}: falloff before last block")
            if op == "branch" and not end["cond"].strip():
                raise ValueError(f"{name}: empty condition")
            for _, dest in targets(end):
                if dest not in labels:
                    raise ValueError(f"{name}: missing target {dest}")
            for line in b["code"]:
                if not isinstance(line,str) or not line.endswith(";") or re.match(r"(goto|return|if)\b", line):
                    raise ValueError(f"{name}: expected TAC instruction: {line}")


def as_c(cfg):
    validate(cfg)
    out = list(cfg["declarations"])
    for f in cfg["functions"]:
        out.append(f["signature"] + " {")
        for b in f["blocks"]:
            out.append(f"cfg_{b['name']}: ;")
            out.extend(b["code"])
            end = b["end"]
            if end["op"] == "jump":
                out.append(f"goto cfg_{end['to']};")
            elif end["op"] == "branch":
                out.append(f"if ({end['cond']}) goto cfg_{end['yes']}; else goto cfg_{end['no']};")
            elif end["op"] == "return":
                out.append(("return " + end["value"]).rstrip() + ";")
        out.append("}")
    return "\n".join(out) + "\n"


def dot_start(name):
    return [f'digraph {name} {{', 'graph [rankdir=TB];',
            'node [shape=box, fontname="DejaVu Sans Mono", fontsize=10];']


def ast_dot(text):
    out = dot_start("AST")
    parents = []
    for n, raw in enumerate(text.splitlines()):
        stripped = raw.lstrip(" ")
        depth, rem = divmod(len(raw)-len(stripped), 2)
        if rem or depth > len(parents):
            raise ValueError("invalid tree indentation")
        parents[depth:] = []
        out.append(f"n{n} [label={json.dumps(stripped,ensure_ascii=False)}];")
        if parents:
            out.append(f"n{parents[-1]} -> n{n};")
        parents.append(n)
    return "\n".join(out+["}"])


def graph_dot(name, functions):
    out = dot_start(name)
    for i,(fname, blocks) in enumerate(functions):
        ids = {b[0]: f"f{i}b{j}" for j,b in enumerate(blocks)}
        out.extend([f"subgraph cluster_{i} {{", f"label={json.dumps(fname)};"])
        for label, code, edges in blocks:
            caption = "\n".join([label]+code)
            out.append(f"{ids[label]} [label={json.dumps(caption,ensure_ascii=False)}];")
            for why, target in edges:
                out.append(f"{ids[label]} -> {ids[target]} [label={json.dumps(why)}];")
        out.append("}")
    return "\n".join(out+["}"])


def ir_graph(cfg):
    functions = []
    for f in cfg["functions"]:
        blocks = []
        for b in f["blocks"]:
            e=b["end"]
            last = e.get("cond", e.get("value", ""))
            blocks.append((b["name"], b["code"]+[e["op"]+" "+last], targets(e)))
        functions.append((f["source"], blocks))
    return graph_dot("IR", functions)


def assembly_graph(assembly):
    funcs = []
    conditional = {"beq","bne","blt","bge","bltu","bgeu","beqz","bnez","bltz","bgez","bgtz","blez","bgt","ble","bgtu","bleu"}
    name = None
    for raw in assembly.splitlines():
        line = raw.partition("#")[0].strip()
        start = re.fullmatch(r"\.type\s+([\w.$]+)\s*,\s*[@%]function", line)
        if start:
            name = start[1]
            ins, labels = [], {}
        elif name and re.match(r"\.size\b", line):
            leaders = {0, *labels.values()}
            for j,(op, _, _) in enumerate(ins):
                if op in conditional | {"j","ret","jr","tail"} and j+1<len(ins):
                    leaders.add(j+1)
            offsets=sorted(k for k in leaders if k<len(ins))
            blocks=[]
            for j, begin in enumerate(offsets):
                stop=offsets[j+1] if j+1<len(offsets) else len(ins)
                op, arg, _=ins[stop-1]
                edges=[]
                if op in conditional | {"j"}:
                    target=arg.split(",")[-1].strip()
                    if target not in labels:
                        raise ValueError(f"{name}: unresolved branch {target}")
                    edges.append(("taken" if op!="j" else "", str(labels[target])))
                if op not in {"j","ret","jr","tail"} and stop<len(ins):
                    edges.append(("next",str(stop)))
                shown=[k+":" for k,v in labels.items() if v==begin]+[x[2] for x in ins[begin:stop]]
                blocks.append((str(begin),shown,edges))
            funcs.append((name,blocks))
            name=None
        elif name and line.endswith(":"):
            labels[line[:-1]]=len(ins)
        elif name and line and not line.startswith("."):
            words=line.split(None,1)
            ins.append((words[0],words[1] if len(words)>1 else "",line))
    if not funcs:
        raise ValueError("assembly has no annotated functions")
    return graph_dot("RV64",funcs)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=["draw","export","check","lower"])
    parser.add_argument("input", type=Path)
    parser.add_argument("--out", type=Path, default=ROOT/"build"/"graphs")
    args=parser.parse_args()
    if args.mode in ("check","lower"):
        lowered=as_c(json.loads(args.input.read_text()))
        subprocess.run(["cc","-x","c","-std=c11","-pedantic-errors","-Werror=implicit-function-declaration",
                        "-fsyntax-only","-"],input=lowered,text=True,check=True)
        print(lowered if args.mode=="lower" else "CFG labels, terminators and C11 types: PASS",end="\n")
        return
    def phase(mode):
        return subprocess.check_output([str(ROOT/"sysyc"),mode,str(args.input)],text=True)
    cfg=cfg_from_tac(phase("ir"))
    if args.mode=="export":
        print(json.dumps(cfg,ensure_ascii=False,indent=2))
        return
    args.out.mkdir(parents=True,exist_ok=True)
    for name, graph in (("ast",ast_dot(phase("ast"))),("ir",ir_graph(cfg)),("asm",assembly_graph(phase("asm")))):
        dot=args.out/(name+".dot")
        dot.write_text(graph,encoding="utf-8")
        svg=dot.with_suffix(".svg")
        subprocess.run(["dot","-Tsvg",str(dot),"-o",str(svg)],check=True)
        print(svg)


if __name__=="__main__":
    main()

"""Report sections for the independently selectable compiler extensions."""
import json
import re


def read(root, path):
    return (root / path).read_text(encoding="utf-8").rstrip()


def record(root, name):
    return read(root, "logs/optional/" + name)


def data(root, name):
    return json.loads(record(root, name))


def tensor_cases(root, names):
    records = {r["case"]:r for r in json.loads(read(root,"logs/tensor.json"))}
    lines = []
    for name in names:
        row = records[name]
        if "diagnostic" in row:
            lines.append(name + "\n  " + row["diagnostic"])
        else:
            lines.append(name + "\n  " + " / ".join(row["modes"]) +
                         f"  stdout={row['stdout']!r}  exit={row['exit']}")
    return "\n".join(lines)


def h(value):
    return "h", value


def p(value):
    return "p", value


def code(value):
    return "code", value


def table(rows):
    return code("\n".join("\t".join(str(cell) for cell in row) for row in rows))


def method(root, path, name):
    lines = read(root, path).splitlines()
    for i, line in enumerate(lines):
        start = re.match(r"^( *)func " + re.escape(name) + r"\(", line)
        if start:
            if line.rstrip().endswith("}"):
                return line.strip()
            end = lines.index(start[1] + "}", i + 1)
            return "\n".join(x[len(start[1]):] for x in lines[i:end+1])
    raise ValueError(f"{path}: missing {name}")


def py_function(root, path, name):
    text = read(root,path)
    start = text.index("def " + name + "(")
    return text[start:].split("\ndef ",1)[0].rstrip()


def log_case(text, name):
    lines = text.splitlines()
    i = next(i for i, line in enumerate(lines) if line.startswith("PASS " + name + " ["))
    j = i + 1
    while j < len(lines) and lines[j].startswith("  "):
        j += 1
    return "\n".join(lines[i:j])


def add_spec(root, sections):
    _, req, design, tests, src = sections
    cjpm = data(root,"cjpm.json")
    design.extend([
        h("选做扩展的语言边界与接口"),
        p("基础入口仍按 SysY2022 解释 .sy 文件。C0 标量子集和张量扩展各有独立入口。不同源语言先验证本语言的规则，再把通过检查的结构交给共享中间表示和 RV64 后端。"),
        table([
            ("入口", "采用的语言规则", "验证方式"),
            ("SysY2022", "int、float、数组、声明与控制流采用课程 2022 规范。", "原有四阶段及 QEMU 回归。"),
            ("C0 标量子集", "int 和 bool 静态区分，if 和循环要求布尔条件，支持 for。", "正例和拒绝例分别检查，合法程序再对照执行。"),
            ("SysY2026 张量子集", "局部一维、二维可变张量；静态正维长，int 或 float 元素。", "核对逐元素与广播运算、矩阵乘法及非法形状。"),
        ]),
        p("C0 的版本依据为 Carnegie Mellon University《C0 Language Reference》，2025-02-18、compiler revision 707。实验只实现报告列出的标量、函数与控制语句。参考文档：https://www.cs.cmu.edu/~c0/docs/c0-reference.pdf"),
        p("2026 年编译系统实现赛道技术方案第 23 条将向量类型列入当年语言范围。张量声明和 @ 的具体文法对照课程镜像，并用组委会 RISC-V 决赛公开程序及期望结果检验。全局张量、张量形参和张量返回在本实现范围之外。docs/tensor.md 记录组委会技术方案、课程镜像及原始用例的链接。"),
    ])
    req.append(p("提高部分另记录仓颉工具链构建、扩展源语言的规则边界及其正反例。AI 辅助范围包括新增的仓颉前端、后端、优化与测试程序，以及根据现场运行记录整理报告。"))
    tests.extend([
        h("选做　仓颉工具链适配"),
        p(f"使用 {cjpm['tool']} 构建同一组仓颉源文件。以 price 和 row_score 为输入，将两种构建方式产出的 Token、AST、语义信息、IR、基线与优化后汇编逐项比较，{len(cjpm['equal_outputs'])} 份输出一致。"),
        h("选做语言的独立验证"),
        p("C0 样例 sum_even.c0 以递归函数判断奇偶，在 for 循环里累计 0、2、4、6，得到 12。命令 c0-ast 可查看降低后的树，c0-ir、c0-asm 和 c0-asm-opt 可用同一份输入验证中间代码与优化前后的目标程序。"),
        code(read(root,"tests/c0/sum_even.c0")),
        code(record(root,"c0.txt").splitlines()[-1]),
        code(tensor_cases(root,("matrix with scalar evaluated once","incompatible matmul"))),
    ])
    src.append(p("C0 和张量扩展的规则与关键实现分别在词法、语法和中间代码报告中说明。这里保留五个 SysY2022 自编样例，便于按 4.1 的初始预期复核。"))
    return sections


def add_front(root, sections, lexer):
    _, req, design, tests, source = sections
    diagnostics = record(root,"diagnostics.txt")
    req.append(p("提高部分加入多错误诊断。普通编译入口在首个错误处返回；diagnose 入口继续取词和解析，把发现的各处错误按源码顺序写入标准错误。"))
    if lexer:
        design.extend([
            h("选做　词法恢复与 C0 扫描"),
            p("frontRead 在恢复模式中捕获扫描器报出的异常并保存消息，然后继续调用 token。扫描器出错时消费相应字符或耗尽出错词素，下一次读取可以向前推进。C0Scanner 复用字符游标和定位，自行处理 C0 的布尔关键字、复合赋值、递增及可嵌套块注释。"),
            p("张量入口用 TensorMark 记录 tensor 声明与 @ 的原始位置。带标记的 @ 以乘法同级的占位记号送入共享语法分析器，专门的降低阶段再依据记录区分矩阵乘法和普通乘法。"),
        ])
        tests.extend([
            h("选做　同一文件的多个词法错误"),
            p("第一个补测把两个畸形数值放进同一函数，分别诊断无效的数字拼写。第二个补测在格式串中放入非法转义，后面再放一个非法源字符；后一个错误仍可报告。"),
            code(log_case(diagnostics,"numeric-boundaries")), code(log_case(diagnostics,"escape-and-unicode")),
        ])
        source.extend([
            h("选做　恢复取词与 C0 词法规则"),
            code(method(root,"src/diag_recover.cj","frontRead")),
            code(read(root,"src/c0_scanner.cj")),
            h("选做　扩展词素位置标记（src/tensor.cj）"),
            code(method(root,"src/tensor.cj","normalize")),
        ])
    else:
        design.extend([
            h("选做　语法恢复和替代语言前端"),
            p("parseFront 在恢复模式中遇到语法错误后，跳过记号直至分号、右花括号或文件尾。rewindToBlock 同步退回状态栈和值栈，找到能继续接收块语句或声明的位置。到文件尾即可终止。C0Parser 则按 C0 子集语法构树，先检查 bool/int 约束，再把 for 展开为初始化、while 条件、循环体和步进。"),
            p("在张量入口中，@ 与乘法采用同一优先级并左结合。位置标记把共享解析器生成的乘法节点识别为矩阵乘积。将 tensor-ast 用于 tests/tensor/matrix.sy，可以看到降低后构成乘积与复制的循环、寻址及标量运算。"),
        ])
        tests.extend([
            h("选做　词法与语法错误交错输入"),
            code("int main() {\n  @; int x = ;\n  int y = ;  中;\n  return 0;\n}"),
            code(log_case(diagnostics,"mixed-four-errors")),
            p("第 2 行和第 3 行各有两个错误。@ 被扫描器拒绝，然后 int x = 后的分号触发一次语法恢复。下一声明仍缺少初值，紧随其后的非法字符也会报告。相同文件交给严格 ast 入口时在第一处错误退出。"),
            code(log_case(diagnostics,"strict-first-error")),
            h("选做　AST 图与替代前端回归"),
            code("python3 tools/graphs.py draw testbench/testcases/student/price.sy --out build/graphs\n./sysyc c0-ast tests/c0/sum_even.c0"),
            code("\n".join(x for x in record(root,"cfg.txt").splitlines() if "Graphviz ast" in x)),
            p("ast.svg 的一个顶点对应一项树节点，边按原有子节点顺序连接。以 price 的 if 为例，比较条件和两条赋值语句属于同一 if，两个分支在树图中各占一个子树。"),
            code(record(root,"c0.txt").splitlines()[-1]),
            code("\n".join(line for line in record(root,"c0.txt").splitlines() if line.startswith("PASS sum_even "))),
        ])
        source.extend([
            h("选做　同步恢复与 C0 构树"),
            code(method(root,"src/diag_recover.cj","rewindToBlock")),
            code(method(root,"src/diag_recover.cj","diagnostics")),
            code(read(root,"src/c0.cj")),
            h("选做　AST 转换为 Graphviz 图（tools/graphs.py）"),
            code(py_function(root,"tools/graphs.py","ast_dot")),
        ])
    req.append(p("AI 辅助了扫描与解析代码、恢复逻辑和针对性测试的编写。列出的诊断与图结构统计取自 101 虚拟机的实际输出。"))
    return sections


def selected(text, expressions):
    """Take each displayed result verbatim from a saved IR or assembly file."""
    lines = [l.strip() for l in text.splitlines()]
    result = []
    for expr in expressions:
        line = next((l for l in lines if re.search(expr, l)), None)
        if line is None:
            raise ValueError(f"missing evidence {expr!r}")
        result.append(line)
    return "\n".join(result)


EXAMPLES = [
    ("常量传播与折叠", [r"= \*\(&v_14\);",r"= \(ir_t1\) \+ \(5\);"], [r"^return 8;"], [r"^li a0, 8$"],
     "先把同一基本块中对 a 的读取替换成 3，随后把 3+5 折叠为 8。生成的返回指令直接把 8 装入 a0。"),
    ("同一变量的两次读取", [r"ir_t1 = \*",r"ir_t2 = \*",r"ir_t3 = .* \+ "], [r"^return 2;"], [r"^li a0, 2$"],
     "x 的两次读取都能追溯到同一定义 1。传播以后折叠 1+1，返回常量 2。"),
    ("不可达分支", [r"^if \(0 != 0\)",r"\*\(&v_14\) = 1;"], [r"^goto ir_else",r"\*\(&v_14\) = 2;"], [r"^j \.Lir_else",r"^li t0, 2$"],
     "条件恒假，控制流只连接 else。该路径把 a 写成 2，原来写入 1 的块不可达，遍历删除该块后仍可到达汇合点。"),
    ("递归调用和栈帧", [r"ir_t8 = fn_13\(",r"ir_t9 = .* \* "], [r"ir_t8 = fn_13\("],
     [r"^sd ra,",r"^call fn_13$",r"^mulw ",r"^ld ra,",r"^ret$"],
     "main 调用 fact(5)，各层保存返回地址后用 a0 传递 n−1。到 1 的返回路径停止递归，回程执行 mulw。标准输出和退出状态均需验证。"),
    ("整型数组与 while", [r"^ir_while\d+: ;$",r"int32_t \* ir_t\d+ = v_14 \+",r"^\*ir_t\d+ = ir_t"],
     [r"^goto ir_while"], [r"^slli .*?, 2$",r"^j \.Lir_while"],
     "写第 i 个元素前，以 slli 左移两位把元素下标换成字节偏移。循环回边重新检查 i<10，最终读取 a[9]。"),
    ("单精度和向零转换", [r"= \(float\)2;",r" = \(ir_t1\) \* ",r"= \(int32_t\)ir_t"],
     [r"= \(int32_t\)ir_t"], [r"^fcvt.s.w ",r"^fmul.s ",r"^fcvt.w.s .*rtz$"],
     "整数 2 转为单精度后与 3.0 作单精度乘法。返回时用 rtz 向零取整。整数折叠器保留浮点运算。"),
    ("最小可执行程序", [r"^return 42;$"], [r"^return 42;$"], [r"^li a0, 42$",r"^j \.Lrv_return",r"^ret$"],
     "函数直接把 42 放入 a0，跳到统一尾声恢复栈帧，再交回调用方。该程序没有标准输出，验收值来自进程退出状态。"),
]


def add_backend_examples(root, tests):
    spec = json.loads(read(root,"tests/rv45.json"))
    runs = data(root,"backend/results.json")
    examples = {row["id"]:row for row in spec}
    records = {row["case"]:row for row in runs}
    stats = [("用例", "基线／优化函数字节", "基线／优化执行指令", "标准输出／退出码")]
    tests.extend([h("8．任务 4.5 选做　指南七组起步验证"),
                  p("以下分别摘录基线 IR、优化后 IR 和优化后目标汇编。每组分别切换七种模式，使用同一运行库交叉链接，在 QEMU 中执行，再与本机参考运行逐项比较。")])
    for i, (title, baseline, opt, asm, meaning) in enumerate(EXAMPLES, 1):
        key = f"T{i}"
        prefix = f"backend/{key}/"
        r = records[key]
        a, b = r["modes"]["asm"], r["modes"]["asm-opt"]
        assert a["stdout"] == b["stdout"] == r["reference"]["stdout"]
        assert a["exit"] == b["exit"] == r["reference"]["exit"]
        tests.extend([h(key + "　" + title), code(examples[key]["src"]),
                      code("基线 IR 摘录\n" + selected(record(root,prefix+"ir.c"),baseline) +
                           "\n优化 IR 摘录\n" + selected(record(root,prefix+"ir-opt.c"),opt) +
                           "\n目标汇编摘录\n" + selected(record(root,prefix+"asm-opt.s"),asm)),
                      p(meaning), code(f"reference / asm / asm-opt: stdout={a['stdout']!r}  exit={a['exit']}")])
        stats.append((key, f"{a['function_bytes']}／{b['function_bytes']}",
                      f"{a['guest_instructions']}／{b['guest_instructions']}", f"{a['stdout']!r}／{a['exit']}"))
    t1, t4, t5 = (records[key]["modes"] for key in ("T1","T4","T5"))
    tests.extend([h("目标代码规模与动态执行量"),table(stats),
                  p("函数字节来自链接后 main 与源程序各函数的符号范围。QEMU 按目标指令单步跟踪，仅统计程序计数器落在上述范围内的记录，排除运行库和启动代码。表中两列分别衡量代码体积和这组输入的动态指令数，不能换算为真实硬件耗时。"),
                  p(f"T1 的常量可直接装入返回寄存器，动态指令由 {t1['asm']['guest_instructions']} 减至 {t1['asm-opt']['guest_instructions']}。对递归 T4 和循环 T5，全优化后的动态计数分别为 {t4['asm-opt']['guest_instructions']} 和 {t5['asm-opt']['guest_instructions']}，高于原来的 {t4['asm']['guest_instructions']} 和 {t5['asm']['guest_instructions']}。在这些输入上，额外的寄存器保存、恢复及复制抵消了减少访存带来的指令节省。"),
                  p(f"完整回归共有 {len(runs)} 个程序，合计 {sum(len(x['modes']) for x in runs)} 组交叉链接与模拟运行。额外覆盖大栈帧、超出参数寄存器的调用、混合浮点参数、全局副作用、负零及官方运行库接口。")])


def add_ir(root, sections):
    _, req, design, tests, source = sections
    req.extend([h("4．选做　后端、优化与其他扩展"),
                p("自行从带类型三地址代码生成 RV64GC/Linux/LP64D 汇编，建立未优化基线。分别实现常量传播、整数常量折叠、不可达代码删除和图着色寄存器分配。在同一输入上比较各版本的输出、退出状态和运行量，并保存源程序、汇编及日志。")])
    design.extend([
        h("4．局部未初始化检查与控制流图表示"),
        p("lint 在语义绑定完成后按符号编号跟踪局部量。合并两条可到达路径时，变量必须在两边都确定初始化；若一条路径已返回，仅从另一条继续。用常量下标区分数组元素，循环考虑零次执行与各个 break 出口。"),
        p("扩展 IR sysy-cfg/1 以 JSON 保存声明、函数和基本块。块含名字、顺序指令和一个终结操作。标签开启新块，顺序穿越块边界生成 jump，条件跳转转换为带真、假目标的 branch。validate 检查重复块、非法终结操作和不存在的目标；lower 把同一结构转回 C11，用编译器复核名字与类型。AST 绘制树边，IR 与汇编分别从各自的分支目标和顺序后继产生块边。"),
        p("张量降低时先检查 M×N 与 N×P 的内维能否匹配，再为 M×P 结果生成两个输出下标循环和一个累乘加循环。先把完整结果写入临时张量，再复制回目标，因而 a=a@a 保留赋值前两侧的内容。广播的标量先求值一次，带副作用的函数调用不会因元素个数增加而重复。"),
        h("5．目标指令选择、调用约定和栈帧"),
        p("rvAssembly 读取 IRWriter 的序列化结果，识别全局数据、函数及指令。RVFunction 收集形参、局部对象和临时量，按宽度对齐栈槽。函数入口分配 16 字节对齐栈帧并保存 ra、s0，函数退出时恢复。32 位整数使用 lw、sw 和带 w 的算术指令，地址按 64 位计算，浮点使用 flw、fsw 和单精度运算。浮点常量保留精确的 32 位表示。"),
        p("调用按 LP64D 分配整数和浮点实参寄存器，超过可用寄存器的实参按 ABI 传递。RVFunction.invoke 发出参数复制、call 和返回值取回。编译器自行选择指令；交叉 GCC 用于汇编与链接，QEMU 负责执行。"),
        h("6．三个 TAC 优化与图着色"),
        p("传播只跟踪同一基本块中可证的 i32 常值，遇到标签、跳转、调用或未知指针写入时保守丢弃已有信息。若 a 在调用后被改变，继续沿用旧值会出错。折叠在 32 位语义下计算纯整数常量表达式。除数为零、最小负数除以 −1 时保留原操作；浮点数不套用整数恒等式。"),
        p("死分支把常量条件改成一个确定目标，从函数入口沿控制流找出可达指令。不可达分支中的调用可以随块删除，可达路径上的 I/O、内存写入和有副作用的调用必须保留。另去除没有使用者且只赋常量的临时量。每项均有独立命令入口。"),
        p("对后端标注的局部 i32 临时量，逐指令反向迭代 OUT[n]=各后继 IN 的并集，IN[n]=USE[n]∪(OUT[n]−DEF[n])。定义点与当时仍存活的其他值连冲突边。简化时先移除度数小于 3 的点，否则选取潜在溢出点。逆序回填 s1、s2、s3，三色均冲突时继续使用原栈槽。函数仅保存及恢复实际使用的被调用者保存寄存器。"),
    ])
    diagnostics = record(root,"diagnostics.txt")
    tests.extend([h("7．选做　未初始化读与 CFG 验证"),
                  code(log_case(diagnostics,"unknown-branch") + "\n" + log_case(diagnostics,"both-branches")),
                  p("只在 if 的真分支赋值时，假分支仍可到达 return，因而检查器报告读取未初始化的 x。两个分支均赋值时，交集保留 x，检查通过。"),
                  code("\n".join(line for line in record(root,"cfg.txt").splitlines()
                                 if line.startswith(("PASS ", "CFG ")))),
                  p("price 两条分支及含短路、数组、递归的样例经 TAC→CFG→C11 后逐一核对可观察行为。负例分别破坏块名唯一性、跳转目标、块内指令或操作数定义，检查命令输出失败状态。")])
    add_backend_examples(root,tests)
    trace = record(root,"regalloc/pressure.trace")
    colors = [s.strip() for s in trace.splitlines() if " -> spill(stack)" in s]
    color_evidence = "\n".join(colors[:3])
    results = data(root,"regalloc/results.json")
    pressure = [x for x in results if x["input"] == 7]
    tensor = json.loads(read(root,"logs/tensor.json"))
    tensor_positive = [r for r in tensor if "modes" in r]
    tensor_official = [r for r in tensor_positive if r["case"].startswith("test")]
    static_accesses = []
    for mode in ("asm","asm-color","asm-opt"):
        assembly = record(root,"regalloc/"+mode+".s")
        loads = len(re.findall(r"^\s*lw\s+[^\n]+# vload ", assembly, re.M))
        stores = len(re.findall(r"^\s*sw\s+[^\n]+# vstore ", assembly, re.M))
        static_accesses.append((mode,loads,stores))
    tests.extend([
        h("9．寄存器压力、调用与独立开关"),
        p("压力用例在循环中计算六个带计数副作用的调用，并把六个返回值传给 sum6。先前得到的实参必须跨后续调用保留。寄存器不足的临时量仍从栈槽存取。下列冲突邻居和溢出位置取自 reg-trace。"),
        code(color_evidence), code("\n".join(f"{r['mode']} input=7 stdout={r['stdout']!r} exit={r['exit']}" for r in pressure)),
        table([("模式","标记临时量的 lw 数","标记临时量的 sw 数"),*static_accesses]),
        p(f"上表统计汇编文本中仍带 vload/vstore 注释的整型临时量栈访问。这些静态数值只涉及分配器候选。压力测试比较 {len(results)} 次实际执行，分配日志中有 {len(colors)} 个临时量溢出。输入 7 时总值为 1029，副作用计数为 42；进程退出码取 1029 的低八位，得到 5。ABI 还通过外部调用者独立核对。"),
        code(record(root,"abi.txt")),
        h("10．张量语义、别名与形状验证"),
        code(read(root,"tests/tensor/matrix.sy")),
        p("A 为 2×3，B 为 3×2。首行首列为 1×7+2×9+3×11=58，广播一次 bias() 的返回值后得到 59。返回 read_count 验证 bias() 只被调用一次。"),
        code(tensor_cases(root,("matrix with scalar evaluated once","matrix assignment aliases input",
                                "incompatible matmul","scalar element type mismatch"))),
        p(f"logs/tensor.json 中的 {len(tensor_positive)} 个正例共完成 {sum(len(row['modes']) for row in tensor_positive)} 次生成、链接和执行，覆盖本机 C11、原始 RV64 和优化后 RV64。另核对 {len(tensor)-len(tensor_positive)} 项拒绝和默认入口隔离记录。"),
        h("选做复现命令"),
        code("make optional\n./sysyc ir-opt logs/optional/backend/T1/input.sy\n./sysyc asm-opt logs/optional/backend/T5/input.sy\n./sysyc reg-trace logs/optional/regalloc/pressure.sy\npython3 tools/graphs.py check logs/optional/graphs/price.cfg.json"),
        p("完整的目标汇编按用例和模式保存在 logs/optional/backend。所有优化开关均由仓颉源码实现。AI 参与了选择指令、实现优化与数据流检查、编写测试和整理报告，文中的测量值来自虚拟机实际执行。"),
    ])
    if tensor_official:
        tests.extend([h("组委会决赛公开张量用例（已实现的局部子集）"),
                      table([("公开用例","路径数","输出字节数","退出码"),
                             *((r["case"],len(r["modes"]),len(r["stdout"].encode()),r["exit"]) for r in tensor_official)]),
                      p("测试驱动校验官方压缩包 SHA-256 后，按条目读取源文件及其 .out。每条 .out 的最后一行给出退出码，其余内容逐字符比较标准输出。采用张量函数签名的 test10 超出局部张量子集。")])
    for name, path in [
        ("确定初始化数据流", "src/diag_uninit.cj"),
        ("RV64 数据布局、程序组织和参数分类", "src/rv_backend.cj"),
        ("RV64 指令选择与函数栈帧", "src/rv_backend_instructions.cj"),
        ("常量传播、折叠与不可达代码删除", "src/rv_opt.cj"),
        ("活跃性、冲突图与着色", "src/rv_reg.cj"),
        ("张量形状与静态检查", "src/tensor.cj"),
        ("张量逐元素和矩阵乘积降低", "src/tensor_lower.cj"),
    ]:
        source.extend([h(name + "（" + path + "）"), code(read(root,path))])
    source.extend([h("CFG 表示、结构校验与 C11 转换（tools/graphs.py）"),
                   code("\n\n".join(py_function(root,"tools/graphs.py",n) for n in ("cfg_from_tac","validate","as_c")))])
    return sections

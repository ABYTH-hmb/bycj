"""报告 4.4 正文。运行记录和源码均由调用方指定的项目目录提供。"""

import json
from content_optional import add_ir


def sections(R):
    def read(path):
        return (R / path).read_text(encoding="utf-8").rstrip()

    def rows(path):
        return json.loads(read(path))

    def excerpt(output, first, last):
        lines = output.splitlines()
        begin = next(i for i, line in enumerate(lines) if first in line)
        end = next(i for i in range(begin, len(lines)) if last in lines[i])
        return "\n".join(lines[begin:end + 1]).strip("\n")

    purpose = [
        ("p", "根据抽象语法树确定每个名字所指的声明、每个表达式的类型以及各条语句是否合法。用符号编号解释同名变量的遮蔽，用错误类别和源位置说明编译失败的原因。"),
        ("p", "把通过检查的 SysY2022 程序翻译成带类型的三地址中间代码（IR）。通过函数调用、数组读写和短路求值，核对生成的指令能否保持源程序的行为。"),
    ]
    requirements = [
        ("h", "1．建立符号与类型信息，执行静态检查"),
        ("p", "接收任务 4.3 导出的语法树，处理全局、形参和块作用域。检查 int、float、const、多维数组、函数签名、赋值、返回和循环跳转等约束。合法程序可导出符号与引用，非法程序按课程附录的 13 类给出诊断。"),
        ("h", "2．生成中间代码并验证"),
        ("p", "给出类型、数值、地址、标签、函数调用和内存读写的表示。依次检查指南表 11 的 T1～T7，并用带副作用的短路条件、多维数组传参以及混合程序验证单个样例难以区分的执行路径。"),
        ("h", "3．完成任务 4.5 共同分析"),
        ("p", "根据配套的 SysY 源程序、优化前后三地址代码和 RV64 汇编，跟踪一次调用的参数、局部量和返回值，说明优化的适用条件并给出反例。该部分随本报告提交。"),
    ]
    design = [
        ("h", "1．从语法树到符号和类型"),
        ("p", "主程序先调用 parseSource 得到语法树，再调用 checkProgram 建立语义信息 SemInfo。declare 给每个声明分配编号，并将名字放入当前作用域。lookup 从内向外查找，首次命中的声明就是这次引用所绑定的对象。functionDecl 先登记函数名、返回类型和形参，再检查函数体，因此函数可以调用自身。"),
        ("p", "expressionType 计算表达式的基本类型和剩余维数。例如 grid 是 float[][3]，grid[row] 是一行的地址，grid[row][1] 才是一个 float 值。每用一个下标，先验证下标为整型，再消去一维。callType 对照函数签名检查实参个数、基本类型、维数及后续维长。"),
        ("p", "evaluate 求常量表达式，initObject 按维长分配初始化槽号。以两行三列的数组 {{2},{4,5.5}} 为例，显式初值依次写入槽 0、3、4，槽 1、2、5 取零。全局未初始化对象按零初始化，局部未初始化对象只分配存储。stmt 检查赋值目标、const 写入、return 与函数签名以及 break、continue 所处的循环层次。"),
        ("h", "2．从语义信息到三地址指令"),
        ("p", "emitIR 遍历已检查的树，从 SemInfo 中取得绑定和类型。IR 以 C11 文本保存，int32_t 和 float 分别表示 32 位整数和单精度浮点数，v_编号代表声明的对象，ir_t编号代表中间计算结果。expr 把运算逐步拆到临时量，convert 在混合算术、赋值和返回需要时发出显式转换。"),
        ("p", "address 用后续各维长度的乘积作步长。对于 float a[2][3]，a[i][j] 的元素偏移是 i×3+j，地址是首元素指针加上该偏移。下标齐全的右值再做一次读取，赋值通过该地址写入。传递 a[i] 时保留行首地址。callExpr 按源码顺序计算实参，数组传地址，标量传值，有返回值的调用写入临时量。"),
        ("p", "branch 接收真、假两个目标标签。处理 A && B 时，A 为真才跳到 B，A 为假直接到假出口。处理 A || B 时，A 为真直接到真出口，A 为假才计算 B。处理 while 时，stmt 为本层循环保存条件入口和出口，分别供 continue 和 break 使用。生成内层循环后恢复外层标签。"),
        ("h", "3．检查方法和工具分工"),
        ("p", "仓颉程序完成绑定、类型检查、初始化展开、跳转和 IR 生成。IR 的独立核验路径由 cc 按 C11 检查类型与指针，链接运行库后比较标准输出与进程退出状态。任务 4.5 另外从同一 IR 自行完成 RV64 栈布局、指令选择、自主优化与寄存器分配，再交叉链接并执行。"),
    ]
    tests = [
        ("h", "1．符号与作用域"),
        ("p", "在虚拟机的 forth 目录执行下列命令。check 输出声明和引用位置，ir 输出中间指令，verify.py 保存指南七例的结果并执行合法程序。"),
        ("code", "./sysyc check tests/guide19/lv5_5_scope.sy\n./sysyc ir tests/ir/array.sy\npython3 tools/verify.py all\npython3 tests/semantics_extra.py ./sysyc\npython3 tests/test_ir.py"),
        ("code", read("tests/guide19/lv5_5_scope.sy")),
        ("code", "#14  local  a : int\n#15  local  a : int\n4:9 ref a -> #14 : int\n6:9 ref a -> #15 : int\n8:5 ref a -> #14 : int\n9:12 ref a -> #14 : int"),
        ("p", "第 4 行执行时内层的 a 尚未声明，因此外层 #14 从 1 变为 3。第 5 行引入 #15，第 6 行只把它从 3 改为 7。离开内层块后，第 8 行重新找到 #14，将 3 加 5，最后返回 8。"),
        ("h", "2．指南表 11 的七组测试"),
        ("p", "以下按 T1～T7 的顺序列出测试输入、日志摘录和对应的执行或诊断过程。T3 和 T7 已补入 main，使函数片段能够从统一入口验证。四个合法用例均无标准输出，数值由程序退出状态取得。"),
    ]
    descriptions = [
        ("T1　给常量赋值", "在声明 N 时已登记 const 属性。检查赋值左部 N 时找到该声明，第 1 行第 27 列触发类别 13，未输出 IR。", None),
        ("T2　读取未显式初始化的全局量", "全局 x、y 的初值均为 0。读取 x，加 1 后写到 y，再从 y 取回 1，退出状态为 1。", ("int32_t ir_t1 =", "return ir_t3;")),
        ("T3　void 函数返回数值", "检查 f 的 return 语句时，函数签名要求空返回，当前语句却提供了 1。第 1 行第 10 列报告类别 10。", None),
        ("T4　调用实参过多", "符号表记下 f 只有一个 int 形参。检查 main 中的 f(1,2) 时得到两个实参，第 1 行第 43 列报告类别 9。", None),
        ("T5　分支赋值与汇合", "条件读取 x=1，进入 ir_if1，将 y 写为 1。另一条路径在 ir_else3 将 y 写为 2。两条路径均通往 ir_join2，汇合后才读取 y，本次退出状态为 1。", ("if (ir_t4 != 0)", "return ir_t5;")),
        ("T6　整型与单精度浮点转换", "先将整数字面量 2 转为 float，再与 a=1.0 相乘得到 2.0。main 返回 int，因此读出 b 后向零截断为 2，退出状态为 2。", ("float ir_t1 =", "return ir_t5;")),
        ("T7　递归阶乘", "main 调用 fact(5)。n>1 时先计算 n−1，再调用同一符号 fn_13，返回后乘以本层的 n。n=1 时走基本分支返回 1，逐层得到 2、6、24、120，退出状态为 120。", ("int32_t ir_t6 =", "return ir_t9;")),
    ]
    guide_cases = rows("tests/stages.json")["ir"]
    for idx, (title, note, limits) in enumerate(descriptions, 1):
        raw = read(f"logs/T{idx}.ir")
        result = excerpt(raw, *limits) if limits else raw
        if idx == 2:
            result = excerpt(raw, "static int32_t", "static int32_t v_14") + "\n" + result
        tests.extend([("h", title), ("code", guide_cases[idx - 1]), ("code", result), ("p", note)])

    tests.extend([
        ("h", "3．课程 13 类语义错误"),
        ("p", "每个反例单独送入 ir 入口。验证脚本同时检查非零退出状态、空标准输出和标准错误中的类别与行号。下列每项列出错误所在的源代码行及实测诊断，E01～E13 按类别排序。"),
    ])
    evidence = rows("logs/results.json")
    errors = [item for item in evidence if item.get("case", "").startswith("E") and "diagnostic" in item]
    for start, stop in [(0, 4), (4, 8), (8, 13), (13, len(errors))]:
        items = errors[start:stop]
        if items:
            tests.append(("code", "\n".join(
                f"{item['case']}  {item['source'].splitlines()[1].strip()}\n{item['diagnostic']}"
                for item in items
            )))
    tests.extend([
        ("p", "E01～E06 区分名字缺失、重复声明和对象类别用错。E07～E08 分别检查下标类型和维数。E09～E12 覆盖调用、返回、运算数和赋值目标。E13 另测了循环外 break 和负数组长度。对每个输入只记录首次触发的诊断。"),
        ("h", "4．函数、数组和短路的独立 IR 验证"),
        ("p", "下面三个用例均经过指令结构检查和 C11 编译。每例同时用同一运行库执行源程序的 C 参考版本和生成的 IR。逐字符比较标准输出，并单独比较退出状态。"),
    ])
    by_name = {item["case"]: item for item in rows("logs/ir/results.json")}
    for name, title, spans, explanation in [
        ("function", "函数调用与返回", [("int32_t fn_13(int32_t v_14) {", "return ir_t10;")],
         "fold 的形参 v_14 对应 n。满足 n≤1 时返回 n，否则计算 n−1、调用自身、再将返回值加上 n。由 main 传入 4，返回值依次是 1、3、6、10。"),
        ("array", "二维数组的行地址与补零", [("float * ir_t3", "return ir_t5;"), ("float v_17[6]", "v_18 = ir_t11;")],
         "调用处先将 6 个元素置零，再写槽 0、3、4。计算 data[1] 时按第二维长度乘 3，将槽 3 的地址作为实参。被调函数读取行内下标 1，即原数组槽 4 的 5.5，加 0.5 得到 6.0。输出 0x1.8p+2。return 还读取补零的 data[0][2]，最终返回 6。"),
        ("short", "短路条件与可观察的副作用", [("int32_t ir_t7 =", "*(&v_16) = 2;")],
         "第一次 flag=0，条件直接跳到 ir_join5。第二次 1 为真，直接进入 ir_if9，将 flag 改成 1。这两条实际路径均跳过 tick。第三次 flag=1，程序进入 ir_rhs15 调用 tick，使 hits 从 0 变成 1，再把 flag 写为 2。因此输出中的 1 和 2 分别对应调用次数和最终标志。"),
    ]:
        output = read(f"logs/ir/{name}.c")
        run = by_name[name]
        fragment = "\n\n".join(excerpt(output, first, last) for first, last in spans)
        if name == "function":
            fragment = output[output.index("int32_t fn_13(int32_t v_14) {"):output.index("int32_t main(void) {")].rstrip()
        tests.extend([("h", title), ("code", read(f"tests/ir/{name}.sy")), ("code", fragment), ("p", explanation),
                      ("code", f"IR:        stdout={run['stdout']!r}  exit={run['exit']}\n"
                               f"reference: stdout={run['reference'][0]!r}  exit={run['reference'][1]}")])

    tests.extend([
        ("h", "5．混合程序、运行库与回归"),
        ("p", "mixed.sy 同时使用嵌套循环、数组形参、全局常量和短路调用。continue 跳过外层 i=2，break 结束当前内层循环。结果中的 12 是整数和，0x1p+2 是浮点数 4.0，最后的 0 是未被短路右侧调用改写的计数器。zero.sy 的逻辑元素数为零，生成 C11 文本时保留一个占位存储单元。程序只传递地址，返回 7。"),
        ("code", "\n".join(line for line in read("logs/typed-ir.txt").splitlines() if "/mixed " in line or "/zero " in line)),
        ("p", "下列记录覆盖自撰的 5 个程序和课程配套的 10 个程序。每行列出实际 IR 输出与退出状态，测试脚本逐项与参考执行和预期结果核对。附录 B 的 19 个教学样例另行对照，覆盖循环、递归、作用域和短路。"),
        ("code", "\n".join(f"{r['suite']}/{r['case']}  stdout={r['ir_run']['stdout']!r}  exit={r['ir_run']['exit']}"
                          for r in evidence if "ir_run" in r)),
        ("code", read("logs/guide19.txt").splitlines()[-1] + "\n" + read("logs/semantics.txt").splitlines()[-1]),
        ("p", "联调 row_score 时，C11 参考构建把局部已初始化数组的 const 维长 COLS 当作变长数组，拒绝带初始化器的声明。为保留可独立比较的输入，将局部对象的维长写成 3，在函数形参中继续使用 COLS。修订后两种执行均输出 59，退出状态为 9。C 参考只用于两种语言均能接受的测试。零长度数组单独核对 SysY 预期。"),
        ("p", "基础 I/O 回归链接课程的 sylib-mini.c。为检查 putf 和计时接口，另用官方 SysY2022 运行库链接以下程序。在 x86_64 Linux 虚拟机输入 7，计时诊断中的 0002 和 0005 对应源程序调用的行号。微秒值为本次运行的测量值。"),
        ("code", read("tests/official_runtime.sy")),
        ("code", "\n".join(line for line in read("logs/official-runtime.txt").splitlines() if not line.startswith("SHA256"))),
        ("h", "6．任务 4.5 共同分析　跟踪 f(5)"),
        ("p", "配套程序从标准输入读入 x，将它作为参数传给 f，再打印返回值。取 x=5，令调用前栈指针为 S。进入 f 时 a0=5，addi sp,sp,-16 建立 16 字节栈帧，sw a0,0(sp) 保存 x。随后求 y=x+0，将 5 写入 4(sp)。求 z=3×4，将 12 写入 8(sp)。最后从这两个槽读数并用 addw 将 17 放入 a0，sp 加 16 恢复为 S，ret 通过返回地址回到调用者。f 是叶函数，执行中无需为嵌套调用保存返回地址。"),
        ("p", "原三地址代码依次执行 add x,0、mul 3,4 和 add t1,t2。在本例的 32 位整数语义下，第一个结果等于 x，乘法两侧均为常量，可在编译期算成 12。因此可合并为 add x,12。配套优化后汇编只需 addiw a0,a0,12 和 ret。反例是 addi t0,a0,0。若 t0 原为 1、a0 为 5，执行后 t0 变成 5。直接删除该指令会让后续读到 1，破坏了寄存器间的传值。"),
        ("p", "tools/learn45.py 用同一驱动分别链接课程提供的优化前后汇编，通过 qemu-riscv64 执行，并与本机编译的源程序对照。以下为四组标准输出，负数输入也保留了 x+12 的结果。"),
        ("code", "输入 x    源程序    优化前 RV64    优化后 RV64\n" + "\n".join(
            f"{str(v['input']):>6}    {v['source']:>4}           {v['before']:>4}           {v['after']:>4}" for v in rows("logs/learn45.json"))),
    ])
    source = []
    for title, path in [
        ("1．符号、类型、常量值与诊断", "src/semantics_model.cj"),
        ("2．静态语义检查与绑定", "src/semantics_check.cj"),
        ("3．带类型三地址代码生成", "src/ir.cj"),
        ("4．编译器命令入口", "src/main.cj"),
        ("5．语义边界测试", "tests/semantics_extra.py"),
        ("6．IR 结构与执行验证", "tests/test_ir.py"),
        ("7．配套 RV64 汇编对照运行", "tools/learn45.py"),
    ]:
        source.extend([("h", f"{title}（{path}）"), ("code", read(path))])
    return add_ir(R, [purpose, requirements, design, tests, source])

import json
from content_optional import add_spec


def sections(R):
    def load(relative):
        return json.loads((R / relative).read_text(encoding="utf-8"))

    def table(rows):
        return "code", "\n".join("\t".join(row) for row in rows)

    cases = load("tests/student.json")
    records = load("logs/results.json")
    actual = {row["case"]: row for row in records if row.get("suite") == "student"}
    checks = {row["case"]: row["diagnostic"] for row in records if "diagnostic" in row}

    objectives = [
        ("p", "以课程发放的 SysY2022 语言定义和运行时库规范为依据，明确一个单文件程序从读入字符到执行时应满足的约束。用五个完整程序给出可复现的输入、标准输出及退出状态，作为后续词法、语法、语义分析和中间代码生成的共同依据。"),
    ]
    requirements = [
        ("h", "任务内容与验收依据"),
        ("p", "依次核对 T1 词法分类、T2 关键产生式、T3 静态语义、T4 运行库、T5 自撰程序、T6 与 C 的差异和 T7 规范边界。对每类规则记录负责阶段和代表性用例。五个程序均提供 int main() 入口，分别核对标准输出和进程退出状态。课堂汇报使用配套的五分钟演示文稿《SysY2022 语言规范》。"),
        ("h", "单人分工与阶段计划"),
        ("p", "本项目由作者一人负责规范核对、接口约定、编译器集成和测试，使用 AI 辅助开发。第一阶段核对规范，编写五个程序并确定预期结果。第二阶段用 int main(){return 0;} 接通词法、语法、语义和 IR。第三阶段加入浮点、数组、短路、递归与错误诊断，逐项比较参考程序和 IR 的运行结果。"),
        ("h", "环境与工具"),
        ("p", "实验环境为 101 虚拟机，Ubuntu 22.04.4 LTS，x86_64。编译器本体使用仓颉 SDK 1.0.5，Python 3.10.12 负责生成分析表和驱动测试，GNU Make 4.3 组织构建，GCC 11.4.0 配合课程提供的 sylib-mini.c 执行参考程序。"),
    ]
    design = [
        ("h", "T1　词法分类"),
        table([
            ("类别", "示例与识别规则"),
            ("关键字、标识符", "先读完整名字，再查关键字表。int 是关键字，intensity 是一个标识符。"),
            ("整型常量", "12、012、0x12 分别按十、八、十六进制解释。09 不能作为八进制整数。"),
            ("浮点常量", "3.14、1e2、0x1.8p+1 均为浮点常量，最后一个的值为 3.0。"),
            ("运算符、分隔符", "优先识别 <=、==、&& 等双字符运算符。-1 拆成减号和整数。括号、方括号、花括号、分号等各占一个记号。"),
            ("空白、注释", "空白、// 行注释与 /* … */ 块注释不输出记号，扫描时仍更新行列。文件尾未闭合的块注释报错。"),
        ]),
        ("h", "T2　关键产生式与歧义处理"),
        ("p", "以下 EBNF 用花括号表示重复，用方括号表示可省略项，用引号表示源代码中的符号。函数只能在顶层定义。语句的赋值形式要求左侧为左值，普通表达式和条件有各自的入口。"),
        ("code", 'CompUnit ::= (Decl | FuncDef) {Decl | FuncDef}\nDecl ::= ConstDecl | VarDecl\nFuncDef ::= FuncType Ident "(" [FuncFParams] ")" Block\nBlock ::= "{" {Decl | Stmt} "}"\nStmt ::= LVal "=" Exp ";" | [Exp] ";" | Block\n       | "if" "(" Cond ")" Stmt ["else" Stmt]\n       | "while" "(" Cond ")" Stmt | "break" ";"\n       | "continue" ";" | "return" [Exp] ";"\nExp ::= AddExp                 Cond ::= LOrExp\nLVal ::= Ident {"[" Exp "]"}\nInitVal ::= Exp | "{" [InitVal {"," InitVal}] "}"\nFuncFParam ::= BType Ident ["[" "]" {"[" Exp "]"}]'),
        ("p", "表达式按优先级分层。a + b * c 先构造乘法，再把乘法结果作为加法的右操作数。若 if (a) if (b) s1; else s2; 没有花括号，else 归属内层 if。给外层分支加花括号可以明确改变归属。"),
        ("h", "T3　静态语义与十三类错误"),
        ("p", "int 占 32 位，float 采用 32 位单精度，void 用作函数返回类型。const 对象声明时必须初始化，之后不可赋值。未显式初始化的全局对象取零，未初始化的局部对象不能假定为零。进入块时新增作用域，名称从内向外查找。函数先登记自己的签名再检查函数体，因此允许直接递归。"),
        table([
            ("课程类别", "触发条件及代表反例"),
            ("1、2", "1 使用未声明的变量 ghost。2 在同一作用域再次声明变量 v。"),
            ("3、4", "3 调用未定义的函数 nowhere()。4 重复定义同名函数 foo。"),
            ("5、6", "5 对普通变量 v 写 v()。6 将函数名 f 直接作为返回值。"),
            ("7、8", "7 以 1.5 作数组下标。8 对标量取下标，或下标多于数组维数。"),
            ("9、10", "9 调用时实参数量、类型或数组形状不匹配。10 在 void 函数中返回数值。"),
            ("11、12", "11 将 void 函数调用结果用于加法。12 给整个数组赋标量值。"),
            ("13", "其他静态约束，包括修改 const 对象、在循环外使用 break、声明负维度数组。"),
        ]),
        ("h", "T4　运行库接口"),
        table([
            ("调用接口", "返回类型", "对程序的作用"),
            ("getint()、getch()", "int", "读入一个整数或一个字符编码。"),
            ("getfloat()", "float", "读入一个单精度浮点数。"),
            ("getarray(int[])、getfarray(float[])", "int", "按输入长度写入数组，返回读入的元素个数。"),
            ("putint(int)、putch(int)、putfloat(float)", "void", "分别写出一个整数、字符或浮点数。"),
            ("putarray(int, int[])、putfarray(int, float[])", "void", "接收元素个数和数组，输出指定数量的元素。"),
            ("putf(格式串, …)", "void", "按格式串解释后续实参；%d、%c、%f 分别接收整数、字符编码和浮点值。"),
            ("starttime()、stoptime()", "void", "记录起止点。生成 IR 时传入调用处的源行号。"),
        ]),
        ("p", "五个自撰样例使用课程简化库提供的基础 I/O。格式化输出和计时的联调使用组委会 2022 运行库。"),
        ("h", "T5　五个自撰程序的预期行为"),
        ("p", "price 用输入数量、单价常量和 if-else 计算金额。row_score 将二维浮点数组传给函数，并将返回值赋给整型变量。digit_sum 用递归求各位数字之和。filter 在 while 中使用 continue 和 break，再用同名局部变量检验遮蔽。gates 在条件右操作数中调用有副作用的函数，以计数器的最终值判断是否短路。"),
        ("h", "T6　SysY2022 与 C 的差异"),
        table([
            ("比较项", "SysY2022", "C"),
            ("数据组织与内存", "标量与数组，数组可作为受限形参。", "另有结构体、通用指针和动态内存分配库。"),
            ("表达式与循环", "普通 Exp 与 Cond 分开。循环用 while。", "比较和逻辑结果可用于普通表达式，也提供 for、do-while。"),
            ("数组维度", "整型常量可定义静态维度。", "C11 中 const int 对象未必是整数常量表达式，局部变长数组不能带初值。"),
            ("程序组织", "一个源程序由顶层声明及函数定义组成。", "可以分成多个翻译单元，通过声明和链接组合。"),
        ]),
        ("p", "裁剪通用指针和结构体后，本实验的类型检查可集中在数值类型、数组维度和函数签名上。数组元素仍须由程序保证访问位置有效。对照运行前先检查程序符合 SysY 规范，例如 row_score 的局部数组声明以字面量写明维度，使它也能直接用 C11 编译。"),
        ("h", "T7　规范边界与正反例"),
        table([
            ("规则", "合法例与含义", "反例与负责阶段"),
            ("Exp / Cond", "if (a < b) 在条件位置比较。", "return a < b; 超出普通 Exp 的范围，语法阶段拒绝。"),
            ("初始化列表", "int a[2][2]={{1},{2}} 每行末项补零。", "int a[1]={1,2} 容量不足，语义阶段拒绝。"),
            ("浮点转换", "int x=2.5; 得到 2，向零截断。", "a[2.5] 要求整数下标，语义诊断 7。"),
            ("数组形参", "int a[2][3] 可传给 int p[][3]，按每行 3 个元素寻址。", "同一实参传给 int p[][2] 时行宽不符，语义诊断 9。"),
            ("嵌套作用域", "外层声明 int x 后，内层块可重新声明 x。", "同一块内重复声明 x，语义诊断 2。"),
        ]),
        ("h", "规则覆盖与模块接口"),
        table([
            ("负责阶段", "输入 → 输出", "对应规则及测试"),
            ("4.2 词法", "源码 → 含类别、原文和起始行列的 Token 流。", "T1；T6.tokens 核对浮点字面量，A1～A3 核对异常字符、注释和整数。"),
            ("4.3 语法", "Token → 含编号、种类、名字、位置与有序子节点的树。", "T2、T7；T3.ast 核对 if-else，B3 检查普通 Exp 边界。"),
            ("4.4 语义", "树 → 声明及符号编号、引用绑定、表达式类型和数组形状。", "T3、T4、T7；E01～E13 核对错误类别，filter 和 row_score 检查作用域与形状。"),
            ("4.4 IR", "已通过检查的树与语义信息 → 带显式临时量和跳转的三地址代码。", "T5；gates 检查短路，digit_sum 检查递归，五例均与参考运行对照。"),
        ]),
    ]
    results = [
        ("h", "五个程序的参考运行与 IR 执行"),
        ("p", "在 101 虚拟机的项目目录执行以下命令。make reference 将 .sy 按 C11 编译，链接 sylib-mini.c，再逐例送入指定输入。make test 另由仓颉编译器生成 IR，编译执行后重新核对两个结果。下表取自 tests/student.json 与 logs/results.json。引号中的 \\n 表示一个换行，“空”表示未提供标准输入。"),
        ("code", "cd ~/bianyi/cangjiecode/forth\nmake reference\nmake test"),
    ]

    def text_value(value):
        return json.dumps(value, ensure_ascii=False) if value else "空"

    def outcome(output, status):
        return f"{text_value(output)} / {status}"

    rows = [("样例", "标准输入", "预期输出 / 退出", "GCC 输出 / 退出", "IR 输出 / 退出")]
    for case in cases:
        record = actual[case["name"]]
        assert record["input"] == case["in"]
        assert record["reference"] == record["ir_run"] == {"stdout": case["out"], "exit": case["exit"]}
        rows.append((case["name"], text_value(case["in"]), outcome(case["out"], case["exit"]),
                     outcome(record["reference"]["stdout"], record["reference"]["exit"]),
                     outcome(record["ir_run"]["stdout"], record["ir_run"]["exit"])))
    results.append(table(rows))
    results.extend([
        ("p", "price 的输入 8 满足大于 5 的条件，按 8×3−2 得到 22。另取门槛处的 5 及其后一值 6，可区分比较符 > 与 >=。下列两行取自同一版源码的补测记录 logs/price-boundary.json。"),
    ])
    bounds = load("logs/price-boundary.json")
    rows = [("输入", "条件及分支", "预期输出 / 退出", "GCC 输出 / 退出", "IR 输出 / 退出")]
    for run in bounds:
        n = int(run["input"])
        if n not in (5, 6):
            continue
        assert run["expected"] == run["reference"] == run["ir_run"]
        rows.append((str(n), "5 > 5 为假，执行 else" if n == 5 else "6 > 5 为真，减去 2",
                     *(outcome(run[key]["stdout"], run[key]["exit"]) for key in ("expected", "reference", "ir_run"))))
    assert len(rows) == 3
    results.extend([
        table(rows),
        ("p", "row_score 的首行补零后为 [1.5, 2, 0]，次行为 [3.5, 1, 4]。按“首项 + 2×中项 + 末项”分别得到 5.5 和 9.5，赋给 int 后成为 5 和 9。标准输出由 5×10+9 得到 59，main 返回第二行结果，故退出状态为 9。"),
        ("p", "digit_sum 从 3075 依次递归到 307、30、3。个位数 3 直接返回，回到各层后依次加 0、7、5，结果为 15。filter 跳过偶数，遇到 9 时退出循环，外层 sum 为 1+3+5+7=16。内层块先输出自己的 sum=4，离开该块后输出外层的 16。"),
        ("p", "gates 的前两个条件分别以 0 && 和 1 || 开头，左侧足以决定结果，两个 step 调用均被跳过。后两个条件分别执行 step(4) 和 step(0)，总计两次。最后一次返回 0，因此不执行 count=99，输出和退出状态均为 2。"),
        ("h", "边界反例的拒绝位置"),
        ("p", "以下为 logs/results.json 中三个反例的原始诊断。B3 在语法阶段发现 return 后出现比较符，E07 已构成合法的取下标语法，但下标为浮点数，E02 则在同一作用域中找到了先前声明。三个输入均位于各自测试文件的第 2 行。"),
        ("code", "\n".join(f"{name}  {checks[name]}" for name in ("B3", "E07", "E02"))),
    ])
    sources = [("p", "以下为 testbench/testcases/student/ 中五个自撰 SysY 程序的完整源代码，文件名与测试结果中的样例名对应。")]
    for case in cases:
        name = case["name"] + ".sy"
        source = (R / "testbench" / "testcases" / "student" / name).read_text(encoding="utf-8")
        sources.extend([("h", name), ("code", source.rstrip())])
    return add_spec(R, [objectives, requirements, design, results, sources])

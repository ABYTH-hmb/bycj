"""Report bodies for the SysY scanner and parser, including saved run output."""
import json
from content_optional import add_front


def read(root, path):
    return (root / path).read_text(encoding="utf-8").rstrip()


def p(s):
    return "p", s


def h(s):
    return "h", s


def code(s):
    return "code", s


LEX_CASES = [
    ("最小程序", "第一行把 int 识别为关键字，第 5 列的 main 识别为 IDENT。return 后依次读出整数 0、分号和右花括号，最后在第 25 列输出 EOF。"),
    ("常量声明和数组声明", "两个声明中，第一次出现的 N 和方括号内的 N 都是 IDENT。扫描器只记录原文和位置，由后续阶段确定两次出现是否引用同一个常量。"),
    ("条件分支与负号", "if 和 else 都作为关键字输出。y = -1 被拆成标识符、等号、减号和整数 1；一元负号的作用由语法分析确定。"),
    ("循环条件和赋值", "while 之后依次读到左括号、i、小于号、100 和右括号。赋值语句中两次出现 i，各自保留在源代码中的列号。"),
    ("递归函数中的关系运算符", "n<=1 中的 <= 占两个字符，只产生一个 Token。第二次出现 fact 时仍返回 IDENT，函数调用与函数定义使用相同的词法类别。"),
    ("三种浮点写法", "3.14、1e2 和 0x1.8p+1 分别采用十进制小数、十进制指数和十六进制尾数加二进制指数，日志中三者均为 FLOAT_CONST，原文保留了各自的写法。"),
    ("数组声明与下标", "扫描器依次识别三个 x 及其后的方括号。括号中的 10、0、9 都是 INT_CONST；仅凭词法结果无需区分数组长度和访问下标。"),
]

AST_CASES = [
    ("函数、语句块和返回值", "从 program 向下读，func main 依次含有返回类型 int、空参数表和 block。block 内的 return 只有一个 int 0 子节点。"),
    ("连续声明与赋值", "int a,b 展开成同一块内先后出现的 var a、var b。两条赋值各自形成 assign。return 的子节点是 binary +，它的左右操作数分别为 ref a 和 ref b。"),
    ("条件与两条分支", "if 的第一个子节点是 binary >；后两个子节点按源码顺序分别是给 y 赋 1 和赋 2 的 assign。return y 位于 if 的外层，与 if 同级。"),
    ("循环条件与循环体", "while 的第一个子节点比较 i 和 10，第二个子节点为循环体中的 assign。加法位于该赋值的右侧，循环结束后的 return 与 while 同级。"),
    ("函数形参与递归调用", "func fact 保存 param n。第一个 return 属于 if；第二个 return 的表达式以乘号为根，右侧是 call fact，其实参为 n-1。"),
    ("二维数组及嵌套初始化", "dims 下的 2、3 依次表示两维长度。外层 list 下两组 list 各有一个浮点常量，保留了初始化花括号的层次。return 下 ref a 的两个子节点依次为下标 1、0。"),
    ("初始化表达式缺失", "int x= 后直接遇到分号，分析表在当前位置没有合法动作。程序在第 1 行第 18 列报告 B 类错误，并列出当前可接受的符号。"),
]


def tests(root, lexer):
    phase, mode = ("4.2", "tokens") if lexer else ("4.3", "ast")
    logs = read(root, "logs/frontend.txt")
    tested = [s[5:] for s in logs.splitlines() if s.startswith("PASS " + phase + " ")]
    cases = json.loads(read(root, "tests/stages.json"))[mode]
    result = [p("在项目目录执行以下命令。make test 将阶段输出保存在 logs，show.py 按用例编号依次显示输入和实际结果。"),
              code(f"make test\npython3 tools/show.py {phase}")]
    for index, (source, (title, meaning)) in enumerate(zip(cases, LEX_CASES if lexer else AST_CASES), 1):
        result.extend([h(f"T{index}　{title}"), code(source),
                       code(read(root, f"logs/T{index}.{mode}")), p(meaning)])
    result.append(h("边界输入和错误定位"))
    if lexer:
        result.extend([p("注释和换行不产生 Token。补测的第二行含有中文块注释，扫描结束后 int 位于第 8 列，ab 位于第 12 列；CRLF 只计一次换行。"),
                       p("0xFFFFFFFF、0377、.5、2. 和 0X.Fp-1 均可识别。09 停在不接受的八进制状态，1e+ 缺少指数数字；4294967296 超过整数表示范围，1e99 转为单精度时溢出。以上四种输入均按 A 类错误拒绝。")])
        keys = ["4.2 illegal character", "4.2 unterminated block comment"]
    else:
        result.extend([p("嵌套 if 的测试检查缩进对应的父子关系。内层 if 有条件、真分支和假分支，外层 if 只有条件和真分支。优先级测试中 1+2*3 的根为加法，右子树为乘法。"),
                       p("条件中的 ! 可以归约。普通返回表达式中的比较或逻辑非会触发 B 类错误；给逻辑非再加括号也不能绕过这一检查。另测了省略数组形参第一维、逗号声明和 putf 的格式串实参。")])
        keys = ["4.3 nearest else", "4.3 reject comparison in Exp"]
    for key in keys:
        chunk = logs.split("PASS " + key + "\n", 1)[1].split("\nPASS ", 1)[0]
        result.append(code(chunk.rstrip()))
    for item in json.loads(read(root, "logs/results.json")):
        err = item.get("diagnostic", "")
        if err.startswith("Error type " + ("A" if lexer else "B") + " "):
            result.append(code(item["source"].strip() + "\n" + err.strip()))
    result.append(p(f"tests/frontend.py 中本任务的 {len(tested)} 项断言全部通过。正常用例核对输出和成功退出状态，错误用例核对诊断文本、非零退出状态及空的标准输出。"))
    result.append(h("完整程序的阶段衔接"))
    integration = read(root, "logs/student-row_score." + mode).splitlines()
    if lexer:
        result.extend([p("在完整的 row_score.sy 中，函数形参 grid[][COLS] 的两个维度由同一组方括号 Token 表示。下列记录截自函数定义所在的第 2 行。语法分析器依次接收这些 Token，将第一维构造为空维度，将第二维保存为对 COLS 的引用。"),
                       code("\n".join(integration[9:16]))])
    else:
        result.extend([p("完整程序 row_score.sy 同时定义了 score 和 main。下列记录截自 score 的 AST 和随后生成的符号表。形参 grid 的第一维为空，第二维引用全局整型常量 COLS；语义分析据此得到 float[][3] 类型。"),
                       code("\n".join(integration[5:13])),
                       code("\n".join(s for s in read(root, "logs/student-row_score.check").splitlines()
                                       if " score : func(" in s or " grid : float[" in s))])
    row = next(i for i in json.loads(read(root, "logs/results.json"))
               if i.get("suite") == "student" and i.get("case") == "row_score")
    compiled, reference = row["ir_run"], row["reference"]
    result.append(p(f"同一输入下，本编译器生成的程序输出 {compiled['stdout'].strip()}、退出码为 {compiled['exit']}，C 参考程序输出 {reference['stdout'].strip()}、退出码为 {reference['exit']}。"))
    return result


def sections(R, num):
    if num not in ("4.2", "4.3"):
        raise ValueError(num)
    lexer = num == "4.2"
    source = read(R, "src/frontend.cj")
    generator = read(R, "tools/generate_frontend.py")
    harness = read(R, "tests/frontend.py")
    if lexer:
        purpose = [p("实现 SysY2022 词法分析器，把源程序的字符序列转换成带行列号的 Token 流。通过正常程序片段和错误输入核对关键字、标识符、运算符及数值字面量的边界，为语法分析提供输入。")]
        requirements = [p("提交词法规则文件、字面量与源位置处理代码、错误定位方式、生成和构建命令及词法测试记录。合法输入要保留词类、原始拼写和起始位置；非法字符与未闭合的块注释均要使编译失败。")]
        design = [
            h("词法规则与阶段接口"),
            p("本实验采用 Python 3.10.12 从声明式规则生成仓颉数据表，使用仓颉编译器 1.0.5（cjnative，x86_64 Linux）编译扫描器。规则和运行代码分开以后，独立的词法测试和语法分析器即可共用相同的识别规则。"),
            p("grammar/sysy.lex 列出 10 个关键字、23 个运算符和界符，以及数值识别规则。生成脚本将这些规则转成仓颉数组。FrontScanner.token 每次返回一个 Node，kind 表示词类，name 保存原文，line、col 标记词素起点。语法分析器每次移进后调用同一接口取下一个 Token。"),
            p("token 先调用 trivia 跳过空白与两种注释，再记录当前行列。以字母或下划线开头时，先读完整个单词，再查关键字表，因此 int_x 是一个标识符。运算符按长度从大到小尝试，遇到 <= 一次消费两个字符。"),
            h("字面量、源位置与诊断"),
            p("number 根据 numericColumn 对字符分类，查 frontNumericEdges 更新状态。以 0x1.8p+1 为例，依次读入 0、x、1、点号、8、p、+、1，对应状态如下。最终状态标为 FLOAT_CONST，fitsLiteral 再检查数值是否在表示范围内。"),
            code("START → ZERO → HEX_START → HEX → HFRAC → HFRAC\n      → HEXP → HSIGN → HDIGEXP"),
            p("整数按十、八、十六进制累加并检查 32 位上限。浮点拼写使用 strtof 检查单精度溢出。字符串保留带引号的原始拼写，frontStringBytes 校验转义序列。"),
            p("step 消费一个字节并推进位置。遇到换行时，行号加一、列号回到 1；UTF-8 续字节不重复增加列号。trivia 保存块注释起点，遇到文件结束仍未读到 */ 就在该位置报错。fail 用 Error type A 输出行列和原因。"),
            h("生成、构建与 Token 导出"),
            p("在虚拟机项目目录执行 make build，tools/build.sh 先运行规则生成器，将关键字、按长度排序的运算符、17 个数值状态的接受类别和转移表写入 src/frontend_lex_table.cj，再调用 cjc 编译 src 中的仓颉源码。tokens 模式每行给出起始行列、词类和原文，直到 EOF。"),
            code("cd ~/bianyi/cangjiecode/forth\nmake build\n./sysyc tokens testbench/testcases/student/row_score.sy"),
        ]
        appendix = [
            h("grammar/sysy.lex　词法规则"), code(read(R, "grammar/sysy.lex")),
            h("src/frontend.cj　节点、字符串校验、扫描器及导出"),
            code(source[:source.index("func mark")].rstrip()),
            code(source[source.index("func escapeDigit"):source.index("class FrontTables")].rstrip()),
            h("tools/generate_frontend.py　词法表生成部分"),
            code(generator[:generator.index("grammar =")].rstrip() + "\n\n" +
                 generator[generator.index("def literal"):generator.index("lines = [")].rstrip() + "\n\n" +
                 generator[generator.index("lex_rows ="):]),
        ]
    else:
        purpose = [p("在词法分析输出的基础上实现 SysY2022 语法分析器。对声明、函数、语句、表达式和数组构造抽象语法树（AST），利用节点层次核对运算优先级、分支归属及数组结构，并定位不符合文法的输入。")]
        requirements = [p("提交文法规则、AST 构造代码、结构导出方式、歧义处理说明及测试记录。合法程序应生成可供语义分析使用的树，语法错误应指出位置；测试应覆盖浮点、多维数组以及分支和循环。")]
        design = [
            h("文法与分析表"),
            p("本实验选用 Python 3.10.12 生成 LALR(1) 表与仓颉构树动作，使用仓颉编译器 1.0.5（cjnative，x86_64 Linux）构建运行程序。这种方式可直接写左递归表达式文法，并让仓颉扫描器、分析栈和后续语义分析共用 Node。"),
            p("grammar/sysy.grammar 每行定义一个产生式及对应的仓颉构树动作。生成器先求可空非终结符和 FIRST 集，再用 closure 展开带向前看符号的项目，通过符号转移得到 LR(1) 项目集。同核项目集合并后形成 LALR(1) 表。生成器同时把动作中的 $1、$2 等替换为右部节点的下标。"),
            h("移进、归约与构树"),
            p("parseSource 建立状态栈和节点栈，从状态 0 读取第一个 Token。移进时，两栈分别压入新状态与当前 Token，再向扫描器取词。归约时，按照产生式右部长短弹栈，由 frontReduce 构造新节点，再按左部非终结符查 GOTO 压入新状态。接受时返回整棵树的根。"),
            p("例如 return 1+2*3;，整数先分别形成叶子；乘法产生式把 2 和 3 组成 binary *，加法产生式再把 1 和该乘法节点组成 binary +。最后把加法节点挂到 return 下。build 依右部顺序连接子节点；declareAll 把逗号分隔的声明依源码顺序展开，并为每项保留类型。"),
            h("歧义处理与出错位置"),
            p("加法和乘法分别由 Add 和 Mul 处理，二元规则的左递归确定同级运算的左结合。遇到 if (Cond) Stmt 后紧跟 else 的冲突时保留移进，使 else 归属最近的未匹配 if。生成器对其他未解决冲突报错。"),
            p("若当前状态与向前看符号没有合法动作，parseSource 枚举该行可用的终结符，frontSyntax 在当前 Token 的行列给出 Error type B。命令入口在首个错误处终止并返回 1。合法输入会返回树根，checkProgram(root) 接着按节点种类、标识符和子节点顺序处理作用域、名字绑定与类型，并用保存的行列定位诊断。"),
            h("生成、构建与树的导出"),
            p("make build 从 84 条产生式得到 415 个 LR(1) 状态，合并为 154 个 LALR 状态，将分析表和归约动作写入 src/frontend_table.cj，再用 cjc 编译。ast 模式通过 treeDump 调用 treeLines 先输出当前节点，再按顺序访问子节点。每深入一层增加两个空格，行末的 @行:列 给出该节点的源码位置。"),
            code("cd ~/bianyi/cangjiecode/forth\nmake build\n./sysyc ast testbench/testcases/student/row_score.sy"),
        ]
        appendix = [
            h("grammar/sysy.grammar　完整文法与构树动作"), code(read(R, "grammar/sysy.grammar")),
            h("src/frontend.cj　节点、构树函数、分析器及导出"),
            code(source[:source.index("func escapeDigit")].rstrip()),
            code(source[source.index("class FrontTables"):]),
            h("tools/generate_frontend.py　分析表与归约动作生成"),
            code(generator[:generator.index("lex_rows =")].rstrip()),
        ]
    appendix.extend([h("src/main.cj　阶段入口与退出状态"), code(read(R, "src/main.cj")),
                     h("tools/build.sh　生成与构建"), code(read(R, "tools/build.sh")),
                     h("tests/frontend.py　测试断言")])
    ast_begin = harness.index('check("4.3 T1 ')
    lex_begin = harness.index('check("4.2 T1 ')
    if lexer:
        appendix.append(code(harness[:harness.index("def tree_shape")].rstrip() + "\n\n" +
                             harness[lex_begin:ast_begin].rstrip()))
    else:
        appendix.append(code(harness[:lex_begin].rstrip() + "\n\n" + harness[ast_begin:]))
    return add_front(R, [purpose, requirements, design, tests(R, lexer), appendix], lexer)

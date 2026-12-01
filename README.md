# forth · SysY2022 仓颉编译器

在 Linux 上安装仓颉 SDK 1.0.5 后执行以下命令。如 SDK 位于自定义目录，可用 `SYSY_CJ_ENV` 指定其 `envsetup.sh` 路径。

    git clone https://github.com/ABYTH-hmb/bycj.git
    cd bycj
    make build
    ./sysyc tokens testbench/testcases/student/row_score.sy
    ./sysyc ast    testbench/testcases/student/row_score.sy
    ./sysyc check  testbench/testcases/student/row_score.sy
    ./sysyc ir     testbench/testcases/student/row_score.sy
    make test
    make learn45

查看某一小题的输入和实际终端输出，例如 `python3 tools/show.py 4.3 6` 展示第六组 AST。省略末尾编号即可查看该任务的全部起步样例。

成功时各阶段将产物写入标准输出。失败时返回非零状态，并在标准错误输出首个诊断的类别、行列及原因。IR 是可用 C11 表达的带类型三地址代码，包括显式临时量、转换、内存访问和分支。在项目目录单独执行一个例子：

    ./sysyc ir testbench/testcases/student/row_score.sy > build/row.c
    cc -std=c11 -O0 -fwrapv -ffp-contract=off build/row.c course/sylib-mini.c -lm -o build/row
    ./build/row
    echo $?

标准输出为 59，退出状态为 9。程序输出和进程状态是两项独立的验收数据。

## 文件

- src/ 和 grammar/ 包含编译器和生成前端所用的规则；tools/ 包含构建、制表、回归、交叉运行和报告脚本。
- testbench/testcases/student/ 是本项目新编样例；course/ 是随课配套材料，tests/ 包含分阶段输入、负例和测试驱动。
- logs/ 保存真实 Token、AST、符号表、IR、诊断与汇总。build/ 存放可重建的临时产物。
- template_reports/ 保存报告生成脚本，生成的四份 Word 和 PDF 写入 reports/。docs/ 保存设计与验证说明。

## 4.5 选做与加分实验

在 101 上运行 `make optional`，会先跑原有 SysY2022 测试，再跑自写 RV64 后端、各优化开关、寄存器分配、诊断、三类图、C0、张量与 CJPM 构建对照。用 `python3 tools/show.py 4.5-opt 1` 逐步查看 T1 的源程序、优化前后 IR、两份汇编及 QEMU 运行结果，编号范围为 1～7。`make learn45` 运行课程提供的共同分析样例。

命令示例、数据流分析范围、扩展语言入口和证据路径见 [选做实验运行说明](docs/optional.md)。需要 RISC-V 交叉工具链、qemu-riscv64、Graphviz、宿主 C 编译器以及 SDK 随附的 cjpm。

课程简化库支持十个 I/O 函数。make test 另用固定版本的官方运行库核对 putf 与计时接口，在本机保留经 SHA-256 校验的缓存。测试还包含指南附录 B 转录的 19 例，详见 tests/guide19/README.md。4.5 验证依赖 riscv64-linux-gnu-gcc、qemu-riscv64。

生成报告需要 Python 3、lxml、LibreOffice Writer、中文字体及课程 Word 模板。执行 `make optional learn45` 生成运行记录后，运行 `python3 tools/reports.py --template /path/to/template.docx`。封面字段可通过 `REPORT_SCHOOL`、`REPORT_MAJOR`、`REPORT_CLASS`、`REPORT_STUDENT_ID`、`REPORT_AUTHOR` 和 `REPORT_DATE` 填写，默认留空。

# 在 101 上运行选做实验

从 `~/bianyi/cangjiecode/forth` 执行。编译器、目标指令选择、优化、寄存器分配、诊断和两个扩展前端使用仓颉实现。Python 用来组织回归、保存测量、转换 CFG 文件以及调用 Graphviz。报告中注明了 AI 辅助的实现与整理范围。

## 1．生成两份汇编并实际运行

```sh
cd ~/bianyi/cangjiecode/forth
make build
src=testbench/testcases/student/price.sy
./sysyc ir "$src"
./sysyc ir-opt "$src"
./sysyc asm "$src" > build/price-before.s
./sysyc asm-opt "$src" > build/price-after.s
for version in before after; do
    riscv64-linux-gnu-gcc -march=rv64gc -mabi=lp64d -static "build/price-$version.s" course/sylib-mini.c -lm -o "build/price-$version"
    echo 8 | qemu-riscv64 "build/price-$version"
    echo "exit=$?"
done
```

两轮都应输出 22、退出 22。输入 5 时执行另一分支，输出和退出状态都是 15。交叉 GCC 负责汇编、编译运行库和链接。SysY 函数的指令、栈帧、参数和返回值由仓颉后端生成。

## 2．对照七组指南样例

```sh
make optional
python3 tools/show.py 4.5-opt 1
python3 tools/show.py 4.5-opt 4
```

编号 1～7 分别检查传播与折叠、重复读取、常量分支、递归、整型数组、浮点转换和最小返回程序。每组独立保存基线、单项优化、三项 TAC 优化组合、三项加着色后的汇编。终端最后显示每种配置的标准输出与退出状态。原始数据和汇编在 `logs/optional/backend/T1` 至 `T7`，测量汇总在 `logs/optional/backend/results.json`。

| 模式 | 操作 |
|---|---|
| `ir-prop`、`asm-prop` | 独立开启整数常量传播 |
| `ir-fold`、`asm-fold` | 独立开启安全的整数常量折叠 |
| `ir-dce`、`asm-dce` | 独立清除可判定分支的不可达代码 |
| `ir-opt`、`asm-tac-opt` | 组合三项 TAC 优化 |
| `asm-color` | 在基线汇编上启用图着色 |
| `asm-opt` | 组合 TAC 优化与图着色 |
| `reg-trace` | 打印活跃集合、不动点、冲突关系和分配结果 |

`python3 tests/regalloc.py` 让多个有副作用的实参跨函数调用存活，验证保留寄存器与溢出槽。详细分配过程和生成汇编位于 `logs/optional/regalloc/`。`python3 tests/rv_abi.py` 另用 GCC 生成的调用方和被调方检验 LP64D 接口。

测量使用 QEMU 单步跟踪，按 ELF 符号地址统计 main 与自定义函数中实际执行的客体指令。函数机器码字节数取自同一可执行文件的符号表。比较使用相同输入和运行库。某些小函数节省的访存少于保存、恢复寄存器的开销，具体数字以该例的两列数据为准。

## 3．生成 AST、IR 与汇编图

```sh
make graphs
ls logs/optional/graphs/
python3 tools/graphs.py draw testbench/testcases/student/gates.sy --out build/gates-graphs
```

打开 `ast.svg` 看语法节点的父子关系；打开 `ir.svg` 看条件的真、假出口；打开 `asm.svg` 看实际 RV64 条件跳转与顺序执行路径。图由同一个源文件当场编译生成，每种图保留可编辑的 DOT 和可缩放的 SVG。

## 4．检验扩展 IR

```sh
python3 tools/graphs.py export testbench/testcases/student/price.sy > build/price.cfg.json
python3 tools/graphs.py check build/price.cfg.json
python3 tools/graphs.py lower build/price.cfg.json > build/price-roundtrip.c
python3 tests/cfg_graphs.py
```

`sysy-cfg/1` 在 JSON 中保存模块声明、函数签名和有序基本块。块名在各自函数内唯一，入口名为 `entry`。块内保留原带类型 TAC 操作，块尾单独使用 `jump`、`branch`、`return` 或函数末尾的 `falloff`。从 TAC 转换时，标签和控制转移划分基本块，自然顺序的边变成显式跳转。还原时给每个块生成 C 标签及终结指令；块作用域内的符号在原 TAC 中已有唯一编号。检查器验证入口、标签唯一性、引用、终结指令，再将类型检查交给严格 C11 编译。回归比较转换前后的执行结果，并注入重复标签、悬空目标、块中跳转和未定义操作数。

## 5．诊断、语言扩展和仓颉工具链

```sh
./sysyc diagnose tests/diagnostic_samples/broken.sy
./sysyc lint tests/diagnostic_samples/uninitialized.sy
python3 tests/diagnostics_extra.py ./sysyc
./sysyc c0-ast tests/c0/sum_even.c0
./sysyc c0-asm-opt tests/c0/sum_even.c0 > build/even.s
python3 tests/c0_extra.py --rv
./sysyc tensor-ir tests/tensor/matrix.sy
./sysyc tensor-asm-opt tests/tensor/matrix.sy > build/matrix.s
python3 tests/tensor_extra.py --official
make cjpm
```

`diagnose` 用词法边界、分号和右花括号恢复，可在同一份源码中报告多个独立错误。`lint` 对局部变量进行必定初始化分析；合并可达分支时取交集，并跟踪循环、短路与定下标数组元素。默认词法、语法和 IR 命令延续遇到首个错误就中止的行为。

C0 的版本、支持语法与独立测试见 [C0 子集](c0.md)。张量入口与已验证的类型、维度和运算见 [SysY 张量子集](tensor.md)。两种扩展分别选择自己的入口，SysY2022 的标准入口仍按课程原规范验收。

`make cjpm` 重新生成规则表，给同一套仓颉源码设置包名和独立构建目录，通过 CJPM 1.0.5 构建后逐字节比对两个完整程序的六个阶段输出。独立可执行文件为 `build/sysyc-cjpm`，对比记录为 `logs/optional/cjpm.json`。

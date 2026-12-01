# SysY2026 局部张量扩展

2026 年编译系统实现赛道技术方案第 23 条将向量类型列入当年语言范围。具体到张量，课程公开镜像中的语法补充使用 `tensor int`、`tensor float` 和矩阵乘号 `@`。本项目还直接核对组委会发布的 RISC-V 决赛功能用例中的声明、运算和期望结果。[组委会技术方案 PDF](https://gitlab.eduxiji.net/api/v4/projects/csc1%2Fnscscc%2Fcompiler2026/repository/blobs/bbc6ca327349c015db154fd215bcf58162e6d7f0/raw) · [文法与补充语义课程镜像](https://lightsmilew.github.io/compiler-principles/pdf/Sysy2026.pdf) · [组委会 RISC-V 决赛用例包](https://gitlab.eduxiji.net/api/v4/projects/csc1%2Fnscscc%2Fcompiler2026/repository/blobs/410f1df193987522e019cdfc6eac1007dbadd223/raw)

## 支持范围

- 在函数内声明一维、二维的可写张量，元素为 32 位 int 或单精度 float。维度支持正整数字面量及可静态求值的整数常量表达式。可用花括号初始化，可通过完整下标读写元素。
- 同形状、同元素类型的张量可以整体赋值。支持逐元素一元正负和二元加、减、乘、除，整型另支持取模。张量与标量运算要求基类型一致，标量广播到张量形状。标量表达式含函数调用时只求值一次。
- `M×N @ N×P` 生成 `M×P` 结果。两个操作数均为二维且基类型一致。`@` 与乘除同级，左结合。可把矩阵乘、逐元素运算、整体赋值组合在同一语句中。
- 全局张量、张量形参、张量返回、高于二维的张量及张量比较均在本扩展的范围之外。例如公开用例 test10 的函数签名属于上述范围之外。正式性能用例也不作为本次验收依据。

## 实现

入口 `parseTensor` 复用 2022 词法和 LALR 语法分析。仓颉代码只在这个入口记录 `tensor` 修饰的类型和 `@` 的源码位置，借乘法产生式确定运算树。它保留注释、格式串和换行。源位置把矩阵乘与同优先级的逐元素乘区分开。原有 2022 模式继续按自己的文法工作。

作用域内的张量符号保存基类型、秩和各维长度。检查器先核对每个运算的形状、类型、赋值和下标，再生成普通数组、下标和 while 循环的语法树。逐元素运算按输出下标访问两个操作数。矩阵乘为每个输出元素建立累加器，沿内维依次乘加。先把右侧表达式的结果保存在临时张量，再整体复制到目标，因此 `a = a @ a` 仍从原来的全部元素取值。临时名避开源码中的所有标识符。

降级后的树继续使用本项目原有的名字绑定、静态检查、带类型三地址代码和 RV64 指令选择。示例矩阵内积得到 58、64、139、154。再广播一次返回 1 的函数，得到 59、65、140、155，程序退出码 1 表示函数一共调用了一次。

## 在 101 上复现

~~~bash
cd ~/bianyi/cangjiecode/forth
make build
./sysyc tensor-ast tests/tensor/matrix.sy
./sysyc tensor-ir tests/tensor/matrix.sy
./sysyc tensor-asm tests/tensor/matrix.sy > build/tensor.s
riscv64-linux-gnu-gcc -march=rv64gc -mabi=lp64d -static build/tensor.s course/sylib-mini.c -lm -o build/tensor
qemu-riscv64 build/tensor
echo $?
./sysyc tensor-ir tests/tensor/bad_shape.sy
python3 tests/tensor_extra.py --official
~~~

测试脚本在三种模式下分别编译并执行每个正例，逐一检查标准输出和退出状态。三种模式为可执行 C11 IR、自写 RV64 基线、自主优化后的 RV64。5 个自编正例和 9 个公开正例覆盖了矩形矩阵乘、同一张量同时作为源和目标、广播求值次数、作用域遮蔽、浮点和整型逐元素运算。另测 9 个反例的错误位置，以及 2022 入口拒绝张量语法。逐项结果位于 `logs/tensor.json`。

组委会用例包 SHA-256 为 `b49c7f4496435474d33c6226b355e0e7548b1643a478091a912e6bf5c1864d2f`。`--official` 先校验本地缓存，缺失或损坏时从组委会仓库下载，校验后才替换缓存。也可用 `--official-archive 文件路径` 指定已有的用例包，或省略两个选项只运行项目自带的用例。课程镜像语法 PDF 的 SHA-256 为 `f62615e48239761c2451de800d238860e32cb4b6b5558a5c7a14bfe2614abe61`。

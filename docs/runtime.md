# SysY2022 官方运行库联调

在 101 的 x86_64 Ubuntu 上，以本项目的仓颉编译器生成可执行形式的带类型三地址 IR，再用本机 `cc -std=c11 -O0` 链接组委会的运行库源文件。测例在第 2 行开启计时，第 3 行读取整数，第 4 行通过 `putf` 分别输出整数、字符和浮点数，第 5 行停止计时，最后返回输入的整数。

```sh
python3 tools/check_official_runtime.py
```

当输入为 `7` 时，标准输出为 `n=7 tag=A f=1.500000` 后跟换行，退出状态为 7；标准错误包含 `Timer@0002-0005` 和 `TOTAL`。计时器报告的微秒数随运行环境变化。这个测试同时检查浮点变参提升、两个计时调用的源行号和 Linux 原生链接。

首次运行脚本从[组委会 2022 仓库](https://gitlab.eduxiji.net/csc1/nscscc/compiler2022/-/tree/master/公开样例与运行时库)下载两个固定版本的文件，校验 SHA-256 后缓存至 `build/official-runtime-2022`。后续可使用已校验的缓存离线复现。

| 文件 | Git blob | SHA-256 |
|---|---|---|
| sylib.c | dc3d92c99e3ea623ba859cbeb2d9013367bf5003 | e107cdefe003f1efbff2d62a07da66db4d496d5dd20e46128338ce39c26fba30 |
| sylib.h | de9066babd7c8d54706488ce5dbd274b2885b467 | addec63cea1fd692f1435aa0ced0997c20a8a89029f7d7ae27f8cdbfcf7ed0a6 |

日常课程回归使用发放的 `sylib-mini.c` 对照十个基础 I/O 接口。这个专门的联调测试使用官方运行库提供 `putf`、`_sysy_starttime` 和 `_sysy_stoptime`。本次执行证据对应 x86_64 Linux 主机 ABI。

# Show Conductor Layer

在 PCB 画布中按主键盘的 `1` 到 `9`，只显示从顶面往下数的对应导体层。层号按当前 PCB 的叠层顺序计算，信号层和电源平面都计入层号。介质层不计入层号。

例如，六层板按 `1` 显示顶层，按 `6` 显示底层，按 `7` 到 `9` 时画面保持原样。按 `0` 同时显示全部导体层和板框。

## 加载与使用

统一加载器 `skill_tools_all.il` 会加载本工具，也可在 Allegro 命令行单独加载。

```skill
skill load("C:/User Files/Cadence/Allegro/show_conductor_layer/show_conductor_layer.il")
```

命令行支持任意有效层号，包括第 10 层及以后。层号 `0` 同时显示全部导体层和板框。

```text
show conductor layer 10
```

## 快捷键配置

以下绑定写在个人 `%HOME%\pcbenv\env` 文件的自动生成区之前。重新启动 Allegro 后生效。

```text
funckey 0 show conductor layer 0
funckey 1 show conductor layer 1
funckey 2 show conductor layer 2
funckey 3 show conductor layer 3
funckey 4 show conductor layer 4
funckey 5 show conductor layer 5
funckey 6 show conductor layer 6
funckey 7 show conductor layer 7
funckey 8 show conductor layer 8
funckey 9 show conductor layer 9
alias ~1 show conductor layer 1
alias ~2 show conductor layer 2
alias ~3 show conductor layer 3
alias ~4 show conductor layer 4
alias ~5 show conductor layer 5
alias ~6 show conductor layer 6
alias ~7 show conductor layer 7
alias ~8 show conductor layer 8
alias ~9 show conductor layer 9
```

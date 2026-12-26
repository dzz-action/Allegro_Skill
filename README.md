# Allegro Skill Tools

面向 **Cadence Allegro PCB Editor** 的一套 SKILL 脚本工具集，用于提升 PCB 版图后期处理的效率：走线间距调整、走线/铜皮切割、器件与文字对齐排列、丝印文字规范、导体层快速切换，以及导出交互式 HTML BOM 辅助焊接。

所有工具都通过统一加载器注册到 `Skill-Tools` 菜单，同时在 Allegro 命令行提供可绑定快捷键的独立命令。

## 功能一览

| 工具目录 | 功能说明 | 菜单入口 | 主命令 |
|---|---|---|---|
| [`skill_tools_all`](skill_tools_all/README.md) | 统一加载器：加载全部工具并注册 `Skill-Tools` 菜单 | — | `esroutes_menu`（刷新菜单） |
| [`equal_space_routes`](equal_space_routes/README.md) | 画一条两点选择线，把穿过的走线按**等中心距**重新分布（支持水平、垂直、平行斜线） | `Skill-Tools > Equal Space Routes...` | `equal space routes` |
| [`edge_space_routes`](edge_space_routes/README.md) | 画一条两点选择线，把穿过的走线按**固定边到边间距**依次排开（默认 12 mil，支持不同线宽） | `Skill-Tools > Edge Space Routes...` | `edge space routes` |
| [`cut_line_copper`](cut_line_copper/README.md) | 画一条两点切割线，切开穿过的可见走线线段和铜皮（铜皮为多边形分割，保留网络信息） | `Skill-Tools > Cut Line/Copper...` | `cut line copper` |
| [`component_align`](component_align/README.md) | 选中器件按左/右/上/下边缘或中心对齐（仅对齐，不均分） | `Skill-Tools > Component Align...` | `component align` |
| [`component_align_distribute`](component_align_distribute/README.md) | 器件对齐 + 等距分布：2 个器件仅对齐，3 个及以上由两端器件定义范围后均分 | `Skill-Tools > Component Align/Distribute...` | `component align distribute` |
| [`component_align_spread`](component_align_spread/README.md) | 器件对齐 + 按目标边到边间距扩散（默认间距 3.0，可在右键菜单切换），避免器件重叠 | `Skill-Tools > Component Align/Spread...` | `component align spread` |
| [`text_align`](text_align/README.md) | 选中文字对象按左/右/上/下边缘或中心对齐（仅对齐） | `Skill-Tools > Text Align...` | `text align` / `TextAlign` |
| [`text_align_spread`](text_align_spread/README.md) | 文字对齐 + 按目标边到边间距扩散（默认间距 0.0，可在右键菜单切换） | `Skill-Tools > Text Align/Spread...` | `text align spread` / `TextAlignSpread` |
| [`text_grid_arrange`](text_grid_arrange/README.md) | 把选中的文字按指定行列数、X/Y 间距排列成网格，可自动把竖排文字转为水平 | `Skill-Tools > Text Grid Arrange...` | `text grid arrange` / `TextGridArrange` |
| [`set_text_size`](set_text_size/README.md) | 应用固定的 Text Block 1~16 尺寸表，并把顶层/底层丝印位号统一改为 Text Block 2 | `Skill-Tools > Set Text Size` | `SetTextSize` |
| [`show_conductor_layer`](show_conductor_layer/README.md) | 按数字键 `1`~`9` 只显示从顶面往下对应序号的导体层，`0` 显示全部导体层和板框 | —（命令/快捷键） | `show conductor layer <n>` |
| [`export_json`](export_json/README.md) | 把 `.brd` 导出为 InteractiveHtmlBom 可用的 JSON，支持 JSON 配置文件（`jsonDecode.il` 为配套解析库） | —（命令行 / 被 `export ibom` 调用） | `exportJson` |
| [`export_interactive_html_bom`](export_interactive_html_bom/README.md) | 一键完成 `exportJson` + 生成交互式 HTML BOM，用于协助插件采购与手工焊接 | `Skill-Tools > Export InteractiveHtmlBom...` | `export ibom` / `exportIbom` |

每个目录下的 `README.md` 都有详细的操作步骤、参数选项、实现说明和排错指南。

## 环境要求

- Windows 版 **Cadence Allegro PCB Editor**（工具基于 `axl*` SKILL API 编写）。
- 仅 `export ibom`（交互式 HTML BOM）需要本机 Python：使用 `export_interactive_html_bom/tools/.venv` 虚拟环境，依赖 `wxPython` 与 `jsonschema`（见 [`export_interactive_html_bom/README_runtime.md`](export_interactive_html_bom/README_runtime.md)）。

## 安装与加载

本工具集的脚本中使用固定路径 `C:/User Files/Cadence/Allegro/...`。请把整个仓库放到该路径下；如果放在其他目录，需要相应修改 `skill_tools_all/skill_tools_all.il`（统一加载器）以及各 `.il` 脚本里引用的路径常量。

1. 克隆或下载本仓库到 `C:\User Files\Cadence\Allegro`：

   ```powershell
   git clone https://github.com/dzz-action/Allegro_Skill.git "C:\User Files\Cadence\Allegro"
   ```

2. 打开 Allegro PCB Editor，在命令行加载统一入口：

   ```skill
   skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
   ```

3. 加载成功后，PCB 编辑器菜单栏会出现 **`Skill-Tools`** 菜单，包含上表列出的全部工具。
   如果菜单没有出现，执行 `esroutes_menu` 重新注册。

4. 如需使用 `export ibom`，请先准备好 Python 运行时（仓库不包含虚拟环境，需在本机生成）：

   ```powershell
   Set-Location -LiteralPath "C:\User Files\Cadence\Allegro\export_interactive_html_bom\tools"
   python -m venv .venv
   .\.venv\Scripts\python.exe -m pip install --upgrade pip setuptools wheel
   .\.venv\Scripts\python.exe -m pip install wxPython jsonschema
   ```

   如果仓库放在了其他目录，请同步修改 `export_interactive_html_bom/export_ibom.il` 中的 `EIB_PYTHON_EXE`、`EIB_GENERATOR` 等路径。

## 使用提示

- 菜单里的 `...` 项目会弹出操作窗体，按窗体提示选择对象、右键 `Done` 执行即可；选择过程中很多工具支持右键菜单直接切换对齐方式或间距档位。
- 每个工具都在 Allegro 命令行注册了独立命令（见上表），可写成快捷键或别名。例如 `alias ca component align`。
- `show_conductor_layer` 需要把 `README.md` 里的 `funckey` / `alias` 绑定写入 `%HOME%\pcbenv\env`，重启 Allegro 生效；在命令行也可直接执行 `show conductor layer 10` 等命令操作第 10 层及以后。
- 涉及移动、切割的批量操作都会包在数据库事务里，但不同版本 Allegro 的撤销栈行为可能不同，批量处理前建议先保存设计或使用版本管理。

## 目录结构

```text
Allegro/
├── component_align/                 # 器件对齐
├── component_align_distribute/      # 器件对齐 / 等距分布
├── component_align_spread/          # 器件对齐 / 按间距扩散
├── cut_line_copper/                 # 走线 / 铜皮切割
├── edge_space_routes/               # 走线边到边等距排列
├── equal_space_routes/              # 走线等中心距分布
├── export_interactive_html_bom/     # 一键导出交互式 HTML BOM
│   └── tools/InteractiveHtmlBom/    # 上游 InteractiveHtmlBom 源码（MIT）
├── export_json/                     # 导出比 iBOM 用的 JSON + jsonDecode 库
├── set_text_size/                   # 文字块尺寸表 / 位号字号统一
├── show_conductor_layer/            # 导体层快速显示
├── skill_tools_all/                 # 统一加载器与 Skill-Tools 菜单
├── text_align/                      # 文字对齐
├── text_align_spread/               # 文字对齐 / 按间距扩散
├── text_grid_arrange/               # 文字网格排列
├── LICENSE                          # MIT 许可证
└── README.md
```

## 第三方组件与致谢

本项目的部分代码基于或包含以下开源项目与资源，在此致谢：

- **[InteractiveHtmlBom](https://github.com/openscopeproject/InteractiveHtmlBom)**（openscopeproject）— MIT License，源码内置于 `export_interactive_html_bom/tools/InteractiveHtmlBom/`，并保留其原始 `LICENSE` 文件。
- **[exportJson](https://github.com/juulsA/exportJson)**（juulsA）— MIT License，`export_json/exportJson.il` 在其基础上适配了本工具集。
- **FanySkill** — `set_text_size/SetTextSize.il` 中的 Text Block 尺寸表数值引用自 `FanySkill/SkillCode/FanySkill_Set_Text.il`。

## 开源协议

本项目采用 [MIT License](LICENSE) 开源。你可以自由使用、修改、分发和再发布，仅需保留版权声明和许可声明。

> 注意：`export_interactive_html_bom/tools/InteractiveHtmlBom/` 目录下的文件仍遵循其自身的 MIT License（版权归 openscopeproject / qu1ck 所有）。

## 免责声明

本工具涉及对 PCB 设计数据库的直接修改（移动器件/文字、切割走线与铜皮等），可能受 Allegro 版本、设计单位、叠层和约束设置影响。请在充分备份、版本可控的前提下使用，并在使用后自行核对设计结果；作者不对因使用本工具造成的数据损坏或设计损失承担责任。
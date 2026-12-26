# Component Align SKILL

`component_align.il` 仅对齐选中的封装器件，不执行均分或扩散。

## 打开方式

- 菜单：`Skill-Tools > Component Align...`
- 主命令：`component align`

也可将下列命令用于快捷键或脚本：

```text
component align left only
component align right only
component align center vertical only
component align top only
component align bottom only
component align center horizontal only
```

## 操作步骤

1. 打开工具并点击一种对齐方式。
2. 选择两个或更多器件；可框选。
3. 右键点击 **Done** 执行。右键菜单也可切换对齐方式。

## 对齐方式

- `Left` / `Right`：按器件左边缘或右边缘对齐。
- `Vert`：按器件 X 中心对齐。
- `Top` / `Bottom`：按器件上边缘或下边缘对齐。
- `Horiz`：按器件 Y 中心对齐。

只有对齐轴会移动；另一轴的原有位置和间距保持不变。工具优先使用 `PACKAGE GEOMETRY/PLACE_BOUND_*` 或 `PART GEOMETRY/PLACE_BOUND_*`，没有时回退到器件整体外框。

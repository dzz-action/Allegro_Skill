# Text Align SKILL

`TextAlign.il` 仅对齐选中的 Allegro 文字对象，不执行均分或扩散。

## 打开方式

- 菜单：`Skill-Tools > Text Align...`
- 主命令：`text align`
- 别名：`TextAlign`

也可使用以下命令绑定快捷键：

```text
text align left only
text align right only
text align center vertical only
text align top only
text align bottom only
text align center horizontal only
```

## 操作步骤

1. 打开工具并选择一种对齐方式。
2. 选择两个或更多文字对象；可框选。
3. 右键点击 **Done** 执行。右键菜单也可切换对齐方式。

## 对齐方式

- `Left` / `Right`：按文字外框左边缘或右边缘对齐。
- `Vert`：按文字外框 X 中心对齐。
- `Top` / `Bottom`：按文字外框上边缘或下边缘对齐。
- `Horiz`：按文字外框 Y 中心对齐。

只有对齐轴会移动；另一轴的原有位置和间距保持不变。文字尺寸以 Allegro 数据库外框为准。

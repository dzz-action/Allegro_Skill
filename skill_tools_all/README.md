# Unified Skill Loader

`skill_tools_all.il` 是本目录的统一加载入口。它依次加载所有面向用户的工具和其导出依赖，并注册 `Skill-Tools` 菜单。

## 加载

在 Allegro PCB Editor 命令行执行：

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

若菜单未刷新，可执行：

```text
esroutes_menu
```

## 已加载内容

- 走线：Equal Space Routes、Edge Space Routes
- 切割：Cut Line/Copper
- 元件：Component Align、Component Align/Distribute、Component Align/Spread
- 文字：Set Text Size、Text Align、Text Align/Spread、Text Grid Arrange
- 显示：[Show Conductor Layer](../show_conductor_layer/README.md)
- 输出：`jsonDecode.il`、`exportJson.il`、`export_ibom.il`

各工具的使用方法请从 [README.md](README.md) 的总览表进入对应说明。

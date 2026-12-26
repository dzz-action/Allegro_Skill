# jsonDecode 支持库

`jsonDecode.il` 为 `exportJson.il` 提供 JSON 配置文件的读取能力，不会创建菜单或注册 Allegro 命令。

## 使用关系

统一加载器已按正确顺序加载它：

```skill
load("C:/User Files/Cadence/Allegro/export_json/jsonDecode.il")
load("C:/User Files/Cadence/Allegro/export_json/exportJson.il")
```

只有在调用 `exportJson` 时传入 `?config "配置文件路径"` 的情况下才需要它。若单独加载 `exportJson.il` 并使用 JSON 配置文件，请先加载 `jsonDecode.il`。

## 接口

```skill
jsonDecode("D:/path/to/config.json")
```

该函数解析 JSON 文件并返回 SKILL table，供导出脚本读取配置。它是内部支持库，通常不需要直接运行。

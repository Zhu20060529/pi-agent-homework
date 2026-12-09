# 任务三：切换模型与思考级别

## 命令

| 操作 | 命令 |
|---|---|
| 模型选择器 | /model 或 Ctrl+L |
| 思考级别 | /thinking 或 Shift+Tab 循环 |
| 查看快捷键 | /hotkeys |

## 实测记录

| 项 | 值 |
|---|---|
| 切换前模型 | `deepseek-flash` |
| 切换后模型 | `deepseek-v4-pro` |
| 切换前思考级别 | `off` |
| 切换后思考级别 | `high` |

可用模型（`pi --list-models`）：

| provider | model | context | max-out | thinking | images |
|---|---|---|---|---|---|
| deepseek | deepseek-flash | 1M | 384K | yes | yes |
| deepseek | deepseek-v4-pro | 1M | 384K | yes | no |

注意：`deepseek-v4-pro` 不支持图片输入，所以任务四的图片测试必须在 `deepseek-flash` 上完成。

命令行等价写法：

```powershell
pi -p "请用一句话解释持续集成" --provider deepseek --model deepseek-v4-pro
pi -p "请用一句话解释持续集成" --provider deepseek --model deepseek-flash --thinking high
```

截图见 [S3](../report/images/03-model-switch.png) 与 [S3](../report/images/03-thinking-level.png)。

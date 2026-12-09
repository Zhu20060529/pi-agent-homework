# 截图清单

按此命名把截图保存到 report/images/ 目录。

| 文件名 | 编号 | 内容要求 |
|---|---|---|
| `01-pi-start.png` | S1 | Pi 已启动，显示版本号与当前工作目录 |
| `02-first-chat.png` | S2 | 配置模型后的第一次会话：提示词 + 回复 + 底部模型名 |
| `03-model-switch.png` | S3a | 模型切换器或切换后底部状态栏显示 deepseek-v4-pro |
| `03-thinking-level.png` | S3b | 思考级别切换前后的状态栏 |
| `04-at-reference.png` | S4 | @ 引用 hello.py 后的提问与回复 |
| `05-image-paste.png` | S5a | 已附加图片的提示、提问与回复 |
| `05-test-image.png` | S5b | 原始测试图片（蓝色方块 + 数字 7） |
| `06-extension.png` | S6 | 插件安装输出、[Extensions] 加载信息与一次功能调用 |
| `07-skill-files.png` | S7a | PPT Skill 目录结构（SKILL.md / LICENSE.txt / scripts） |
| `07-skill-scripts.png` | S7b | scripts 目录内部 |
| `08-skill-discovery.png` | S8a | 启动后资源列表中出现 pptx |
| `08-skill-call.png` | S8b | /skill:pptx 调用与回复 |

## 已完成的实测数据（可对照截图核对）

- Pi 版本 1.8.0，工作目录 `D:\projects\study\pi-test`
- 模型：`deepseek-flash` / `deepseek-v4-pro`，思考级别 off → high
- 「你好」→ 你好！有什么可以帮你的吗？
- @hello.py → 解释 add 函数，输出 5
- 图片 → 蓝色方块 #2563EB，白色数字 7
- 插件 → example.com 标题 Example Domain
- /skill:pptx → 目录 D:/projects/study/.pi/skills/pptx

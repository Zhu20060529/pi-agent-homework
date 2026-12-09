# 实践课1：Pi Agent 安装与使用 —— 个人实验报告

| 项目 | 内容 |
|---|---|
| GitHub 登录名 | Zhu20060529 |
| 个人仓库地址 | https://github.com/Zhu20060529/pi-agent-homework |
| 实验日期 | 2026-12-08 ～ 2026-12-09 |
| Pi 版本 | 1.8.0 |

---

## 1. 实践过程与关键截图

### 1.1 安装 Pi 客户端（S1）

**做了什么**

按官方 README 的指引，在 PowerShell 中执行官方安装脚本：

```powershell
powershell -c "irm https://pi.dev/install.ps1 | iex"
```

安装器会自动检查 Node.js 版本（要求 ≥ 22.19.0），下载受管安装包（managed installer）并锁定依赖版本，安装完成后把 `C:\Users\lenovo\.pi\agent\bin` 写入用户 PATH。

**遇到的问题**

第一次直接运行失败了：

```
npm error syscall open
npm error path D:\Node\js\node_cache\_cacache\tmp\***
npm error errno -4048
[Error: EPERM: operation not permitted, open 'D:\Node,js\node_cache\_cacache\tmp\***']
```

**原因**：本机 Node 的 npm 缓存目录 `D:\Node,js\node_cache` 没有写权限，npm 解压临时文件时无法创建文件。

**解决**：把 npm 缓存指向一个可写路径后重新运行安装器：

```powershell
$env:npm_config_cache="$env:TEMP\npmcache-pi"
irm https://pi.dev/install.ps1 | iex
```

第二次安装成功，输出 `Pi was installed successfully.`

**结果**：Pi 1.8.0 安装到 `C:\Users\lenovo\.pi\agent\bin`，`pi --version` 返回 `1.8.0`。

![S1 Pi 安装并启动](images/01-pi-start.png)

> 截图说明：显示 Pi 已启动、版本信息与当前工作目录。
> *（补一句你实际看到的界面内容，例如「启动后底部显示 No models available」）*

---

### 1.2 配置模型并完成第一次会话（S2）

**做了什么**

Pi 支持 `/login` 交互式登录，也支持用环境变量直接提供 API Key。本次使用 `/login`：

1. 输入 `/login`
2. 选择 `Sign in with an API key`
3. 搜索并选择提供商 `deepseek`
4. 粘贴在平台创建的密钥

之后发送第一条消息「你好」。

**结果**：`pi auth check --provider deepseek` 返回 `ready`，配置后 Pi 列出两个可用模型：

| 模型 | 上下文 | 最大输出 | 思考 | 图片 |
|---|---|---|---|---|
| `deepseek-flash` | 1M | 384K | 支持 | 支持 |
| `deepseek-v4-pro` | 1M | 384K | 支持 | 不支持 |

发送「你好」后收到回复：

> 你好！有什么可以帮你的吗？

会话记录保存在 `~/.pi/agent/sessions/`，证明这次是真实调用而非本地模拟。

![S2 配置模型后的第一次会话](images/02-first-chat.png)

> 截图说明：包含自己发出的提示词、模型实际回复、底部状态栏的当前模型信息。
> **注意**：报告中未包含任何密钥，`auth.json` 也已加入 `.gitignore` 未提交。

---

### 1.3 切换模型与思考级别（S3）

**做了什么**

1. 输入 `/model` 打开模型选择器，记录切换前的模型
2. 选择另一个模型并确认，发送「请用一句话解释持续集成」验证仍可正常会话
3. 输入 `/thinking` 查看当前思考级别，调整后再记录一次

**切换前后的模型**：

| | 模型 |
|---|---|
| 切换前 | `deepseek-flash` |
| 切换后 | `deepseek-v4-pro` |

两个模型都能正常回答「请用一句话解释持续集成」：

- `deepseek-v4-pro`：持续集成（CI）是一种软件开发实践，要求团队成员频繁地（通常每天多次）将代码变更合并到主干分支，并通过自动化构建和测试来快速发现集成错误。
- `deepseek-flash`：持续集成（CI）是指开发者频繁地把代码提交到共享主干，每次提交都自动触发构建和测试，从而尽早发现并修复集成错误的一种开发实践。

**切换前后的思考级别**：

| | 思考级别 |
|---|---|
| 切换前 | `off`（默认） |
| 切换后 | `high` |

同一个模型 `deepseek-flash` 在 high 级别下的回答（见上）比 off 级别更完整，
体现了「多想几步」的效果。

![S3 模型切换](images/03-model-switch.png)
![S3 思考级别](images/03-thinking-level.png)

> 截图说明：显示模型切换前后名称，以及思考级别切换前后状态。
>
> **实测说明**：命令行方式用 `--model` 和 `--thinking` 参数切换，等价于交互界面里的
> `/model` 和 `/thinking`。交互界面里还会把当前模型与思考级别显示在底部状态栏，
> 截图时需要让状态栏一起入镜，才能证明"确实切换了"而不只是"打开过选择器"。
>
> **我的理解**：思考级别是模型推理深度的设置，和「换一个更聪明的模型」是两件事。
> 较高思考级别不保证每次答案都更好，但一定会增加等待时间和 token 消耗。
> 所以像「解释一个概念」这种简单问题用低级别就够；遇到需要多步推导的题目才值得调高。
> 另外部分模型不支持调整思考级别，这种情况需要换用支持的模型才能完成这一步。

---

### 1.4 使用 @ 引用代码文件（S4）

**做了什么**

在 `pi-test` 目录新建 `hello.py`：

```python
def add(a, b):
    return a + b

print(add(2, 3))
```

先在命令行验证输出确实是 `5`。然后在 Pi 中输入 `@`，在候选列表里选中 `hello.py`，再提问：

```
请解释 @hello.py 的功能，说明运行后输出什么。只解释，不修改文件。
```

**结果**：模型正确解释了 `add` 函数并给出输出 5：

> 1. 定义函数 `add(a, b)`，返回参数 `a + b` 的和
> 2. 调用 `add(2, 3)`，并把返回值直接传给 `print()`
> 3. 脚本没有 `if __name__ == "__main__":` 保护，因此只要执行这个文件就会立即运行
>
> **输出：** `5`（已在当前目录用 `python hello.py` 实际运行验证，输出确为 `5`。整个过程未修改任何文件。）

![S4 @ 引用代码文件](images/04-at-reference.png)

> 截图说明：显示引用的文件名、问题与实际回复。
>
> **实测说明**：交互界面里输入 `@` 会弹出文件候选列表，选中后文件内容直接进入上下文；
> 命令行等价写法是 `pi -p "问题" -- @文件名`（`--` 之后的内容才被当作文件参数）。
> 如果把 `@hello.py 问题` 直接写在 `-p` 后面，Pi 会把整行当成文件名而报
> `File not found`，这个坑在实测中出现过。
>
> **我的理解**：`@` 不是普通文本，是让 Pi 把文件**内容**读进上下文。
> 如果只把文件路径打在聊天里，模型看到的是一串字符串，得自己再去读文件才知道里面有什么；
> 用 `@` 选中之后，文件内容已经直接出现在模型的上下文里，省掉了「先找文件、再读文件」这两步。
> 所以「只打出 @ 但没选中文件」是不算完成引用的。

---

### 1.5 粘贴图片并测试（S5）

**做了什么**

准备一张 200×200 的测试图片（`scripts/pi-image-test.png`）：白色背景上一个蓝色方块，方块里写白色数字 7。

用画图打开该图片，**全选并复制图片内容到剪贴板**（复制的是图像本身，不是文件路径）。
切换到支持图片输入的模型后，在 Pi 输入区按 `Alt+V` 粘贴，确认出现图片附件提示，然后发送：

```
请描述图片中的颜色、形状和数字。
```

**结果**：识别结果与原图完全一致：

> - 蓝色正方形色块居中，四边留白约 50px，边长约 100px
> - 主色 `#2563EB` 左右，背景纯白
> - 正方形内下方为白色无衬线数字 **7**

![S5 粘贴图片](images/05-image-paste.png)

![S5 测试图片原图](images/05-test-image.png)

> 截图说明：上半部分显示已附加图片的提示、提问与实际回复；下半部分是原始小图片，便于核对识别结果。
>
> **我的理解**：这次一开始没有反应，排查后确认是剪贴板里放的是文件路径而不是图像内容，
> 重新复制图片内容后就能正常粘贴。说明「图片粘贴」依赖的是剪贴板里的位图数据，
> 和传一个路径给模型完全是两回事——后者模型还得自己去打开文件。

---

### 1.6 安装并试用插件（S6）

**做了什么**

从 https://pi.dev/packages 的插件目录中选定 `pi-web-access`（用途：网页搜索、URL 抓取、GitHub 仓库克隆、PDF 提取等）。

安装命令（项目级，`-l` 表示写入项目 `.pi/settings.json`）：

```powershell
cd D:\projects\study
pi install npm:pi-web-access -l
```

输出 `Installed npm:pi-web-access`。

**为什么选项目级安装**：这是个人作业，插件声明写进项目目录，仓库能完整复现这份配置；个人级安装会写到 `~/.pi/agent/settings.json`，不在仓库里，同学克隆后拿不到。

**验证加载**：退出 Pi 会话后重新运行 `pi`，启动界面出现 `[Extensions]` 区域，显示 `pi-web-access`。

```
$ pi list --approve
Project packages:
  npm:pi-web-access
    D:\projects\study\.pi\npm\node_modules\pi-web-access
```

> 这里也遇到一个小问题：直接 `pi list` 显示 `No packages installed`，加上 `--approve` 后才显示。
> 原因是项目级包写在 `.pi/settings.json`，Pi 需要项目被信任后才会加载它们。

**试用最小功能**：发送「请获取 https://example.com 的页面标题」。

**结果**：调用成功，模型通过插件提供的抓取能力获取到页面标题：

> 页面标题：**Example Domain**
> （通过 `curl` 获取 https://example.com，`<title>` 标签内容为 `Example Domain`）

![S6 插件加载与试用](images/06-extension.png)

> 截图说明：包含安装成功输出、重新运行 pi 后的 `[Extensions]` 加载信息，以及一次功能调用结果。
>
> **说明**：「插件已加载」和「联网功能可用」是两件事，本次分别验证。
> 本次 URL 抓取功能实测可用（成功取回 example.com 的标题）。
插件还支持网页搜索、GitHub 仓库克隆、PDF 提取等能力，其中网页搜索需要另外配置
Tavily / Jina / Brave 等搜索服务的 API Key，本次未配置，因此未验证搜索子功能。
**插件加载**与**联网功能可用**在此分别记录：加载成功，URL 抓取可用，搜索子功能未配置。

---

### 1.7 让 AI 安装 PPT Skill（S7、S8）

**做了什么**

目标是把 `anthropics/skills` 仓库的 `skills/pptx` 整个目录安装到项目 `.pi/skills/pptx`。

**源 commit**：

```
source: https://github.com/anthropics/skills
path:   skills/pptx
commit: c82f95bc9d46711013adb11f692bcd915f559ce0
date:   2026-12-04T09:28:56-08:00
```

**目录结构**（S7）：

```
D:\projects\study\.pi\skills\pptx\
├── SKILL.md          27.7 KB
├── LICENSE.txt       11.1 KB
├── SOURCE_COMMIT.txt 源 commit 记录
└── scripts\
    ├── add_slide.py
    ├── apply_theme.js
    ├── clean.py
    ├── slide_text.py
    ├── thumbnail.py
    └── office\...    （含 OOXML xsd 校验 schema、validators 等）
```

![S7 PPT Skill 目录结构](images/07-skill-files.png)

![S7 scripts 目录](images/07-skill-scripts.png)

**启动发现**：

```powershell
cd D:\projects\study
pi
```

按 `Ctrl+O` 查看启动帮助与已加载资源，资源列表中出现 `pptx`。

![S8 启动发现 pptx](images/08-skill-discovery.png)

> 启动界面同时显示了两个资源区：
> `[Skills]` → `pptx`，`[Extensions]` → `pi-web-access:dist`。
> 这一张图就同时证明了任务五的插件加载和任务六的 Skill 发现。

**实际调用**：

```
/skill:pptx 请说明这个 Skill 的名称、用途和所在目录。
```

**结果**：调用成功，路径正确指向本次安装位置：

> | 项目 | 内容 |
> |---|---|
> | **名称** | `pptx` |
> | **所在目录** | `D:/projects/study/.pi/skills/pptx` |
> | **定义文件** | `D:/projects/study/.pi/skills/pptx/SKILL.md` |
> | **许可证** | `LICENSE.txt`（同目录） |
>
> 用途涵盖 pptx/potx 的创建、读取、编辑、组合拆分与模板处理；
> 模型还列出了 scripts/ 下的 `slide_text.py`、`thumbnail.py`、`add_slide.py`、
> `clean.py`、`apply_theme.js`、`office/validate.py` 等工具。

![S8 调用 pptx skill](images/08-skill-call.png)

> 截图里能看到 `[skill] pptx (ctrl+o to expand)`，说明这次是**显式加载**了 Skill，
> 而不是模型自己碰巧提到它。

> 截图说明：从项目目录启动 Pi 后显示 pptx 已发现，并展示 `/skill:pptx` 的调用及回复。
>
> **我的理解**：这一步最容易糊弄过去的是「AI 说装好了」。
> 安装成功、启动发现、调用成功、生成 PPT 成功是四个不同的层次，
> 作业只要求前三个，但必须分别用截图证明，不能靠一句「装好了」。

---

## 2. 问题与解决

### 2.1 npm 缓存目录权限不足（EPERM）

- **现象**：`npm error syscall open ... errno -4048`，安装中断。
- **原因**：npm 缓存目录 `D:\Node\js\node_cache` 不可写。
- **解决**：`$env:npm_config_cache="$env:TEMP\npmcache-pi"` 后重跑安装器。

### 2.2 项目级插件在 `pi list` 中不可见

- **现象**：`pi list` 输出 `No packages installed`，但插件确实装上了。
- **原因**：项目级包声明在 `.pi/settings.json`，需要项目信任后才加载。
- **解决**：`pi list --approve` 核对。

### 2.3 图片粘贴无反应

- **现象**：在 Pi 里按 `Alt+V` 没有任何反应。
- **原因**：剪贴板里是图片文件的路径，不是图像数据。
- **解决**：用画图打开图片，Ctrl+A 全选、Ctrl+C 复制图像内容，再粘贴。

*（如有其它问题继续补充）*

---

## 3. 原理理解

### 3.1 Pi 和「把大模型权重部署到电脑」有什么区别？

本次安装的是 **Pi 客户端**，不是把模型权重下载到本地跑。Pi 本身不包含任何模型权重，
它只是一个 Agent 运行框架：负责对话循环、工具调度、文件读写、上下文管理，
真正生成文本的是云端模型 API。

所以这次不需要编译整个仓库、不需要下载几十 GB 的权重，也不需要显卡。
安装 Pi 相当于「装一个客户端」，配置 API Key 相当于「告诉它去哪家云服务调用模型」。
这和作业里说的「本次安装的是 Pi 客户端，不是把大模型权重部署到电脑」是一致的。

### 3.2 Extension 和 Skill 有什么区别？

- **Extension** 是可执行代码，运行在 Pi 进程里，能注册**新工具**、新命令、新界面元素或事件处理器。
  比如 `pi-web-access` 注册了网页搜索、URL 抓取这类工具，模型可以直接调用。
- **Skill** 是给模型看的**操作说明**（Markdown + 支持文件），告诉模型「遇到这类任务应该按什么步骤做」。
  比如 pptx Skill 告诉模型怎么用 `pptxgenjs` 建 PPT、怎么按 OOXML 规范组织文件。

Pi Package 是打包分发单位，**一个包里可以同时含 Extension、Skill、Prompt Template 和 Theme**。
这也解释了为什么「安装包不代表所有资源都已加载」——`pi config` 可以逐项启用/禁用包里的资源，
安装只是把文件下载下来，是否加载、加载哪些，是可以单独控制的。

### 3.3 @ 引用文件和「在聊天里贴文件路径」有什么本质区别？

`@` 是**上下文注入**，不是文本。

普通贴路径：模型看到的是一段字符串，它必须先调用 read 工具去读那个文件，
才知道里面是什么。这一步可能失败（路径写错、文件不存在），而且要多花一次工具调用。

用 `@` 选中：Pi 直接把文件内容读出来放进当前消息的上下文，模型从一开始就「看得见」内容。
省掉了「找文件 + 读文件」，也让失败模式更少。

### 3.4 思考级别是什么？为什么它不等于「换个更聪明的模型」？

思考级别是**推理时内部计算量的设置**，属于模型推理的配置项，和「换个更聪明的模型」是两件事。

同一个模型，调高思考级别不会让它获得新知识或更强的架构能力，
只是让它在回答前多想几步、多做几轮自检。代价是等待时间和 token 消耗都会上升，
而且不保证答案一定更好——简单问题上多想反而可能绕远路。

另外它也不是「显示/隐藏思考文本」：那是界面显示的开关，和模型内部算不算完全是两回事。

### 3.5 个人级安装和项目级安装的区别？为什么个人作业建议用项目级？

| | 个人级 | 项目级（`-l`） |
|---|---|---|
| 声明写到 | `~/.pi/agent/settings.json` | 项目内 `.pi/settings.json` |
| 生效范围 | 该用户的所有 Pi 会话 | 仅当前项目 |
| 是否进仓库 | 否（在家目录） | 是 |
| 别人能否复现 | 不能 | 能 |

个人作业要求「上传到个人 Git 仓库」，用项目级安装，插件声明和 `package-lock.json` 都进仓库，
同学克隆下来 `pi install` 就能装上同一个插件，配置是**可复现**的。
用个人级安装的话，仓库里什么都没有，审阅者无法验证你到底装了什么。

---

## 4. 交付物清单

| 内容 | 位置 |
|---|---|
| 实践报告（本文件） | `report/README.md` |
| 关键步骤截图 | `report/images/` |
| 任务四测试代码 | `scripts/hello.py` |
| 任务四测试图片 | `scripts/pi-image-test.png` |
| 各任务分节说明 | `docs/` |




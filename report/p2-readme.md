# 实践课2：组织建仓与 Pi Agent 源码阅读

| 项目 | 内容 |
|---|---|
| 姓名 | 朱家豪 |
| GitHub 登录名 | Zhu20060529 |
| 小组组织 | astudytissue |
| 小组代码仓库 | https://github.com/astudytissue/pi-hunnu-2026 |
| 个人作业仓库 | https://github.com/Zhu20060529/pi-agent-homework |
| 本人重点分析的模块 | `ai`、`durable`（以及与 `coding-agent` 的衔接） |
| 分析日期 | 2026-12-17 |

---

## 1. 源码获取

### 1.1 小组组织仓库

小组组织 `astudytissue` 已于 2026-11-26 fork 课程仓库，仓库地址：

**https://github.com/astudytissue/pi-hunnu-2026**

- Owner：`astudytissue`（小组组织，非个人账号）
- Fork 来源：`hunnuOpenSourceSoftware2026/pi-hunnu-2026`
- 默认分支：`main`

![小组组织仓库](p2-images/group-repo.png)

> 截图显示：仓库属于小组组织 `astudytissue`，`Public` 公开，`forked from hunnuOpenSourceSoftware2026/pi-hunnu-2026`，默认分支 `main`，共 2 个分支，最新提交 `c3cc916`。

### 1.2 本地 clone 并确认来源与版本

实际 clone 地址（本人执行）：

```
git clone --branch main https://github.com/astudytissue/pi-hunnu-2026.git
```

clone 后执行核对命令，结果如下（S1 截图）：

| 检查项 | 实际输出 |
|---|---|
| 当前目录 | `D:\projects\astudytissue-pi` |
| `git remote -v` | origin → `https://github.com/astudytissue/pi-hunnu-2026.git`（fetch / push） |
| `git branch --show-current` | `main` |
| `git rev-parse HEAD` | `c3cc91632d0a1950fb122605b190233f2aa0006e` |
| `git status --short` | 空（工作区干净） |

![S1 源码来源与版本](p2-images/s1-source-info.png)

> S1 说明：终端显示了当前工作目录、远端地址、分支名、完整提交编号，以及 `git status --short` 无输出。
>
> 注：`Get-Location` 是 PowerShell cmdlet，在 cmd 中需用 `powershell -Command "Get-Location"` 调用，本截图已正确处理。

**实际 clone 地址（Issue 中会以文本形式附上）：**

```
https://github.com/astudytissue/pi-hunnu-2026.git
```

### 1.3 源码目录

仓库根目录下 `packages/` 包含 12 个子模块（比作业表多 1 个 `evals`，说明见下）：

```
packages/
├── agent
├── ai
├── chord
├── codemode
├── coding-agent
├── durable
├── env
├── evals       ← 作业表未列出
├── mcp
├── schema
├── telemetry
└── tui
```

![S2 源码目录](p2-images/s2-source-dir.png)

> `evals` 是私有（`private: true`）的评测模块，没有 `build` 脚本，不参与根目录构建，因此不在作业分析的 11 个模块之列。其余 11 个模块与作业表一致。

---

## 2. 构建顺序分析

### 2.1 根目录 `npm run build`

根 `package.json` 的 `build` 脚本是一行串行命令，**按固定顺序**依次进入 11 个模块目录执行各自的 `build`：

```json
"build": "cd packages/telemetry && npm run build && cd ../schema && npm run build && cd ../chord && npm run build && cd ../tui && npm run build && cd ../codemode && npm run build && cd ../mcp && npm run build && cd ../ai && npm run build && cd ../durable && npm run build && cd ../env && npm run build && cd ../agent && npm run build && cd ../coding-agent && npm run build"
```

所以**构建顺序**是：

```
telemetry → schema → chord → tui → codemode → mcp → ai → durable → env → agent → coding-agent
```

根 `package.json` 还定义了 `build:offline`：顺序与 `build` 相同，只是 `ai` 模块改调 `build:offline`（跳过模型数据联网生成，直接校验并编译）。

### 2.2 各模块 build 做了什么

| 模块 | build 脚本 | 执行内容 | 产物 |
|---|---|---|---|
| `telemetry` | `tsc -p tsconfig.build.json` | 编译 TypeScript 源码 | `dist/` |
| `schema` | `tsc -p tsconfig.build.json` | 编译 TypeScript 源码 | `dist/` |
| `chord` | `tsc -p tsconfig.build.json` | 编译 TypeScript 源码 | `dist/` |
| `tui` | `tsc -p tsconfig.build.json` | 编译 TypeScript 源码 | `dist/` |
| `codemode` | `tsc -p tsconfig.build.json` | 编译 TypeScript 源码 | `dist/` |
| `mcp` | `tsc -p tsconfig.build.json` | 编译 TypeScript 源码 | `dist/` |
| `ai` | `npm run generate-models && npm run build:offline` | 先联网生成模型目录数据，再校验模型数据 + `tsc` 编译 + 复制 provider 数据到 `dist/providers` | `dist/` |
| `durable` | `tsc -p tsconfig.build.json` | 编译 TypeScript 源码 | `dist/` |
| `env` | `tsc -p tsconfig.build.json` | 编译 TypeScript 源码（另有 `build:daemon`：`cargo build` 编译 Rust daemon，非默认 build） | `dist/` |
| `agent` | `tsc -p tsconfig.build.json` | 编译 TypeScript 源码 | `dist/` |
| `coding-agent` | `npm run build:unbundled && node ../../scripts/build-coding-agent-bundle.mjs` | 先编译未打包版本 + 复制资源，再打包 CLI 产物 | `dist/`（含 `dist/cli.js`、`dist/rpc-entry.js` 与 bundle） |

所有模块的 `tsconfig.build.json` 均配置 `rootDir: ./src`、`outDir: ./dist`。

---

## 3. 模块功能与依赖关系分析

### 3.1 模块功能表

| 子文件夹 | 主要功能 | build 执行与生成 | 直接依赖的内部模块 | 依据文件或代码位置 |
|---|---|---|---|---|
| `telemetry` | 与厂商无关的遥测契约（TelemetryContext / TelemetrySpan）、跨进程传播、计数器/直方图等指标 schema；不含导出器 | `tsc -p tsconfig.build.json` → `dist/` | 无 | `packages/telemetry/README.md`、`package.json` |
| `schema` | JSON Schema 构建器与校验器；schema 编译为闭包执行，不用 `eval`，支持 Draft 2020-12/7 | `tsc -p tsconfig.build.json` → `dist/` | 无 | `packages/schema/README.md`、`package.json` |
| `chord` | 跨进程「对象」应用运行时：对象契约、facet、link、文档状态、jobs、插件热重载、HTTP/workers/SQLite 等 | `tsc -p tsconfig.build.json` → `dist/` | `schema`、`telemetry` | `packages/chord/README.md`、`package.json` |
| `tui` | 终端 UI 框架：差分渲染、同步输出（CSI 2026）、组件库、图片协议、自动补全 | `tsc -p tsconfig.build.json` → `dist/` | 无（依赖 `marked` 等外部包） | `packages/tui/README.md`、`package.json` |
| `codemode` | 在 QuickJS（WASI，编译为 WebAssembly）沙箱中运行模型编写的 JS，只能调用注入的工具；不进入 LLM 上下文 | `tsc -p tsconfig.build.json` → `dist/` | 无（依赖 `quickjs-wasi` 外部包） | `packages/codemode/README.md`、`package.json` |
| `mcp` | 独立的 Model Context Protocol 客户端：stdio 和 Streamable HTTP 传输，不依赖官方 MCP SDK | `tsc -p tsconfig.build.json` → `dist/` | 无（依赖 `cross-spawn` 外部包） | `packages/mcp/README.md`、`package.json` |
| `ai` | 统一 LLM API：多提供商目录、自动鉴权解析、token 与费用跟踪、上下文持久化与模型交接；`build` 先联网拉模型数据 | `npm run generate-models && npm run build:offline` → `dist/`（含 `dist/providers` 数据） | `schema`、`telemetry` | `packages/ai/README.md`、`package.json` |
| `durable` | 持久化 Agent harness：对话、模型轮次、工具调用在展示前先提交存储；进程挂掉可恢复重试；实验性 API | `tsc -p tsconfig.build.json` → `dist/` | `chord`、`ai`、`codemode`、`schema`、`telemetry` | `packages/durable/README.md`、`package.json` |
| `env` | `durable` 的远程执行环境：agent 工具在远端（常为 SSH）运行，daemon 用 Rust 编写，本地保留存储与凭据 | `tsc -p tsconfig.build.json` → `dist/`（`build:daemon` 单独编 Rust daemon） | `chord`、`durable` | `packages/env/README.md`、`package.json` |
| `agent` | 有状态 Agent，带工具执行与事件流；建立在 `ai` 之上 | `tsc -p tsconfig.build.json` → `dist/` | `ai`、`schema` | `packages/agent/README.md`、`package.json` |
| `coding-agent` | Pi CLI 编码助手（交互式 TUI、RPC、SDK、CLI 集成、扩展与技能） | `npm run build:unbundled && node ../../scripts/build-coding-agent-bundle.mjs` → `dist/` | `agent`（`pi-agent-core`）、`ai`、`codemode`、`mcp`、`tui` | `packages/coding-agent/README.md`、`package.json` |

### 3.2 模块层级与依赖关系图

箭头方向统一为「**使用方 → 被依赖方**」：

![模块依赖关系图](p2-images/dependency-graph.png)

可编辑图源见 [`report/p2-dependency.mmd`](p2-dependency.mmd)（Mermaid 格式，GitHub 可直接渲染）：

```mermaid
graph TD
    subgraph Base["基础层（无内部依赖）"]
        TELEMETRY["telemetry<br/>遥测契约"]
        SCHEMA["schema<br/>JSON Schema 构建与校验"]
        TUI["tui<br/>终端 UI 框架"]
        CODEMODE["codemode<br/>QuickJS 沙箱"]
        MCP["mcp<br/>MCP 客户端"]
    end

    subgraph Core["核心层"]
        CHORD["chord<br/>跨进程对象运行时"]
        AI["ai<br/>统一 LLM API"]
    end

    subgraph Orch["编排层"]
        DURABLE["durable<br/>持久化 Agent 引擎"]
        AGENT["agent<br/>有状态 Agent 核心"]
    end

    subgraph Env["远端环境层"]
        ENV["env<br/>远程执行环境"]
    end

    subgraph App["应用层"]
        CODING["coding-agent<br/>Pi CLI 编码助手"]
    end

    CHORD --> SCHEMA
    CHORD --> TELEMETRY
    AI --> SCHEMA
    AI --> TELEMETRY
    DURABLE --> CHORD
    DURABLE --> AI
    DURABLE --> CODEMODE
    DURABLE --> SCHEMA
    DURABLE --> TELEMETRY
    ENV --> CHORD
    ENV --> DURABLE
    AGENT --> AI
    AGENT --> SCHEMA
    CODING --> AGENT
    CODING --> AI
    CODING --> CODEMODE
    CODING --> MCP
    CODING --> TUI
```

**层级划分依据**（按依赖图拓扑 + 职责划分）：

| 层级 | 模块 | 依据 |
|---|---|---|
| 基础层 | telemetry、schema、tui、codemode、mcp | `package.json` 的 `dependencies` 中没有任何 `@earendil-works/*` 内部包，可被任意上层直接复用 |
| 核心层 | chord、ai | 只依赖基础层：chord → schema + telemetry；ai → schema + telemetry |
| 编排层 | durable、agent | 依赖核心层：durable → chord + ai + codemode + schema + telemetry；agent → ai + schema |
| 远端环境层 | env | 依赖 chord + durable，把 durable 的执行环境延伸到远端 |
| 应用层 | coding-agent | 依赖 agent、ai、codemode、mcp、tui，聚合为 Pi CLI |

> 本仓库中所有模块的**内部依赖均为 `dependencies`**（必选运行时依赖），`peerDependencies`、`optionalDependencies`、`devDependencies` 中**均无** `@earendil-works/*` 内部包，因此图中不区分可选/开发依赖。

---

## 4. 三个问题的回答

### 4.1 根目录与子模块中的 `npm run build` 分别读取什么配置、执行什么工作？

**根目录**：读取根 `package.json` 的 `build` 脚本（以及 `build:offline`）。它本身不做编译，而是用 `cd packages/<模块> && npm run build` 串行调用 11 个子模块的 build，相当于「编排器」。

**子模块**：读取各自 `package.json` 的 `build` 脚本与 `tsconfig.build.json`（`rootDir: ./src`、`outDir: ./dist`）。大多数模块执行 `tsc -p tsconfig.build.json` 把 TypeScript 编译为 `dist/` 下的 JS 与类型声明；`ai` 额外执行 `generate-models`（联网生成模型目录数据）再编译并复制 provider 数据；`coding-agent` 先 `build:unbundled`（tsc + 复制资源）再执行根目录 `scripts/build-coding-agent-bundle.mjs` 打包成 CLI 产物。

### 4.2 构建顺序和模块依赖有什么关系？相邻构建的模块是否一定互相依赖？

构建顺序大体上是**按依赖关系拓扑排序**：被依赖的模块排在使用方之前，保证使用方能拿到上游的 `dist/`（例如 `agent` 在 `ai` 之后构建，`coding-agent` 在它依赖的 `agent`、`ai`、`codemode`、`mcp`、`tui` 之后构建）。

但**相邻构建的模块不一定互相依赖**。看构建序列中的相邻对：

- `chord → tui`：`tui` 并不依赖 `chord`，两者都只依赖基础层，按顺序相邻只是编排方便；
- `tui → codemode`：互不依赖；
- `codemode → mcp`：互不依赖；
- `schema → chord`、`telemetry → schema`：`telemetry` 与 `schema` 是基础层，互相不依赖，填在前面是为了保证它们先就绪。

原因是这套构建是**线性串行**的，不能表达任意偏序。顺序只要满足「被依赖方在使用方之前」就够，相邻之间是否有依赖没有约束。验证：把序列中所有真实依赖边（如 `durable → ai`、`coding-agent → agent`）对照，依赖方的位置都一定在被依赖方之后；但相邻项并不都对应一条依赖边。

### 4.3 选择一条涉及至少三个模块的依赖路径，说明这些模块如何分工

选路径：**`coding-agent → agent → ai`**（应用 → 编排 → 核心，三模块，链式）。

- **coding-agent（应用层）**：Pi CLI 本体，负责交互式终端界面（通过 tui）、命令与参数解析、扩展/技能加载，把用户请求交给 agent 核心。
- **agent（`@earendil-works/pi-agent-core`，编排层）**：有状态 Agent，维护对话状态，执行模型返回的工具调用并向外发出事件流；它自身不实现具体 LLM 协议，而是调用 `ai`。
- **ai（`@earendil-works/pi-ai`，核心层）**：统一 LLM API，负责多提供商适配、鉴权解析、模型目录、token/费用统计与上下文交接，把 agent 的请求翻译成具体提供商的 API 调用。

分工一句话：**coding-agent 负责「交互与扩展」→ agent 负责「有状态循环与工具执行」→ ai 负责「对接各家大模型」**。上游不关心下游用哪家模型，下游也不关心谁调它；中间通过 `@earendil-works/pi-ai` 的公开类型契约衔接。

---

## 5. 截图与图源清单

| 文件 | 说明 |
|---|---|
| `p2-images/s1-source-info.png` | S1：当前目录、git remote、分支、完整提交、status |
| `p2-images/s2-source-dir.png` | S2：`packages/` 下 12 个模块目录 |
| `p2-images/group-repo.png` | 小组组织仓库页面：归属、Public、fork 来源、默认分支 |
| `p2-images/dependency-graph.png` | 模块依赖关系图（PNG，浏览器可读） |
| `p2-images/dependency-graph.svg` | 依赖关系图（SVG，矢量可读） |
| `p2-dependency.mmd` | 依赖关系图的可编辑图源（Mermaid） |

> 依赖图由 Mermaid 源码经 kroki 渲染为 SVG，再转 PNG；图源与图片内容一致。

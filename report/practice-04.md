# 实践课 4：Pi Agent 的模型调用与运行流程

| 项目 | 内容 |
|---|---|
| 姓名 | 朱家豪 |
| GitHub 登录名 | Zhu20060529 |
| 小组仓库 | https://github.com/astudytissue/pi-hunnu-2026 |
| 工作目录 | `D:\projects\astudytissue-pi`（`main` 分支） |
| 环境 | Node v24.18.0 / Pi 1.5.2 |
| 日期 | 2026-12-19 |

---

## 1. 源码修改

打开 `packages/agent/src/agent-loop.ts`，加了两行 `console.error` 日志（搜索对应语句）：

### 1.1 模型调用前（原第 412 行上方）

```ts
	console.error("[P4] Agent 即将请求模型"); // 新增
	const response = await streamFunction(config.model, llmContext, {
```

![S1 agent-loop.ts 第413行：模型调用前日志](p4-images/s1-src-log-request.png)

> 显示文件名、行号 413，以及下方紧跟的 `const response = await streamFunction(...)`。

### 1.2 工具结果加入上下文后（原第 284 行下方）

```ts
				for (const result of toolResults) {
					currentContext.messages.push(result);
					console.error("[P4] 工具结果已加入上下文"); // 新增
					newMessages.push(result);
				}
```

![S2 agent-loop.ts 第285行：工具结果加入上下文日志](p4-images/s1-src-log-push.png)

> 显示 for 循环、`currentContext.messages.push(result);` 和紧接着的 `[P4] 工具结果已加入上下文`。

**代码差异**（`git diff`）：

```diff
@@ -282,6 +282,7 @@ async function runLoop(
 }
 for (const result of toolResults) {
     currentContext.messages.push(result);
+    console.error("[P4] 工具结果已加入上下文"); // 新增
     newMessages.push(result);
 }
@@ -409,6 +410,7 @@ async function streamAssistantResponse(
     (config.getApiKey ? await config.getApiKey(config.model.provider) : undefined) || config.apiKey;
 
+    console.error("[P4] Agent 即将请求模型"); // 新增
     const response = await streamFunction(config.model, llmContext, {
```

---

## 2. 重新编译并启动

### 2.1 编译

在仓库根目录 `D:\projects\astudytissue-pi` 执行 `npm run build`。

> 说明：直接 `npm run build` 时，`packages/ai` 的 `generate-models` 需要联网拉取模型目录数据，本机网络访问 models.dev 超时导致失败（`ECONNRESET`）。本机已有校验通过的模型数据（实践课 3 通过 npm 发布包补齐，`check:model-data` 输出 `Generated model data is valid.`），因此使用 `npm run build:offline` 完成构建，退出码 0：

```
Built packages\coding-agent\dist\bundle (84 files, 9.3 MiB)
BUILD_EXIT_CODE=0
```

![S3 构建结束输出与退出码](p4-images/s3-build.png)

> 同时单独执行 `npm --prefix packages/agent run build` 验证过：`packages/agent/dist/agent-loop.js` 中已包含两处 `[P4]` 日志（第 175 行、277 行）。

### 2.2 启动

```powershell
node .\packages\coding-agent\dist\cli.js
```

![S4 启动入口](p4-images/s4-start.png)

交互界面成功打开（Pi v1.5.2）。

> 说明：本次实验环境里的 TUI（`--tui-mode regular`/默认）中，`console.error` 写到 stderr 的 `[P4]` 日志会被 TUI 界面覆盖、无法在界面里稳定看到；
> 为了完整记录两类日志，我在同一构建产物上额外用 `-p`（非交互，print 模式）跑了两条指令，stderr 与 stdout 合并输出，能完整看到 `[P4]` 日志与最终回复（见下）。`-p` 模式走的是同一份 `packages/agent/dist` 代码路径。

---

## 3. 运行流程对比

测试文件 `practice4.txt`（仓库根目录）内容为：

```
Zhu20060529-P4-2026
```

### 会话 A：直接问答

**输入指令**：

```text
请直接用一句话解释什么是 Git 分支。
```

**实际输出**：

```text
[P4] Agent 即将请求模型
Git 分支本质上是一条指向某次提交的、可移动的轻量指针，让你能从同一提交历史中分出一条独立线路来开发新功能或修复问题，而不影响其他分支。
```

**分析**：
- 是否调用工具：**否**（只出现了一条「即将请求模型」，没有「工具结果已加入上下文」日志）
- 进入 **1 轮**模型调用
- 实验代号与 practice4.txt 无关，说明模型没有读取文件就回答了

![S5 会话 A：直接问答](p4-images/s5-session-a.png)

### 会话 B：读取文件

**输入指令**：

```text
请用 read 工具读取当前目录的 practice4.txt，并告诉我文件中的实验代号。
```

**实际输出**：

```text
[P4] Agent 即将请求模型
[P4] 工具结果已加入上下文
[P4] Agent 即将请求模型
文件中的实验代号是 `Zhu20060529-P4-2026`。
```

**分析**：
- 是否调用工具：**是**，`read` 工具读取了 `practice4.txt`
- 日志顺序：**模型请求 → 工具结果加入上下文 → 再次模型请求 → 最终回复**
- 进入 **2 轮**模型调用
- 模型读到了文件中的自己的实验代号 `Zhu20060529-P4-2026`，并把它回答出来

![S6 会话 B：读取文件](p4-images/s6-session-b.png)

### 谁实际读了文件？下一轮模型请求多带了什么？

- **谁读的文件**：是 **Pi Agent 的 `read` 工具**（由 `coding-agent` 注册、`agent` 循环执行）。模型自己只说了一句话「I need to read the practice4.txt file ...」并发起了一个 `read` 工具调用，然后工具在本地读取了 `practice4.txt`。
- **下一轮模型请求多带了什么**：`Agent` 循环把 `read` 工具的结果（`ToolResultMessage`，内容包含文件正文 `Zhu20060529-P4-2026`）通过 `currentContext.messages.push(result)` 加入了上下文，所以**第二次请求模型的上下文里多了这条工具结果消息**。这样模型才能在第二轮回答说出文件里的实验代号。
- 日志也说明了这一点：`工具结果已加入上下文` 紧接在下一条 `Agent 即将请求模型` 之前，说明下一轮请求是在把工具结果塞入上下文之后才发出的。

### 用简图标出 coding-agent、agent、ai 和远程模型服务

```
┌──────────────────┐
│   coding-agent   │  Pi CLI：启动、加载扩展、TUI 展示
└────────┬─────────┘
         │ 调用
         ▼
┌──────────────────┐
│      agent       │  有状态 Agent 循环（agent-loop.ts）
│  runLoop /       │  ── 请求模型前打印 [P4]
│  streamAssistant │  ── 工具结果加入上下文后打印 [P4]
│  Response        │  ── 执行 read/edit/write 等工具
└───────┬──────────┘
        │ streamFunction(...)
        ▼
┌──────────────────┐
│        ai        │  统一 LLM API：提供商/模型、鉴权、流式响应
└────────┬─────────┘
         │ HTTPS 请求
         ▼
┌──────────────────┐
│  远程模型服务     │  如 DeepSeek / Anthropic 等
└──────────────────┘
```

流程：`coding-agent` 收集用户输入并启动 agent 循环；`agent` 调 `ai` 的 `streamFunction` 请求远程模型；模型返回 `toolCall` 时，`agent` 执行工具（如 `read`），把工具结果加入上下文，再发起下一次模型请求；最后把模型回复显示给用户。

---

## 4. 附件

| 文件 | 说明 |
|---|---|
| `p4-images/s1-src-log-request.png` | S1：agent-loop.ts 模型调用前日志（第 413 行） |
| `p4-images/s1-src-log-push.png` | S2：agent-loop.ts 工具结果日志（第 285 行） |
| `p4-images/s3-build.png` | S3：构建结束输出与 `BUILD_EXIT_CODE=0` |
| `p4-images/s4-start.png` | S4：`node .\packages\coding-agent\dist\cli.js` 启动成功 |
| `p4-images/s5-session-a.png` | S5：会话 A 指令 + 回复 + `[P4]` 日志 |
| `p4-images/s6-session-b.png` | S6：会话 B 的读取记录、实验代号、完整 `[P4]` 日志 |
| `p4-images/session-a-run.txt` | 会话 A 原始输出文本 |
| `p4-images/session-b-run.txt` | 会话 B 原始输出文本 |

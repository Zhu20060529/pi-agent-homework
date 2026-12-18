# 实践课7：Pi Agent 小组协作开发（任务 #5：回归验证与运行说明）

| 项目 | 内容 |
|---|---|
| 姓名 | 朱家豪 |
| GitHub 登录名 | Zhu20060529 |
| 组号 | 第 6 组 |
| 小组仓库 | https://github.com/astudytissue/pi-hunnu-2026 |
| 需求 Issue | https://github.com/astudytissue/pi-hunnu-2026/issues/2 |
| 任务 Issue | https://github.com/astudytissue/pi-hunnu-2026/issues/5 |
| PR | https://github.com/astudytissue/pi-hunnu-2026/pull/1 |
| Project 看板 | https://github.com/orgs/astudytissue/projects/1 |
| 验证分支 / 提交 | `feat/session-files-zhoujiahao` @ `6e9bd5e2d` |
| 环境 | Windows / Node v24.18.0 / Pi 1.5.2 |
| 启动命令 | `node .\packages\coding-agent\dist\cli.js --tui-mode regular` |

---

## 一、回归验证记录

### 验证前提

1. 拉取 PR 分支并确认扩展文件存在：
   ```powershell
   git fetch origin
   git checkout feat/session-files-zhoujiahao
   Test-Path .\.pi\extensions\session-files.ts   # → True
   ```
2. 从仓库根目录启动课程版 Pi（使用已构建产物 `dist/cli.js`）：
   ```powershell
   node .\packages\coding-agent\dist\cli.js --tui-mode regular
   ```
3. 启动界面 `[Extensions]` 中可见 **`session-files.ts`**（同时有仓库自带的 import-repro.ts、prompt-url-widget.ts、redraws.ts、tps.ts）。

![启动界面：Extensions 含 session-files.ts](p7-images/p7-start.png)

### 回归 1：`/session` 统计不受 `/session-files` 影响

操作：在同一个会话中先运行 `/session`，记录 `Messages`、`Tools`、`Tokens`、`Cost`；运行 `/session-files`；再运行 `/session` 对比。

| 指标 | 运行 `/session-files` 前 | 运行后 |
|---|---|---|
| Messages Total | 3 | 3 |
| User | 1 | 1 |
| Assistant | 1 | 1 |
| Tools calls / results | 0 / 0 | 0 / 0 |
| Tokens Input | 5,299 | 5,299 |
| Tokens Output | 2 | 2 |
| Tokens Total | 5,301 | 5,301 |

**结论：完全一致，无回归。** `/session-files` 只读取会话树中的工具调用记录做统计，不调用模型、不追加会话条目。

> 说明：会话内容为一次简单问答（`Say hello in one word.` → `Hello`），期间无文件操作，所以 `/session-files` 显示空提示，这是预期行为。

![/session 统计（前）](p7-images/p7-session-before.png)

![/session-files 运行后的 /session 统计](p7-images/p7-session-files-after.png)

### 回归 2：`/session-files` 不修改工作区文件

操作：空会话运行 `/session-files`，检查命令执行前后 `git status --short` 的输出。

- 执行前：`git status --short` 输出为空
- 执行后：`git status --short` 输出为空
- 两次输出一致，命令未写入任何工作区文件。

**结论：通过，无回归。**

### 回归 3：`/export` 仍可用

操作：在含一次对话的会话中执行：

```text
/export p7-regression-export.html
```

结果：
- Pi 显示 `Session exported to: p7-regression-export.html`
- PowerShell 检查：
  - `Test-Path .\p7-regression-export.html` → `True`
  - 文件大小 **342,386 字节**（> 0）
  - 文件内容为 HTML（`<!DOCTYPE html>` / `<title>Session Export</title>`）
- 验证完成后按说明删除，不提交。

![/export 成功生成 HTML](p7-images/p7-export.png)

> 备注：最初在**空会话**中执行 `/export` 时，Pi 提示
> `Error: Failed to export session: Nothing to export yet - start a conversation first`，
> 说明 `/export` 需要会话中至少有对话内容；对话后再执行即成功。这不是 `/session-files` 引起的，属于 `/export` 的既有行为。

**结论：通过，无回归。**

### 回归 4：空会话的 `/session-files` 行为

操作：新启动 Pi（空会话）→ 直接执行 `/session-files`。

实际输出：
```text
No successful read/edit/write file operations in this session branch.
```
**结论：通过**（与扩展说明一致）。

![空会话 /session-files 输出](p7-images/p7-session-files-empty.png)

### 回归验证总结

| 用例 | 预期 | 实际 | 结论 |
|---|---|---|---|
| `/session` 统计前后一致 | 不变 | Messages 3/1/1，Tools 0/0，Tokens 5299/2/5301 前后一致 | 通过 |
| 工作区文件不被修改 | `git status` 前后一致 | 前后均为空 | 通过 |
| `/export` 仍可用 | 生成非空 HTML | 生成 342,386 字节 HTML | 通过 |
| 空会话 `/session-files` | 空会话提示 | 符合预期 | 通过 |

**总体结论：未见回归。**

---

## 二、运行说明

### 1. 获取代码

```powershell
git clone https://github.com/astudytissue/pi-hunnu-2026.git
cd pi-hunnu-2026
git checkout main                      # PR 合并前验证时用 feat/session-files-zhoujiahao
```

### 2. 环境与首次构建

- 环境：Node.js >= 22.19（本次实测 Node v24.18.0）
- 首次安装与构建：
  ```powershell
  npm install --ignore-scripts
  npm run build          # 已有模型目录数据时可用 npm run build:offline
  ```
  > 若 `npm run build` 在 `packages/ai` 的 `generate-models` 阶段因外网模型目录源超时失败，
  > 可从 npm 发布的 `@earendil-works/pi-ai@1.5.2` 中把 `dist/providers/data/*` 复制到仓库
  > `packages/ai/src/providers/data/` 后执行 `npm run build:offline`（本次实践 3 实际使用的方式）。

### 3. 启动课程版 Pi

在仓库根目录：

```powershell
node .\packages\coding-agent\dist\cli.js --tui-mode regular
```

也可以使用源码入口：`.\pi-test.bat`（等价于 `packages/coding-agent/src/cli.ts`）。

### 4. 项目级扩展的加载

首次启动如提示 **Trust project**，选择信任——项目级 `.pi/extensions` 才会加载。
启动信息 `[Extensions]` 中应出现 `session-files.ts`。

### 5. 使用 `/session-files`

在会话中输入：

```text
/session-files
```

- 空会话或没有成功文件操作时显示：
  `No successful read/edit/write file operations in this session branch.`
- 成功执行 `read` / `edit` / `write` 后，按规范化文件路径汇总并显示操作次数，例如：
  ```text
  Files touched in this session branch (1):
  demo.txt — read×1, edit×1
  ```

### 6. 只读特性

该命令只读取当前会话分支的记录并汇总显示：
- 不调用模型；
- 不向会话日志追加任何条目；
- 不修改磁盘上的工作区文件。

---

## 三、在 PR 中的评审

已在 PR #1 提交评审，结论为「未见回归，建议合入」。

---

## 四、截图清单

| 文件 | 说明 |
|---|---|
| `p7-images/p7-start.png` | 启动界面：`[Extensions]` 含 `session-files.ts` |
| `p7-images/p7-session-before.png` | `/session` 统计（运行 `/session-files` 前） |
| `p7-images/p7-session-files-after.png` | `/session-files` 运行后的 `/session` 统计（与上图一致） |
| `p7-images/p7-export.png` | `/export` 成功生成 HTML |
| `p7-images/p7-session-files-empty.png` | 空会话 `/session-files` 输出 |

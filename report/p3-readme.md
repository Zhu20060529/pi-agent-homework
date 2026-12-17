# 实践课3：Pi Agent 源码安装与编译

| 项目 | 内容 |
|---|---|
| 姓名 | 朱家豪 |
| GitHub 登录名 | Zhu20060529 |
| 小组组织 | astudytissue |
| 小组代码仓库 | https://github.com/astudytissue/pi-hunnu-2026 |
| 本地仓库目录 | `D:\projects\astudytissue-pi` |
| 分支 / 提交 | `main` / `c3cc91632d0a1950fb122605b190233f2aa0006e` |
| 分析日期 | 2026-12-17 |

---

## 1. 实验准备（任务一）

打开 PowerShell / cmd 检查开发工具版本，结果如下（S1 截图）：

| 工具 | 实际版本 | 要求 / 说明 |
|---|---|---|
| Node.js | `v24.18.0` | 根 `package.json` 的 `engines.node` 要求 `>=22.19.0`，满足；本次使用 Node.js 24 LTS |
| npm | `11.16.0` | 随 Node.js 安装的 npm |
| Git for Windows | `2.55.0.windows.2` | 提供 Git 与 Git Bash |
| 文本编辑器 | 终端 / 编辑器 | 可使用 VS Code |

![S1 环境版本与源码信息](p3-images/s1-env-version.png)

---

## 2. 下载与核对课程仓库源码（任务二）

使用小组组织 `astudytissue` 内的 fork 仓库（非教师原仓库）：

```powershell
git clone --branch main https://github.com/astudytissue/pi-hunnu-2026.git
```

核对结果（与 S1 截图同屏显示）：

| 检查项 | 实际输出 |
|---|---|
| 工作目录 | `D:\projects\astudytissue-pi` |
| `git remote -v` | origin → `https://github.com/astudytissue/pi-hunnu-2026.git` |
| `git branch --show-current` | `main` |
| `git rev-parse HEAD` | `c3cc91632d0a1950fb122605b190233f2aa0006e` |
| `git status --short` | 空（干净） |

说明：本次克隆的是小组组织内的仓库（任务二要求点）；`origin` 指向 `astudytissue/pi-hunnu-2026`，上游是教师组织 `hunnuOpenSourceSoftware2026/pi-hunnu-2026`。

---

## 3. 阅读配置，确认安装与编译的依据（任务三）

### 3.1 观察到的关键配置

- `README.md` → `Development` 章节提供：
  - `npm install --ignore-scripts`（安装依赖，跳过生命周期脚本）
  - `npm run build`（联网刷新模型数据，再构建全部包）
  - `npm run build:offline`（复用已有模型数据，离线重新构建）
  - `npm run check`、`./test.sh`、`./pi-test.sh`
- 根 `package.json`：
  - `"engines": { "node": ">=22.19.0" }`
  - `workspaces: ["packages/*", "apps/*", ...]` —— 使用 npm workspaces 管理多包
  - `scripts.build` 是**串行 `cd` 进入 11 个子包**的编排命令（详见下一节）
  - `devDependencies`：`@biomejs/biome`、`esbuild`、`typescript`、`husky`、`pnpm`、`yaml` 等
- `package-lock.json`：锁定依赖版本与依赖关系
- `packages/`：12 个子包（比作业表多 `evals`）
- `packages/coding-agent/package.json`：`bin.pi = dist/bundle/cli.js`，`build` 依次执行 `build:unbundled` → `build-coding-agent-bundle.mjs`

### 3.2 `scripts.build` 的实际定义（S3 截图）

```
cd packages/telemetry && npm run build && cd ../schema && npm run build && cd ../chord && ...
```

`&&` 表示前一步成功才继续；命令会依次进入每个子包执行各自的 `npm run build`。

![S3 engines 与 scripts.build 配置](p3-images/s3-config.png)

### 3.3 用自己的话回答

**Node.js 版本要求在哪里？**
在根 `package.json` 的 `engines.node` 字段：`>=22.19.0`。这是本机实际读取到的值，不是根据截图推测的。根项目最低版本不代表每个工作区依赖也一样；本仓库 `main` 分支下各依赖的要求在 `npm install` 日志中表现良好（无 `EBADENGINE`），本次使用 Node.js v24.18.0 高于所有要求。

**`npm run build` 实际从哪里读取命令？**
从**根 `package.json` 的 `scripts.build`**。npm 读取该字段后按定义执行：它本身不做编译，而是用 `cd packages/<模块> && npm run build` 逐个调用 11 个子模块自己的 `build` 脚本；子模块的 `build` 又来自各自 `package.json` 的 `scripts`（多数是 `tsc -p tsconfig.build.json`）。所以形成「根 build → 子包 build → tsc / 打包脚本」的调用链，不是 npm 对所有项目执行同一套编译。

---

## 4. 安装项目依赖（任务四）

在仓库根目录执行：

```powershell
npm install --ignore-scripts
```

**命令作用：**

- 根据 `package.json` 和 `package-lock.json` 解析依赖、下载并安装对应版本（锁文件与声明一致时使用锁定版本）
- 生成本地 `node_modules`，并把 workspaces 里的本地包进行关联（软链到根 `node_modules`）
- 安装编译器、打包工具等开发依赖（如 TypeScript、esbuild、Biome）
- `--ignore-scripts` 跳过安装阶段的自动生命周期脚本（`postinstall` / `prepare` 等），不影响后续主动执行 `npm run build`
- 没有 `-g`：装的是当前项目依赖，不会把本地修改后的 Pi 装成全局 `pi`

**本机实际结果**（第一次安装）：耗时约 4 分钟，退出码 `0`，`added 333 packages, and audited 356 packages`。

![S4 依赖安装结果](p3-images/s4-install.png)

**关于警告的区分：**

| 类型 | 本次出现 | 性质 |
|---|---|---|
| 错误（会导致失败） | 无 | 退出码 0，安装成功 |
| `npm warn Unknown project config "min-release-age-exclude"` | 有 | npm 11 不理解这个项目配置项，只是提示将来会失效，不影响本次安装 |
| `deprecated`（prebuild-install、node-domexception 等） | 有 | 依赖包已弃用/不再维护提示，不等于安装失败 |
| `vulnerabilities` | 有（8 个：1 moderate / 5 high / 2 critical） | 依赖树审计结果。**没有执行 `npm audit fix --force`**，因为它可能改动课程依赖版本 |

> 本次安装未出现 `EBADENGINE`（Node.js 版本满足所有包的要求）。漏洞数字随 npm 审计数据库更新会变化；这里按当次实际输出记录，未根据其数值判断构建成败。

---

## 5. 本地编译与构建产物验证（任务五）

### 5.1 首次构建遇到的问题与解决（重点）

**现象**：在仓库根目录执行 `npm run build`，3.5 分钟后失败，退出码 1。日志（节选）：

```
Failed to fetch Radius models: [TypeError: fetch failed] {
  [cause]: ConnectTimeoutError: Connect Timeout Error ...
}
npm error Lifecycle script `generate-models` failed with error:
npm error code 1
npm error command C:\Windows\system32\cmd.exe /d /s /c node catalog/generate.ts --strict
npm error Lifecycle script `build` failed with error:
```

**原因分析**（逐步排查）：

1. `npm run build` 顺序进入子包。前 6 个（telemetry/schema/chord/tui/codemode/mcp）都构建成功，卡在 `packages/ai` 的 `build`：`generate-models`（`node catalog/generate.ts --strict`）要联网拉取多个模型目录源，在 `--strict` 模式下任何一个源失败都会中止。
2. 实测各源网络：
   - ✅ OpenRouter、Vercel AI Gateway、NVIDIA NIM 可通
   - ❌ `https://models.dev/api.json`（实际代码 URL 为 `https://models.dev/experimental/v2.0/api.json`）**实测超时**；curl 测速显示 20 秒只下载了 33KB（总 7MB），约 1.6KB/s，Node 的 fetch 默认超时 10 秒，所以必然失败
   - ❌ Radius 网关 `radius.pi.dev` 不可达（Cloudflare IP 连接超时）
3. 仓库自带 `package.json` 中还有 `build:offline`，它跳过联网生成、复用已有模型数据；但仓库是干净 clone，`packages/ai/src/providers/data` 被 `.gitignore` 忽略，**本地没有已生成的模型数据**，直接 `build:offline` 报 `Model data is missing or stale`。

**解决过程**：

- 尝试 `generate.ts` 非 `--strict` 模式：但因 `models.dev` 是必需数据源仍长时间挂起（等待超时），放弃；
- 尝试从 models.dev 官方镜像/代理（ghproxy、jsdelivr）获取：均不可达或超时；
- **最终方案**：发现 npm 上发布的 `@earendil-works/pi-ai@1.5.2` 包（tarball 4.5MB / 886 文件）的 `dist/providers/data` 包含了官方构建好的模型数据（43 个 provider JSON + `.manifest.json`）。下载该发布包，把 `dist/providers/data/*` 复制到本仓库 `packages/ai/src/providers/data/`，然后运行 `check:model-data` 校验：
  ```
  Generated model data is valid.   (退出码 0)
  ```
- 之后执行 `npm run build:offline`，1.33 分钟后**成功，退出码 0**：
  ```
  Built packages\coding-agent\dist\bundle (84 files, 9.3 MiB)
  ```

> 说明：模型数据是**模型目录/能力配置数据**，不是大模型权重；本次解决只是补上了构建所需的配置文件，与模型推理无关。

### 5.2 构建产物与运行验证（S5 截图）

```powershell
Test-Path .\packages\coding-agent\dist\bundle\cli.js
node .\packages\coding-agent\dist\bundle\cli.js --version
```

| 检查项 | 实际结果 |
|---|---|
| `Test-Path` 入口文件 | `True` |
| `node dist/bundle/cli.js --version` | `1.5.2` |
| `.\pi-test.bat --version`（源码入口） | `1.5.2` |
| `packages/coding-agent/package.json` 版本 | `1.5.2` |

![S5 构建结束输出与退出码](p3-images/s5-build-end.png)

![S5 构建产物检查与版本](p3-images/s5-verify.png)

- `dist/bundle` 是构建产物（84 个文件，9.3 MiB），由 `build-coding-agent-bundle.mjs` 打包生成；
- 以后修改程序应该改 `src` 下的源码再重新构建；直接改 `dist` 会在下次构建时被覆盖。

---

## 6. 启动本地源码版本并完成一次会话（任务六）

### 6.1 源码入口验证

在仓库根目录：

```powershell
.\pi-test.bat --version
```

输出 `1.5.2`。`pi-test.bat` 调用 `pi-test.ps1`，由 Node 加载源码解析器并运行 `packages/coding-agent/src/cli.ts`（源码入口，不是 `dist`）。

### 6.2 交互式启动

```powershell
.\pi-test.bat
```

首次在新的项目目录运行会弹出 **Trust project folder?** 提示（信任后才加载 `.pi` 设置与资源），选择 Trust 后进入主界面：显示 Pi v1.5.2，加载了 `[Context] AGENTS.md`、`[Skills] add-llm-provider, github-work, interactive-testing, release`、`[Prompts] /cl /deslop /dup /is /pr /sa /wr`、`[Extensions] import-repro.ts, prompt-url-widget.ts, redraws.ts, tps.ts`。

![S6 Trust project folder 提示](p3-images/s6-source-interactive.png)

![S6 本地源码 Pi 交互界面](p3-images/s6-source-session.png)

### 6.3 用本地源码完成一次会话

由于自动截图环境无法可靠地向交互式 TUI 输入中文，实际验证使用了同一源码入口的 `-p`（非交互）模式，仍走 `packages/coding-agent/src/cli.ts` 源码：

```powershell
.\pi-test.bat -p "请用一句话说明源码和编译产物的区别。只回答问题，不修改文件。" --provider deepseek --model deepseek-flash
```

实际收到的模型回复：

> 源码是人写的、可读的原始程序文本；编译产物是程序处理后生成的、面向机器执行的文件（如二进制、字节码、打包后的文件）。

退出码 `0`。

![S6 源码入口提问与模型回复](p3-images/s6-source-run.png)

> 这次复用了第一次实践课配置在 `~/.pi/agent` 的 DeepSeek 凭据（无需重新 `/login`）。运行的是本地源码（`pi-test.bat` 指向 `src/cli.ts`），不是全局安装的 `pi`。

### 6.4 回答报告问题

**本次如何确保运行的是本地源码？**
- 使用 `.\pi-test.bat` / 直接调用 `packages/coding-agent/src/cli.ts` 作为入口；
- `--version` 输出 `1.5.2` 与仓库源码版本 `package.json` 一致；
- 不是用第一次实践课安装的全局 `pi`（全局版也是 1.5.2，但 `pi` 命令指向 `.pi/agent/bin`，不是仓库的 `src`）；
- 交互界面启动时加载的是仓库里的 `AGENTS.md`、`[Skills]`、`[Extensions] .ts` 等本地资源，可证明是源码目录上下文。

**源码入口与 `dist/bundle/cli.js` 入口分别适合什么场景？**
- **源码入口（`pi-test.bat`）**：开发调试时使用，直接运行 `src/cli.ts`，不需要先构建，改动代码后立即可测；但启动会经过 TS 源码解析，速度略慢；
- **`dist/bundle/cli.js` 入口**：验证构建产物或发布/部署时使用，是打包后的独立 bundle，启动更快、不依赖完整源码树。本次两条入口都运行验证过，版本一致。

---

## 7. 截图与产物清单

| 文件 | 说明 |
|---|---|
| `p3-images/s1-env-version.png` | S1 环境版本 + S2 源码来源信息 |
| `p3-images/s3-config.png` | S3 `engines.node` 与 `scripts.build` 定义 |
| `p3-images/s4-install.png` | S4 `npm install --ignore-scripts` 结果（退出码 0） |
| `p3-images/s5-build-end.png` | S5 构建结束输出 + `BUILD_EXIT_CODE=0` |
| `p3-images/s5-verify.png` | S5 入口存在 + 构建产物/源码入口/源码版本 |
| `p3-images/s6-source-interactive.png` | S6 Trust project folder 提示 |
| `p3-images/s6-source-session.png` | S6 本地源码 Pi 交互界面（v1.5.2） |
| `p3-images/s6-source-run.png` | S6 源码入口提问与模型回复 |

---

## 8. 关键结论

| 问题 | 回答 |
|---|---|
| 源码在哪里 | `D:\projects\astudytissue-pi`，来自 `https://github.com/astudytissue/pi-hunnu-2026`，`main` 分支 `c3cc916` |
| 依赖装在哪里 | 仓库根 `node_modules`（npm workspaces，333 个包） |
| 构建执行了什么 | 根 `scripts.build` 串行调用 11 个子包的 `build`：`tsc` 编译 + `ai` 模型目录生成 + `coding-agent` 打包 |
| 正在运行哪个版本 | 源码 `packages/coding-agent/package.json` 版本 `1.5.2`；`pi-test.bat --version`、`dist/bundle/cli.js --version` 都输出 `1.5.2` |

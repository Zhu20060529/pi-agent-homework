# Pi Agent 实践作业

## 实践课 1：Pi Agent 安装与使用

报告：[个人实验报告](report/README.md)

## 实践课 2：组织建仓与源码阅读

小组组织：`astudytissue`　·　小组代码仓库：https://github.com/astudytissue/pi-hunnu-2026

报告：[实践课2 报告](report/p2-readme.md)　·　[依赖关系图源](report/p2-dependency.mmd)

## 实践课 3：Pi Agent 源码安装与编译

报告：[实践课3 报告](report/p3-readme.md)

## 环境信息

| 项目 | 内容 |
|---|---|
| 系统 | Windows 11 家庭版 中文版 (10.0.26200) |
| Node.js | v24.18.0 |
| Git | 2.55.0.windows.2 |
| Pi 版本 | 1.8.0（官方安装器 `pi.dev/install.ps1`，依赖已锁定） |
| 安装位置 | `C:\Users\lenovo\.pi\agent\bin` |
| 练习目录 | `D:\projects\study\pi-test` |

## 本仓库内容

```
pi-agent-homework/
├── report/
│   ├── README.md          ← 实践报告正文（含全部截图与说明）
│   └── images/            ← 关键步骤截图 S1–S8
├── docs/
│   ├── 01-install.md      ← 任务一：安装与启动
│   ├── 02-login.md        ← 任务二：配置模型与会话
│   ├── 03-model-switch.md ← 任务三：切换模型与思考级别
│   ├── 04-context.md      ← 任务四：@ 引用与图片粘贴
│   ├── 05-extension.md    ← 任务五：插件安装与试用
│   └── 06-skill.md        ← 任务六：PPT Skill 安装与调用
├── scripts/
│   ├── hello.py           ← 任务四的测试代码
│   └── pi-image-test.png  ← 任务四的测试图片（200×200 蓝色方块 + 数字 7）
└── README.md
```

## 复现步骤

```powershell
# 安装 Pi（Windows PowerShell）
$env:npm_config_cache="$env:TEMP\npmcache-pi"
irm https://pi.dev/install.ps1 | iex

# 新开终端，进入练习目录
cd D:\projects\study\pi-test
pi

# 在 Pi 内配置模型
/login
```

详见 [个人实验报告](report/README.md)。


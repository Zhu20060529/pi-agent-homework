# 任务一：安装并启动 Pi

## 环境要求核对

| 组件 | 要求 | 本机实际 |
|---|---|---|
| Node.js | ≥ 22.19.0 | v24.18.0 ✅ |
| Git | 任意近期版本 | 2.55.0.windows.2 ✅ |

## 安装

官方安装脚本（Windows PowerShell）：

``powershell
$env:npm_config_cache="$env:TEMP\npmcache-pi"
irm https://pi.dev/install.ps1 | iex
``

受管安装器会下载 Pi 1.8.0 的 package.json 与 package-lock.json 并按锁文件安装依赖，
因此装出来的版本是可复现的；pi update 可更新。

## 启动

``powershell
cd D:\projects\study\pi-test
pi
``

首次启动提示 No models available，说明客户端本身工作正常，只差模型配置。

截图见 [S1](../report/images/01-pi-start.png)。

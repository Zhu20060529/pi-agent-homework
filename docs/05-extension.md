# 任务五：安装并使用插件

## 选型

| 项 | 内容 |
|---|---|
| 插件名 | pi-web-access |
| 来源 | npm（https://www.npmjs.com/package/pi-web-access） |
| 仓库 | https://github.com/nicobailon/pi-web-access |
| 用途 | 网页搜索、URL 抓取、GitHub 仓库克隆、PDF 提取、YouTube 视频理解、本地视频分析 |
| 安装命令 | pi install npm:pi-web-access -l |
| 配置 | 部分联网能力需要额外的搜索服务 API Key（Tavily / Jina / Brave 等），按插件 README 配置 |

## 安装

``powershell
cd D:\projects\study
pi install npm:pi-web-access -l
``

输出 Installed npm:pi-web-access（本次实际安装了 211 个包）。

## 验证加载

``powershell
pi list --approve
``

``
Project packages:
  npm:pi-web-access
    D:\projects\study\.pi\npm\node_modules\pi-web-access
``

退出 Pi 会话后重新运行 pi，启动界面 [Extensions] 区域可见 pi-web-access。

## 试用

在 Pi 中发送：请获取 https://example.com 的页面标题

截图见 [S6](../report/images/06-extension.png)。

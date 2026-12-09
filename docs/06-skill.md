# 任务六：让 AI 安装 PPT Skill

## 目标

把 nthropics/skills 仓库的 skills/pptx 完整目录安装到项目 .pi/skills/pptx。

## 源 commit

``
source: https://github.com/anthropics/skills
path:   skills/pptx
commit: c82f95bc9d46711013adb11f692bcd915f559ce0
date:   2026-12-04T09:28:56-08:00
``

## 安装结果

``
D:\projects\study\.pi\skills\pptx\
├── SKILL.md          27.7 KB
├── LICENSE.txt       11.1 KB
├── SOURCE_COMMIT.txt
└── scripts\
    ├── add_slide.py      18.4 KB
    ├── apply_theme.js    7.1 KB
    ├── clean.py         10.2 KB
    ├── slide_text.py     4.3 KB
    ├── thumbnail.py      9.6 KB
    └── office\
        ├── soffice.py
        ├── validate.py
        ├── helpers\...
        ├── schemas\...   (OOXML xsd)
        └── validators\...
``

共 59 个文件，约 1.14 MB。

## 启动发现

``powershell
cd D:\projects\study
pi
``

Ctrl+O 查看启动帮助与已加载资源，列表中出现 pptx。

## 实际调用

``
/skill:pptx 请说明这个 Skill 的名称、用途和所在目录。
``

回复中的路径应指向 D:\projects\study\.pi\skills\pptx。

截图见 [S7](../report/images/07-skill-files.png)、[S8](../report/images/08-skill-discovery.png) 与 [S8](../report/images/08-skill-call.png)。

@echo off
title PiShot-S8b
cd /d D:\projects\study
set PATH=C:\Users\lenovo\.pi\agent\bin;%PATH%
echo === 项目资源 pi list --approve ===
pi list --approve
echo.
echo === /skill:pptx 调用 ===
pi -p "/skill:pptx 请说明这个 Skill 的名称、用途和所在目录。" --provider deepseek --model deepseek-flash
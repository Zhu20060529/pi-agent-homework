@echo off
cd /d D:\projects\study
set PATH=C:\Users\lenovo\.pi\agent\bin;%PATH%
echo === /skill:pptx 调用 ===
pi -p "/skill:pptx 请说明这个 Skill 的名称、用途和所在目录。" --provider deepseek --model deepseek-flash

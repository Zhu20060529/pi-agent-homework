@echo off
title PiShot-S3b
cd /d D:\projects\study\pi-test
set PATH=C:\Users\lenovo\.pi\agent\bin;%PATH%
echo === 思考级别 off (默认) vs high ===
pi -p "请用一句话解释持续集成" --provider deepseek --model deepseek-flash --thinking high
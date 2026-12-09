@echo off
title PiShot-S5
cd /d D:\projects\study\pi-test
set PATH=C:\Users\lenovo\.pi\agent\bin;%PATH%
echo === 图片输入测试 pi-image-test.png ===
pi -p "请描述图片中的颜色、形状和数字。" --provider deepseek --model deepseek-flash -- pi-image-test.png
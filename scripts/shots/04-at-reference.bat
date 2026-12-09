@echo off
title PiShot-S4
cd /d D:\projects\study\pi-test
set PATH=C:\Users\lenovo\.pi\agent\bin;%PATH%
echo === @ 引用代码文件 hello.py ===
pi -p "请解释这个文件的功能，说明运行后输出什么。只解释，不修改文件。" --provider deepseek --model deepseek-flash -- @hello.py
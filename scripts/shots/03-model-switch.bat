@echo off
title PiShot-S3a
cd /d D:\projects\study\pi-test
set PATH=C:\Users\lenovo\.pi\agent\bin;%PATH%
echo === pi --list-models  可用模型 ===
pi --list-models
echo.
echo === 切换后模型 deepseek-v4-pro: 请用一句话解释持续集成 ===
pi -p "请用一句话解释持续集成" --provider deepseek --model deepseek-v4-pro
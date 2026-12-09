@echo off
title PiShot-S6
cd /d D:\projects\study
set PATH=C:\Users\lenovo\.pi\agent\bin;%PATH%
echo === pi list --approve  已安装插件 ===
pi list --approve
echo.
echo === 插件功能试用: 获取 example.com 页面标题 ===
pi -p "请获取 https://example.com 的页面标题" --provider deepseek --model deepseek-flash
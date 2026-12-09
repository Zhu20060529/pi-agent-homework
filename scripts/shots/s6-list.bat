@echo off
cd /d D:\projects\study
set PATH=C:\Users\lenovo\.pi\agent\bin;%PATH%
echo === pi list --approve 已安装插件 ===
pi list --approve

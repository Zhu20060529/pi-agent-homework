@echo off
cd /d D:\projects\study
set PATH=C:\Users\lenovo\.pi\agent\bin;%PATH%
echo === 插件功能试用: example.com 标题 ===
pi -p "请获取 https://example.com 的页面标题" --provider deepseek --model deepseek-flash

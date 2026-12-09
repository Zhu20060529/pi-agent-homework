@echo off
cd /d D:\projects\study\pi-test
set PATH=C:\Users\lenovo\.pi\agent\bin;%PATH%
echo === 思考级别 high (off 为默认) ===
pi -p "请用一句话解释持续集成" --provider deepseek --model deepseek-flash --thinking high

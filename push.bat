@echo off
chcp 65001 >nul 2>&1
setlocal

REM ============================================================
REM  Pi Agent 实践作业 - 一键推送脚�?REM  用法：把下面 REPO_URL 改成你的仓库地址，然后双击运�?REM ============================================================

REM >>>>>>> 在这里填你的仓库地址 <<<<<<
set "REPO_URL=https://github.com/Zhu20060529/pi-agent-homework.git"
REM >>>>>>> 在这里填你的仓库地址 <<<<<<

set "REPO_DIR=D:\projects\pi-agent-homework"
set "GIT=D:\git\Git\cmd\git.exe"

cd /d "%REPO_DIR%"

echo.
echo ============================================================
echo   Pi Agent 作业 - 推送到 GitHub
echo ============================================================
echo   仓库地址: %REPO_URL%
echo   本地目录: %REPO_DIR%
echo.

REM ---------- 1. 检查远�?----------
"%GIT%" remote remove origin 2>nul
"%GIT%" remote add origin "%REPO_URL%"
echo [1/4] 已设置远�?origin
echo.

REM ---------- 2. 确认没有敏感文件 ----------
echo [2/4] 检查是否误提交密钥...
set "BAD="
for %%F in (auth.json .env) do (
  if exist "%REPO_DIR%\%%F" set "BAD=!BAD! %%F "
)
if exist "%REPO_DIR%\.pi\npm" set "BAD=!BAD! .pi/npm "
if defined BAD (
  echo   [错误] 发现敏感文件: !BAD!
  echo   请先删除后再推送�?  pause
  exit /b 1
)
echo   未发现密钥文件，OK
echo.

REM ---------- 3. 提交 ----------
echo [3/4] 提交更改...
"%GIT%" add -A
"%GIT%" status --short
"%GIT%" commit -m "补充实践报告与关键步骤截�? 2>&1 | findstr /C:"nothing to commit" >nul
if errorlevel 1 (
  echo   已提�?) else (
  echo   没有新改动，跳过提交
)
echo.

REM ---------- 4. 推�?----------
echo [4/4] 推送到 GitHub...
echo   首次推送会弹出浏览器窗口，请用你的 GitHub 账号登录授权�?echo.
"%GIT%" push -u origin main

echo.
if errorlevel 1 (
  echo ============================================================
  echo   推送失�?  echo ============================================================
  echo   常见原因�?  echo     1. 仓库地址填错，或仓库还没�?GitHub 上创�?  echo     2. 还没登录 —�?重新运行本脚本，会弹出浏览器让你登录
  echo     3. 网络问题 —�?检查是否能访问 github.com
  echo.
  echo   你也可以手动执行�?  echo     cd /d %REPO_DIR%
  echo     "%GIT%" push -u origin main
) else (
  echo ============================================================
  echo   推送成�?  echo ============================================================
  echo   仓库地址: %REPO_URL%
  echo.
  echo   下一步：去教师仓库提�?Issue
  echo   标题格式：实践课1�?Pi Agent安装与使�?[你的姓名拼音]
  echo   正文要填：个人仓库地址、报告地址（report/README.md�?)

echo.
pause

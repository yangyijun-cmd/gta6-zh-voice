@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ============================================================
echo  GTA6 中文语音插件 zh-voice - 社区版一键安装
echo  将复制配音包到 VODKA mods，并开启中文语音替换（dry_run=0）
echo ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Live -Interactive %*
set RC=%ERRORLEVEL%
echo.
if not "%RC%"=="0" (
  echo 安装失败，错误码 %RC%。请查看上面的提示，或阅读 docs\安装指南.md。
) else (
  echo 安装完成，请重启游戏。
)
echo.
pause
exit /b %RC%
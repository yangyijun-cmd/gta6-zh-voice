@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ============================================================
echo  GTA6 中文语音插件 zh-voice - 一键卸载
echo ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Uninstall %*
set RC=%ERRORLEVEL%
echo.
if not "%RC%"=="0" (
  echo 卸载过程出现错误，错误码 %RC%。
) else (
  echo 卸载完成。
)
echo.
pause
exit /b %RC%
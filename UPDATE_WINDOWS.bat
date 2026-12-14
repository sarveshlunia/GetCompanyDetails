@echo off
cd /d "%~dp0"
echo Updating the tool...
if not exist ".git" (
  echo This copy came from a ZIP file, so it cannot update itself.
  echo Ask the person who sent you the tool for the newest ZIP, unzip it into a new folder, and use START_WINDOWS.bat there.
  pause
  exit /b 0
)
where git >nul 2>nul
if errorlevel 1 (
  echo Git is not installed. Ask the person who sent you the tool for the newest ZIP instead.
  pause
  exit /b 0
)
git pull origin claude/magical-bohr-541l8d
echo.
echo Update finished. Now double-click START_WINDOWS.bat
pause

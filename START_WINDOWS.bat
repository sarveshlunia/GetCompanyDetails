@echo off
setlocal enableextensions
cd /d "%~dp0"
title Company One-Pager
echo ==================================================
echo    Company One-Pager
echo    Keep this black window open while you use the tool.
echo ==================================================
echo.

set "PY="
call :findpy
if not defined PY goto :installpy

:havepy
for /f "delims=" %%V in ('"%PY%" --version 2^>^&1') do echo Using %%V
rem Short folder on purpose: Windows cannot handle file paths longer than 260 characters.
set "VENV=%LocalAppData%\OnePager\v"
if not exist "%LocalAppData%\OnePager" mkdir "%LocalAppData%\OnePager" >nul 2>nul
set "VPY=%VENV%\Scripts\python.exe"

rem A broken or copied workspace is thrown away and rebuilt.
if exist "%VPY%" (
  "%VPY%" -c "import sys" >nul 2>nul
  if errorlevel 1 rmdir /s /q "%VENV%"
)
if not exist "%VPY%" (
  echo Creating the tool's private workspace...
  "%PY%" -m venv "%VENV%"
  if errorlevel 1 goto :venvfail
)

"%VPY%" check_install.py >nul 2>nul
if errorlevel 1 (
  echo First-time setup: downloading the tool's components.
  echo This takes about 3 to 10 minutes. Please wait and do not close this window...
  echo.
  "%VPY%" -m pip install --upgrade pip --disable-pip-version-check >"%~dp0setup_log.txt" 2>&1
  "%VPY%" -m pip install --disable-pip-version-check -r requirements.txt >>"%~dp0setup_log.txt" 2>&1
  if errorlevel 1 (
    echo.
    echo Setup hit a problem - cleaning up and trying once more...
    rmdir /s /q "%VENV%" >nul 2>nul
    "%PY%" -m venv "%VENV%"
    "%VPY%" -m pip install --disable-pip-version-check -r requirements.txt >>"%~dp0setup_log.txt" 2>&1
    if errorlevel 1 goto :pipfail
  )
  "%VPY%" check_install.py
  if errorlevel 1 goto :pipfail
)

rem Streamlit asks for an e-mail on first start, which blocks beginners. Pre-answer it.
if not exist "%USERPROFILE%\.streamlit\credentials.toml" (
  mkdir "%USERPROFILE%\.streamlit" >nul 2>nul
  > "%USERPROFILE%\.streamlit\credentials.toml" echo [general]
  >> "%USERPROFILE%\.streamlit\credentials.toml" echo email = ""
)

rem Put a shortcut on the Desktop once.
if not exist "%~dp0.shortcut_done" (
  powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Desktop')+'\Company One-Pager.lnk'); $s.TargetPath='%~dp0START_WINDOWS.bat'; $s.WorkingDirectory='%~dp0'; $s.Save()" >nul 2>nul
  echo done> "%~dp0.shortcut_done"
)

echo.
echo Starting. Your web browser will open in a few seconds.
echo To stop the tool, close this window.
echo.
"%VPY%" -m streamlit run app.py --browser.gatherUsageStats false
echo.
echo The tool has stopped. If you did not close it yourself, take a photo of the text above and send it to the developer.
pause
exit /b 0

:findpy
for %%C in (python py) do (
  if not defined PY (
    %%C -c "import sys; sys.exit(0 if sys.version_info[:2] >= (3,10) else 1)" >nul 2>nul && set "PY=%%C"
  )
)
if not defined PY (
  for %%P in ("%LocalAppData%\Programs\Python\Python313\python.exe" "%LocalAppData%\Programs\Python\Python312\python.exe" "%LocalAppData%\Programs\Python\Python311\python.exe" "%ProgramFiles%\Python312\python.exe") do (
    if not defined PY if exist %%P set "PY=%%~P"
  )
)
exit /b 0

:installpy
echo Python (the engine this tool runs on) is not installed on this computer.
echo Installing it now. This happens only once and needs internet.
echo If Windows asks for permission, click Yes.
echo.
where winget >nul 2>nul
if errorlevel 1 goto :nowinget
winget install -e --id Python.Python.3.12 --scope user --accept-package-agreements --accept-source-agreements
call :findpy
if defined PY goto :havepy
echo.
echo Python was installed. Please CLOSE this window and double-click START_WINDOWS.bat once more.
pause
exit /b 0

:nowinget
echo Automatic install is not available on this version of Windows.
echo A web page will open. Download Python from it, run the installer, and on the FIRST screen
echo tick the box "Add python.exe to PATH" before clicking Install.
echo Then double-click START_WINDOWS.bat again.
start https://www.python.org/downloads/
pause
exit /b 1

:venvfail
echo.
echo Could not create the tool's workspace. Please install Python 3.12 from python.org and try again.
pause
exit /b 1

:pipfail
echo.
echo ---- SETUP DID NOT FINISH. What went wrong (last lines): ----
powershell -NoProfile -Command "Get-Content '%~dp0setup_log.txt' -Tail 20" 2>nul
echo ---------------------------------------------------------------
echo Check that the internet is working, then double-click START_WINDOWS.bat again.
echo If it keeps failing, send the file setup_log.txt (in this folder) to the developer.
pause
exit /b 1

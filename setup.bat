@echo off
setlocal enabledelayedexpansion
echo ================================================================
echo  RhinoMCP setup - this will take a minute or two
echo ================================================================
echo.

cd /d "%~dp0rhino_mcp"

set "PYLAUNCH="

REM 1) Prefer the official Python Launcher - most reliable on Windows,
REM    avoids stale/broken PATH entries from other tools.
py -3 --version >nul 2>nul
if %ERRORLEVEL%==0 (
    set "PYLAUNCH=py -3"
    goto :found
)

REM 2) Try plain "python" on PATH, but verify it actually runs
python --version >nul 2>nul
if %ERRORLEVEL%==0 (
    set "PYLAUNCH=python"
    goto :found
)

REM 3) Search standard install locations directly
for %%D in (
    "%LocalAppData%\Programs\Python\Python312\python.exe"
    "%LocalAppData%\Programs\Python\Python313\python.exe"
    "%LocalAppData%\Programs\Python\Python311\python.exe"
    "%LocalAppData%\Programs\Python\Python315\python.exe"
    "%LocalAppData%\Programs\Python\Python314\python.exe"
    "%ProgramFiles%\Python312\python.exe"
    "%ProgramFiles%\Python313\python.exe"
    "%ProgramFiles%\Python311\python.exe"
) do (
    if exist "%%~D" (
        set "PYLAUNCH=%%~D"
        goto :found
    )
)

echo Could not find a working Python install anywhere expected.
echo Make sure "Python 3.12" from the Microsoft Store finished installing,
echo then double-click this file again.
pause
exit /b 1

:found
echo Using: %PYLAUNCH%
%PYLAUNCH% --version
if errorlevel 1 (
    echo.
    echo That Python could not actually run ^(it may be a broken/leftover install^).
    echo Please tell Claude the exact text above so it can adjust this script.
    pause
    exit /b 1
)
echo.

echo Removing any partial previous attempt ...
if exist ".venv" rmdir /s /q ".venv"

echo Creating virtual environment in .venv ...
%PYLAUNCH% -m venv .venv
if not exist ".venv\Scripts\python.exe" (
    echo Failed to create the virtual environment. See any error above.
    pause
    exit /b 1
)

echo.
echo Installing RhinoMCP and its dependencies ...
".venv\Scripts\python.exe" -m pip install --upgrade pip
".venv\Scripts\python.exe" -m pip install -e .

REM Rhino loads the listener from its own scripts folder, not from this repo.
REM Without this copy, edits here never reach Rhino and the old code keeps running.
echo.
echo Copying the Rhino-side listener into Rhino's scripts folder ...
set "RHINO_SCRIPTS=%APPDATA%\McNeel\Rhinoceros\7.0\scripts\RhinoMCP"
if not exist "%RHINO_SCRIPTS%" mkdir "%RHINO_SCRIPTS%"
copy /y "rhino_mcp_client.py" "%RHINO_SCRIPTS%\rhino_mcp_client.py" >nul
if errorlevel 1 (
    echo   WARNING: could not copy rhino_mcp_client.py to:
    echo   %RHINO_SCRIPTS%
    echo   Copy it there by hand, or Rhino will keep running the old version.
) else (
    echo   -^> %RHINO_SCRIPTS%\rhino_mcp_client.py
)

echo.
echo ================================================================
echo  Done.
echo.
echo  Python path for claude_desktop_config.json:
echo  %~dp0rhino_mcp\.venv\Scripts\python.exe
echo.
echo  In Rhino, re-run rhino_mcp_client.py to load the copy made above.
echo ================================================================
echo.
pause

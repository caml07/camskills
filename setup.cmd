@echo off
setlocal
python -c "import sys; sys.exit(sys.version_info < (3, 9))" >nul 2>&1
if not errorlevel 1 goto python
py -3 -c "import sys; sys.exit(sys.version_info < (3, 9))" >nul 2>&1
if errorlevel 1 (
    echo CamSkills requires Python 3.9+ on PATH as python or py -3. 1>&2
    exit /b 1
)
py -3 -X utf8 "%~dp0scripts\camskills-setup.py" %*
exit /b %errorlevel%

:python
python -X utf8 "%~dp0scripts\camskills-setup.py" %*
exit /b %errorlevel%

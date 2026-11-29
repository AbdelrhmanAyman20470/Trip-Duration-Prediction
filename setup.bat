@echo off
setlocal
cd /d "%~dp0"

set "PYVER=3.14"
set "LOCALPY=%LocalAppData%\Programs\Python\Python314\python.exe"
set "PYEXE="

echo [1/4] Checking Python %PYVER% ...

py -%PYVER% -c "import sys" >nul 2>&1
if %errorlevel%==0 (
    set "PYEXE=py -%PYVER%"
    goto :have_python
)

if exist "%LOCALPY%" (
    "%LOCALPY%" -c "import sys" >nul 2>&1
    if %errorlevel%==0 (
        set PYEXE="%LOCALPY%"
        goto :have_python
    )
)

echo Python %PYVER% not found. Installing it now ...
where winget >nul 2>&1
if %errorlevel%==0 (
    winget install -e --id Python.Python.3.14 --scope user --accept-package-agreements --accept-source-agreements --override "/quiet InstallAllUsers=0 PrependPath=1 Include_launcher=1"
) else (
    echo winget not found, downloading installer from python.org ...
    curl -L -o "%TEMP%\python-installer.exe" https://www.python.org/ftp/python/3.14.0/python-3.14.0-amd64.exe
    "%TEMP%\python-installer.exe" /quiet InstallAllUsers=0 PrependPath=1 Include_launcher=1
)

if exist "%LOCALPY%" (
    set PYEXE="%LOCALPY%"
    goto :have_python
)

echo.
echo Could not install Python automatically.
echo Please install Python %PYVER% from https://www.python.org/downloads/
echo and tick "Add Python to PATH", then run setup.bat again.
pause
exit /b 1

:have_python
echo [2/4] Using: %PYEXE%

if not exist requirements.txt (
    echo requirements.txt not found in this folder.
    pause
    exit /b 1
)

echo [3/4] Creating virtual environment ...
if not exist venv\Scripts\python.exe (
    %PYEXE% -m venv venv
    if errorlevel 1 (
        echo Failed to create venv.
        pause
        exit /b 1
    )
)

echo [4/4] Installing libraries ...
venv\Scripts\python.exe -m pip install --upgrade pip
venv\Scripts\python.exe -m pip install -r requirements.txt
if errorlevel 1 (
    echo Library installation failed.
    pause
    exit /b 1
)

echo.
echo Done! Open notebook.ipynb in VS Code and select the venv kernel.
pause


@echo off
setlocal EnableDelayedExpansion

REM Always use the directory containing this BAT file
set "BASEDIR=%~dp0"

REM Base directory containing SPP folders
set "ROOT=%BASEDIR%results\00005_36_close_20261201_123638"

REM Python script and JSON file
set "SCRIPT=%BASEDIR%imcomp.py"
set "BOX=%BASEDIR%00005_36_box.json"

REM Output directory
set "OUT=%ROOT%\comparisons"

REM Check required files
if not exist "%SCRIPT%" (
    echo ERROR: imcomp.py not found: %SCRIPT%
    pause
    exit /b 1
)

if not exist "%BOX%" (
    echo ERROR: JSON file not found: %BOX%
    pause
    exit /b 1
)

REM Create output directory
if not exist "%OUT%" (
    mkdir "%OUT%"
)

if not exist "%OUT%" (
    echo ERROR: Could not create output directory: %OUT%
    pause
    exit /b 1
)

echo Output directory: %OUT%
echo.

REM Run all comparisons
for %%A in (1 2 4 8 16 32) do (
    for %%B in (2 4 8 16 32 64) do (
        if %%B GTR %%A (
            set "A=%%A"
            set "B=%%B"
            call :compare
        )
    )
)

echo.
echo All comparisons finished!
pause
exit /b

:compare
set "IMG1=%ROOT%\!A!_spp\00005_36_close_!A!spp_seed1000.png"
set "IMG2=%ROOT%\!B!_spp\00005_36_close_!B!spp_seed1000.png"
set "NAME=%OUT%\00005_36_close_!A!spp_to_!B!spp_seed1000"

if not exist "!IMG1!" (
    echo MISSING: !IMG1!
    exit /b
)

if not exist "!IMG2!" (
    echo MISSING: !IMG2!
    exit /b
)

echo Comparing !A! spp with !B! spp...

python "%SCRIPT%" "!IMG1!" "!IMG2!" "%BOX%" "!NAME!"

if errorlevel 1 (
    echo ERROR comparing !A! spp with !B! spp
) else (
    echo SUCCESS: !NAME!.exr
)

exit /b

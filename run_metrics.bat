
@echo off
setlocal

REM Base directory
set "ROOT=%~dp0results\00005_36_close_20261201_123638"

REM Input directories
set "COMPARISONS=%ROOT%\comparisons"
set "REFERENCE=%ROOT%\64_spp\00005_36_close_64spp_seed1000.png"

REM Python script
set "SCRIPT=%~dp0immetrics.py"

REM Output directory
set "OUT=%ROOT%\metrics"

if not exist "%OUT%" mkdir "%OUT%"

REM Check required files
if not exist "%SCRIPT%" (
    echo ERROR: immetrics.py not found
    pause
    exit /b 1
)

if not exist "%REFERENCE%" (
    echo ERROR: Reference PNG not found: %REFERENCE%
    pause
    exit /b 1
)

REM Process every PNG in comparisons
for %%F in ("%COMPARISONS%\*.png") do (
    if exist "%%F" (
        echo Processing %%~nxF...

        set "NAME=%%~nF"
        call :process "%%~fF" "%%~nF"
    )
)

echo.
echo All metrics calculated!
pause
exit /b

:process
python "%SCRIPT%" "%~1" "%REFERENCE%" "%OUT%\%~2"

if errorlevel 1 (
    echo ERROR processing %~2
) else (
    echo SUCCESS: %~2.json
)

exit /b

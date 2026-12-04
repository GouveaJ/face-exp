
@echo off
setlocal EnableDelayedExpansion

REM ============================================================
REM Configuration
REM ============================================================

set "BLENDER=blender"
set "RENDER_SCRIPT=render.py"
set "INPUT=rp_yumiko_posed.blend"
set "OUTPUT_DIR=results"

set "DEVICE=GPU"
set "RENDERS_PER_SPP=15"
set "BASE_SEED=1000"

REM SPP values
set "SPP_VALUES=1 2 4 8 16 32 64"

REM Optional resolution
set "RESOLUTION="

REM ============================================================
REM Initialization
REM ============================================================

if not exist "%INPUT%" (
    echo ERROR: Input file not found: %INPUT%
    exit /b 1
)

if not exist "%RENDER_SCRIPT%" (
    echo ERROR: Render script not found: %RENDER_SCRIPT%
    exit /b 1
)

for %%A in ("%INPUT%") do set "SCENE_NAME=%%~nA"

REM Timestamp
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "TIMESTAMP=%%i"

set "SESSION_DIR=%OUTPUT_DIR%\%SCENE_NAME%_%TIMESTAMP%"

mkdir "%SESSION_DIR%"

set "LOG_FILE=%SESSION_DIR%\batch.log"

set /a CURRENT_RENDER=0

echo Starting batch render...
echo Scene: %SCENE_NAME%
echo Output: %SESSION_DIR%

REM ============================================================
REM Rendering loop
REM ============================================================

for %%S in (%SPP_VALUES%) do (

    set "SPP_DIR=!SESSION_DIR!\%%S_spp"

    if not exist "!SPP_DIR!" mkdir "!SPP_DIR!"

    echo.
    echo Rendering at %%S SPP...

    for /L %%i in (0,1,%RENDERS_PER_SPP%-1) do (

        set /a CURRENT_RENDER+=1

        REM Same seed set for every SPP level
        set /a SEED=BASE_SEED+%%i

        set "FILENAME=%SCENE_NAME%_%%Sspp_seed!SEED!"

        set "IMAGE=!SPP_DIR!\!FILENAME!.exr"
        set "METADATA=!SPP_DIR!\!FILENAME!.json"

        echo.
        echo Render !CURRENT_RENDER!
        echo SPP: %%S
        echo Seed: !SEED!

        "%BLENDER%" -b --python "%RENDER_SCRIPT%" -- ^
            --input "%INPUT%" ^
            --output "!IMAGE!" ^
            --metadata "!METADATA!" ^
            --spp %%S ^
            --seed !SEED! ^
            --device %DEVICE% >> "%LOG_FILE%" 2>&1

        if errorlevel 1 (
            echo FAILED: !FILENAME!
            echo FAILED: !FILENAME! >> "%LOG_FILE%"
        ) else (
            echo SUCCESS: !FILENAME!
            echo SUCCESS: !FILENAME! >> "%LOG_FILE%"
        )
    )
)
echo.
echo ============================================
echo BATCH RENDER FINISHED
echo Results: %SESSION_DIR%
echo ============================================

endlocal
pause

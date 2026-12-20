@echo off
setlocal enabledelayedexpansion
echo ============================================================
echo   HR Pulse Dashboard - Windows 64-bit EXE Builder
echo ============================================================
echo.

where flutter >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Flutter SDK was not found in your PATH.
    echo Please install Flutter for Windows from: https://docs.flutter.dev/get-started/install/windows
    pause
    exit /b 1
)

if not exist "windows" (
    echo [1/4] Generating missing Windows platform runner files...
    call flutter create --platforms=windows .
    if errorlevel 1 (
        echo [ERROR] Failed to generate Windows platform files.
        pause
        exit /b 1
    )
) else (
    echo [1/4] Windows runner folder already exists. Skipping generation.
)

echo [2/4] Enabling Windows desktop target...
call flutter config --enable-windows-desktop

echo [3/4] Installing Flutter dependencies...
call flutter pub get
if errorlevel 1 (
    echo [ERROR] flutter pub get failed.
    pause
    exit /b 1
)

echo [4/4] Compiling Release Windows 64-bit executable...
call flutter build windows --release
if errorlevel 1 (
    echo [ERROR] Build failed. Ensure Visual Studio 2022 with "Desktop development with C++" is installed.
    pause
    exit /b 1
)

echo.
echo ============================================================
echo   SUCCESS! Your 64-bit Windows executable is ready at:
echo   build\windows\x64\runner\Release\hr_pulse_app.exe
echo   (Keep all DLLs and the data folder next to the .exe)
echo ============================================================
echo.
if exist "build\windows\x64\runner\Release" (
    start "" "build\windows\x64\runner\Release"
)
pause

@echo off
echo ========================================
echo Horizia App - Assets Setup Script
echo ========================================
echo.

echo Checking asset directories...
if not exist "assets\fonts" mkdir "assets\fonts"
if not exist "assets\sounds" mkdir "assets\sounds"
if not exist "assets\images" mkdir "assets\images"

echo.
echo Asset directories are ready!
echo.
echo Next steps:
echo 1. Download digital-7.ttf font to assets\fonts\
echo 2. Add alarm sounds to assets\sounds\
echo 3. Add app icon to assets\images\
echo.
echo See ASSETS_SETUP.md for detailed instructions.
echo.
pause

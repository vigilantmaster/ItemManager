@echo off
echo.
echo ============================================
echo   Item Manager Deployment
echo ============================================
echo.
echo This will copy your data files to the correct location.
echo Press Ctrl+C to cancel, or
pause

powershell.exe -ExecutionPolicy Bypass -File ".\Deploy.ps1"

echo.
pause

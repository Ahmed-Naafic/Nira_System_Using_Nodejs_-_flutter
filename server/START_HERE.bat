@echo off
echo ========================================
echo   Starting NIRA System Server
echo ========================================
echo.

cd /d "%~dp0"

echo Checking MongoDB connection...
echo.

echo Starting server...
echo IMPORTANT: Keep this window open!
echo.
echo Press Ctrl+C to stop the server
echo.

node server.js

pause

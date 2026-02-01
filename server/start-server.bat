@echo off
echo ========================================
echo   NIRA System Server - Starting...
echo ========================================
echo.

REM Check if node_modules exists
if not exist "node_modules" (
    echo Installing dependencies...
    call npm install
    echo.
)

REM Check if .env exists
if not exist ".env" (
    echo Creating .env file from .env.example...
    copy .env.example .env
    echo.
)

REM Get IP address
echo Finding your IP address...
node get-ip.js
echo.

REM Start server
echo Starting server...
echo.
node server.js

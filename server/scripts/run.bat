@echo off
REM Navigate to the server directory
cd /d "C:\Users\zbib\Development\uni\flutter\server" || exit /b

REM Start PHP built-in server on localhost:4000
php -S localhost:4000

pause

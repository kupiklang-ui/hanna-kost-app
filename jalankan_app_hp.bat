@echo off
title Hanna Kost Mobile App & API Server
echo ========================================================
echo   HANNA KOST PONTIANAK - SERVER APLIKASI HP & LAPTOP
echo ========================================================
echo.
echo [1/2] Menyalakan Server API Laragon (Port 8081)...
start "Hanna Kost API (8081)" cmd /k "cd /d D:\laragon\www\Kost && C:\laragon\bin\php\php-8.3.36-Win32-vs16-x64\php.exe spark serve --host 0.0.0.0 --port 8081"
timeout /t 2 /nobreak >nul
echo [2/2] Menyalakan Server Aplikasi Hanna Kost (Port 5000)...
start "Hanna Kost App (5000)" cmd /k "C:\laragon\bin\php\php-8.3.36-Win32-vs16-x64\php.exe -S 0.0.0.0:5000 -t D:\KostHanna\kost_hanna_app\build\web D:\KostHanna\serve_web.php"
echo.
echo ========================================================
echo   SIAP DIGUNAKAN!
echo   - Buka di HP (Wi-Fi sama): http://10.144.185.45:5000
echo   - Buka di Laptop         : http://localhost:5000
echo   (Cek IP Wi-Fi terbaru dengan perintah: ipconfig)
echo ========================================================
pause

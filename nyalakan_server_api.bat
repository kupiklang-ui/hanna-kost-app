@echo off
title Hanna Kost - Server API CodeIgniter 4 (Port 8081)
echo ============================================================
echo   Hanna Kost - Menyalakan Server API di Port 8081
echo   Pastikan MySQL di Laragon sudah Start (Aktif)
echo   Biarkan jendela ini tetap terbuka selama aplikasi dipakai
echo ============================================================
echo.
cd /d D:\laragon\www\Kost
C:\laragon\bin\php\php-8.3.36-Win32-vs16-x64\php.exe spark serve --host 0.0.0.0 --port 8081
pause

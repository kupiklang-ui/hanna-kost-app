@echo off
title Hanna Kost - Server HTTPS untuk HP (Cloudflare Tunnel)
echo ============================================================
echo   Hanna Kost - Menyalakan Link HTTPS Publik untuk HP Android
echo   Biarkan jendela ini tetap terbuka selama HP menggunakan APK
echo ============================================================
echo.
echo   Salin link https://....trycloudflare.com yang muncul di bawah
echo   jika suatu saat perlu mengganti Alamat Server di aplikasi HP.
echo.
C:\src\cloudflared\cloudflared.exe tunnel --url http://127.0.0.1:8081 --protocol http2
pause

@echo off
title Buka Akses Wi-Fi HP - Hanna Kost

:: Minta izin Administrator secara otomatis saat diklik dua kali
net session >nul 2>&1
if %errorlevel% neq 0 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

echo ====================================================
echo   Membuka Port Firewall 5000 (Flutter) dan 8081 (API)
echo   Agar HP bisa mengakses Hanna Kost lewat Wi-Fi
echo ====================================================
netsh advfirewall firewall delete rule name="HannaKost Flutter 5000" >nul 2>&1
netsh advfirewall firewall delete rule name="HannaKost Laragon API 8081" >nul 2>&1
netsh advfirewall firewall add rule name="HannaKost Flutter 5000" dir=in action=allow protocol=TCP localport=5000 profile=any
netsh advfirewall firewall add rule name="HannaKost Laragon API 8081" dir=in action=allow protocol=TCP localport=8081 profile=any
echo.
if %errorlevel%==0 (
  echo [BERHASIL] Port 5000 dan 8081 sudah dibuka untuk HP!
) else (
  echo [GAGAL] Terjadi kesalahan saat membuka port Firewall.
)
echo.
pause

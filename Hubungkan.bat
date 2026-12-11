@echo off
title Hubungkan Perangkat Android
cd /d "%~dp0app"

rem Cek adb. Kalau gagal (biasanya bentrok dengan adb program lain), matikan adb lama lalu coba lagi.
.\adb.exe devices >nul 2>&1
if errorlevel 1 (
  taskkill /f /im adb.exe >nul 2>&1
  .\adb.exe start-server >nul 2>&1
)

rem Tampilkan dialog pilih perangkat (satu atau beberapa), lalu buka layar yang dipilih.
powershell -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0Pilih-Perangkat.ps1" -App "%~dp0app"
exit /b 0
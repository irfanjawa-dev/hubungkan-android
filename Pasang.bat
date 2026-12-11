@echo off
title Pasang Hubungkan Perangkat Android
set TUJUAN=%LOCALAPPDATA%\HubungkanAndroid
echo Memasang ke %TUJUAN% ...
if not exist "%TUJUAN%" mkdir "%TUJUAN%"
xcopy /e /i /y /q "%~dp0app" "%TUJUAN%\app" >nul
copy /y "%~dp0Hubungkan.bat" "%TUJUAN%\" >nul
copy /y "%~dp0Pilih-Perangkat.ps1" "%TUJUAN%\" >nul
copy /y "%~dp0Hapus.bat" "%TUJUAN%\" >nul
copy /y "%~dp0ikon.ico" "%TUJUAN%\" >nul
copy /y "%~dp0BACA-SAYA.txt" "%TUJUAN%\" >nul
powershell -NoProfile -ExecutionPolicy Bypass -Command "$w=New-Object -ComObject WScript.Shell; foreach($d in @([Environment]::GetFolderPath('Desktop'),[Environment]::GetFolderPath('Programs'))){ $s=$w.CreateShortcut((Join-Path $d 'Hubungkan Perangkat Android.lnk')); $s.TargetPath=$env:LOCALAPPDATA+'\HubungkanAndroid\Hubungkan.bat'; $s.WorkingDirectory=$env:LOCALAPPDATA+'\HubungkanAndroid'; $s.IconLocation=$env:LOCALAPPDATA+'\HubungkanAndroid\ikon.ico,0'; $s.WindowStyle=7; $s.Description='Tampilkan layar HP/tablet Android yang tersambung USB'; $s.Save() }"
echo.
echo Selesai. Tombol "Hubungkan Perangkat Android" sudah ada di Desktop.
echo Sebelum dipakai, aktifkan Debugging USB di HP/tablet (lihat BACA-SAYA.txt).
pause

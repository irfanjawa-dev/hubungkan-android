@echo off
title Hapus Hubungkan Perangkat Android
echo Menghapus program dan tombolnya...
taskkill /f /im scrcpy.exe >nul 2>&1
taskkill /f /im adb.exe >nul 2>&1
del "%USERPROFILE%\Desktop\Hubungkan Perangkat Android.lnk" 2>nul
powershell -NoProfile -Command "Remove-Item ([IO.Path]::Combine([Environment]::GetFolderPath('Desktop'),'Hubungkan Perangkat Android.lnk')),([IO.Path]::Combine([Environment]::GetFolderPath('Programs'),'Hubungkan Perangkat Android.lnk')) -ErrorAction SilentlyContinue"
cd /d "%TEMP%"
start "" cmd /c "timeout /t 2 >nul & rmdir /s /q ""%LOCALAPPDATA%\HubungkanAndroid"""
echo Selesai.
pause

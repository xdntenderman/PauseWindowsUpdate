@echo off
setlocal enabledelayedexpansion

:: Check if running as Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [!] ERROR: This script must be run as Administrator!
    echo [!] Restarting with Administrator privileges...
    timeout /t 2 >nul
    powershell -Command "Start-Process cmd.exe -ArgumentList '/c \"%~f0\"' -Verb RunAs"
    exit /b
)

:main
echo.
echo =========================================================
echo PauseWindowsUpdate - A DisableWindowsUpdate Alternative
echo By : XDNTEnderMan
echo Format : Batch Script
echo Version : 1.0
echo RISIKO DI TANGGUNG LU SENDIRI!
echo =========================================================
echo.
echo Do you want to pause Windows Update with a custom date? (y/n/r)
echo y = Pause/Disable Windows Update
echo n = Exit
echo r = Restore Windows Update
set /p choice="Your choice: "
if /i "%choice%"=="n" (
    echo Exiting...
    timeout /t 2 >nul
    exit /b
) else if /i "%choice%"=="y" (
    goto set_date
) else if /i "%choice%"=="r" (
    goto restore_ask
) else (
    echo Invalid choice. Exiting...
    timeout /t 2 >nul
    exit /b
)

// ...existing code...

:set_date
echo Please set the date for pausing Windows Update:
set /p day="Enter day (DD): "
set /p month="Enter month (MM): "
set /p year="Enter year (YYYY): "
set pauseDate=%year%-%month%-%day%T23:59:59Z

echo.
echo Do you want to pause updates until %pauseDate%? (y/n)
set /p confirm="Your choice: "
if /i "%confirm%"=="n" (
    echo Exiting...
    timeout /t 2 >nul
    exit
) else if /i "%confirm%"=="y" (
    goto permanent_disable_ask
) else (
    echo Invalid choice. Exiting...
    timeout /t 2 >nul
    exit
)

:permanent_disable_ask
echo.
echo ========================================
echo Apakah Anda ingin MEMATIKAN Windows Update PERMANEN?
echo (Windows tidak akan mendapat update lagi)
echo ========================================
echo.
set /p permanent="Pilihan Anda (y/n): "
if /i "%permanent%"=="n" (
    echo Melanjutkan dengan pause saja...
    goto execute
) else if /i "%permanent%"=="y" (
    goto security_warning
) else (
    echo Pilihan tidak valid. Keluar...
    timeout /t 2 >nul
    exit
)

:security_warning
echo.
echo ========================================
echo [!] PERINGATAN SECURITY [!]
echo ========================================
echo Risiko Security: TINGGI
echo Mematikan Windows Update akan membuat sistem Anda rentan terhadap:
echo - Malware dan Ransomware
echo - Exploits dan Kerentanan Keamanan
echo - Virus dan Trojan
echo.
echo Yakin ingin mematikan Windows Update PERMANEN? (y/n)
echo ========================================
set /p security_confirm="Pilihan Anda (y/n): "
if /i "%security_confirm%"=="n" (
    echo Dibatalkan. Keluar...
    timeout /t 2 >nul
    exit
) else if /i "%security_confirm%"=="y" (
    goto disable_permanent
) else (
    echo Pilihan tidak valid. Keluar...
    timeout /t 2 >nul
    exit
)

:disable_permanent
echo.
echo [*] Sedang mematikan Windows Update secara permanen...
echo.

:: Disable Windows Update Service
net stop wuauserv >nul 2>&1
sc config wuauserv start= disabled >nul 2>&1

:: Disable Update Orchestrator Service
net stop UsoSvc >nul 2>&1
sc config UsoSvc start= disabled >nul 2>&1

:: Disable BITS Service
net stop bits >nul 2>&1
sc config bits start= disabled >nul 2>&1

:: Disable DoSvc (Delivery Optimization)
net stop dosvc >nul 2>&1
sc config dosvc start= disabled >nul 2>&1

:: Disable Windows Update Medic Service
net stop WaaSMedicSvc >nul 2>&1
sc config WaaSMedicSvc start= disabled >nul 2>&1

:: Registry settings untuk disable update
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "NoAutoUpdate" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoUpdate" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AUOptions" /t REG_DWORD /d 1 /f >nul 2>&1

echo.
echo [OK] Windows Update telah DIMATIKAN secara permanen!
echo [WARNING] Sistem Anda sekarang tidak akan menerima update keamanan.
echo.
goto restore_ask

:execute
echo.
echo [*] Sedang mengatur pause Windows Update...
reg add "HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "PauseUpdatesExpiryTime" /t REG_SZ /d "%pauseDate%" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "PauseUpdatesStartTime" /t REG_SZ /d "2024-01-01T00:00:00Z" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "FlightSettingsMaxPauseDays" /t REG_DWORD /d 36500 /f >nul 2>&1

echo.
echo [OK] Windows Update berhasil di-pause hingga %pauseDate%.
echo.
goto end

:restore_ask
echo.
echo ========================================
echo Apakah Anda ingin MENGENABLE Windows Update lagi?
echo ========================================
set /p restore="Pilihan Anda (y/n): "
if /i "%restore%"=="n" (
    echo Selesai. Keluar...
    timeout /t 2 >nul
    exit
) else if /i "%restore%"=="y" (
    goto enable_update
) else (
    echo Pilihan tidak valid. Keluar...
    timeout /t 2 >nul
    exit
)

:enable_update
echo.
echo [*] Sedang mengembalikan Windows Update...
echo.

:: Enable Windows Update Service
sc config wuauserv start= auto >nul 2>&1
net start wuauserv >nul 2>&1

:: Enable Update Orchestrator Service
sc config UsoSvc start= auto >nul 2>&1
net start UsoSvc >nul 2>&1

:: Enable BITS Service
sc config bits start= auto >nul 2>&1
net start bits >nul 2>&1

:: Enable DoSvc (Delivery Optimization)
sc config dosvc start= auto >nul 2>&1
net start dosvc >nul 2>&1

:: Enable Windows Update Medic Service
sc config WaaSMedicSvc start= auto >nul 2>&1
net start WaaSMedicSvc >nul 2>&1

:: Delete registry disable settings
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "NoAutoUpdate" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoUpdate" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AUOptions" /f >nul 2>&1

echo.
echo [OK] Windows Update telah DIAKTIFKAN kembali!
echo.

:end
echo.
echo.
echo   ___                 __      ___         _               _   _          _      _       
echo  | _ \__ _ _  _ ___ __\ \    / (_)_ _  __| |_____ __ ____| | | |_ __  __| |__ _| |_ ___ 
echo  |  _/ _` | || (_-</ -_) \/\/ /| | ' \/ _` / _ \ V  V (_-< |_| | '_ \/ _` / _` |  _/ -_)
echo  |_| \__,_|\_,_/__/\___|\_/\_/ |_|_||_\__,_\___/\_/\_//__/\___/| .__/\__,_\__,_|\__\___|
echo          ___       __  _____  _  _ _____ ___         _         |_| __                   
echo         | _ )_  _  \ \/ /   \| \| |_   _| __|_ _  __| |___ _ _|  \/  |__ _ _ _          
echo         | _ \ || |  >  <| |) | .` | | | | _|| ' \/ _` / -_) '_| |\/| / _` | ' \         
echo         |___/\_, | /_/\_\___/|_|\_| |_| |___|_||_\__,_\___|_| |_|  |_\__,_|_||_|        
echo              |__/                                                                        
echo.
pause
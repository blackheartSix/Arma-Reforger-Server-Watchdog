
@echo off
setlocal EnableExtensions

TITLE ARMA REFORGER SERVER WATCHDOG
COLOR 0A

:: ==================================================
:: ARMA REFORGER SERVER WATCHDOG
:: Created for Blackheart_Six
:: ==================================================

:: CONFIGURATION

set "SERVER_DIR=C:\ArmaReforgerServer"
set "STEAMCMD_DIR=C:\SteamCMD"
set "SERVER_EXE=ArmaReforgerServer.exe"
set "SERVER_TITLE=ARMA REFORGER SERVER"
set "CONFIG=%SERVER_DIR%\configs\config.json"
set "ADDON_DIR=C:\ArmaReforgerAddons"
set "PROFILE=%SERVER_DIR%"
set "LOGFILE=%~dp0ArmaWatchdog.log"

:: NOTIFICATION STATE

set "SERVER_ONLINE_NOTIFIED=0"
set "UPDATE_ALERT_SENT=0"

:: ==================================================
:: WATCHDOG INITIALIZATION
:: ==================================================

cls
echo ==========================================
echo       ARMA REFORGER SERVER WATCHDOG
echo ==========================================
echo.
echo Initializing watchdog...
echo.

call :LOG Watchdog initialized.

call :NOTIFY "ARMA REFORGER SERVER WATCHDOG STARTED" "Arma Reforger Server watchdog is now monitoring the server." green
:: START PLAYER MONITOR

start "ARMA PLAYER MONITOR" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0ArmaReforgerPlayerMonitor.ps1"

timeout /t 2 /nobreak >nul

goto CHECKSERVER


:: ==================================================
:: SERVER MONITOR
:: ==================================================

:CHECKSERVER

tasklist /fi "imagename eq %SERVER_EXE%" /nh 2>nul | find /i "%SERVER_EXE%" >nul

if not errorlevel 1 goto SERVERRUNNING

goto SERVERSTOPPED


:: ==================================================
:: SERVER RUNNING
:: ==================================================

:SERVERRUNNING

if "%SERVER_ONLINE_NOTIFIED%"=="1" goto SERVERWAIT

set "SERVER_ONLINE_NOTIFIED=1"

cls
echo ==========================================
echo       ARMA REFORGER SERVER WATCHDOG
echo ==========================================
echo.
echo SERVER STATUS: ONLINE
echo.
echo Server detected successfully.
echo.

call :LOG Arma Reforger server is online.

call :NOTIFY "ARMA REFORGER SERVER ONLINE" "Arma Reforger server is running." green


:SERVERWAIT

for /L %%s in (60,-1,1) do (
    cls
    echo ==========================================
    echo       ARMA REFORGER SERVER WATCHDOG
    echo ==========================================
    echo.
    echo SERVER STATUS: ONLINE
    echo.
    echo Next server check in %%s seconds...
    timeout /t 1 /nobreak >nul
)

goto CHECKSERVER


:: ==================================================
:: SERVER STOPPED
:: ==================================================

:SERVERSTOPPED

cls
echo ==========================================
echo       ARMA REFORGER SERVER WATCHDOG
echo ==========================================
echo.
echo SERVER STATUS: OFFLINE
echo.
echo Server process not detected.
echo Preparing update and restart...
echo.

if "%SERVER_ONLINE_NOTIFIED%"=="1" goto SERVERWENTOFFLINE

goto UPDATESERVER


:SERVERWENTOFFLINE

set "SERVER_ONLINE_NOTIFIED=0"

call :LOG Server process stopped.

call :NOTIFY "SERVER OFFLINE" "Arma Reforger server process has stopped. Beginning recovery and update cycle." yellow

goto UPDATESERVER


:: ==================================================
:: STEAMCMD UPDATE
:: ==================================================

:UPDATESERVER

cls
echo ==========================================
echo       ARMA REFORGER SERVER WATCHDOG
echo ==========================================
echo.
echo CHECKING FOR SERVER UPDATES
echo.

call :LOG SteamCMD update started.

cd /d "%STEAMCMD_DIR%"

steamcmd.exe +force_install_dir "%SERVER_DIR%" +login anonymous +app_update 1874900 validate +quit

if errorlevel 1 goto UPDATEFAILED

call :LOG SteamCMD update completed successfully.

if "%UPDATE_ALERT_SENT%"=="1" goto UPDATERECOVERED

call :NOTIFY "ARMA REFORGER SERVER UPDATE COMPLETE" "SteamCMD update completed successfully for Arma Reforger Server, preparing server startup." green

goto STARTSERVER


:: ==================================================
:: UPDATE FAILURE
:: ==================================================

:UPDATEFAILED

cls
echo ==========================================
echo       ARMA REFORGER SERVER WATCHDOG
echo ==========================================
echo.
echo ERROR: STEAMCMD UPDATE FAILED!
echo.
echo Server startup aborted.
echo Retrying in 60 seconds...
echo.

call :LOG SteamCMD update failed.

if "%UPDATE_ALERT_SENT%"=="1" goto UPDATERETRY

set "UPDATE_ALERT_SENT=1"

call :NOTIFY "ARMA REFORGER SERVER UPDATE FAILED" "SteamCMD update failed for Arma Reforger Server, startup aborted. Retrying in 60 seconds." red


:UPDATERETRY

timeout /t 60 /nobreak >nul

goto UPDATESERVER


:: ==================================================
:: UPDATE RECOVERED
:: ==================================================

:UPDATERECOVERED

set "UPDATE_ALERT_SENT=0"

call :LOG SteamCMD update recovered successfully.

call :NOTIFY "UPDATE RECOVERED" "SteamCMD update succeeded after a previous failure. Arma Reforger Server startup proceeding." green

goto STARTSERVER


:: ==================================================
:: START SERVER
:: ==================================================

:STARTSERVER

cls
echo ==========================================
echo       ARMA REFORGER SERVER WATCHDOG
echo ==========================================
echo.
echo STARTING ARMA REFORGER SERVER
echo.

:: Final duplicate process check

tasklist /fi "imagename eq %SERVER_EXE%" /nh 2>nul | find /i "%SERVER_EXE%" >nul

if not errorlevel 1 goto CHECKSERVER

call :LOG Launching Arma Reforger server.

cd /d "%SERVER_DIR%"

start "%SERVER_TITLE%" "%SERVER_DIR%\%SERVER_EXE%" ^
-autoreload 10 ^
-enableNightGain ^
-listscenarios ^
-keepSessionSave ^
-loadSessionSave ^
-maxFPS 60 ^
-profile "%PROFILE%" ^
-config "%CONFIG%" ^
-addonDownloadDir "%ADDON_DIR%"

echo.
echo Server launch command issued.
echo Waiting for initialization...

timeout /t 15 /nobreak >nul

tasklist /fi "imagename eq %SERVER_EXE%" /nh 2>nul | find /i "%SERVER_EXE%" >nul

if errorlevel 1 goto STARTFAILED

call :LOG Server process detected after launch.

goto CHECKSERVER


:: ==================================================
:: SERVER START FAILURE
:: ==================================================

:STARTFAILED

call :LOG Server launch failed.

call :NOTIFY "ARMA REFORGER STARTUP FAILED" "Arma Reforger server failed to appear after launch. Retrying in 60 seconds." red

echo.
echo Server failed to start.
echo Retrying in 60 seconds...

timeout /t 60 /nobreak >nul

goto STARTSERVER


:: ==================================================
:: DISCORD NOTIFICATION FUNCTION
:: ==================================================

:NOTIFY

if not exist "%~dp0SendDiscord.ps1" goto DISCORDMISSING

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0SendDiscord.ps1" -Title "%~1" -Message "%~2" -Color "%~3"

if errorlevel 1 call :LOG Discord notification failed.

exit /b


:DISCORDMISSING

echo WARNING: SendDiscord.ps1 not found.
call :LOG Discord helper script missing.

exit /b


:: ==================================================
:: LOGGING FUNCTION
:: ==================================================

:LOG

echo [%date% %time%] %*>>"%LOGFILE%"

exit /b

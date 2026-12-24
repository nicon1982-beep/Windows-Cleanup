@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Windows Cleanup v1.1
color 0A

:: Alle Aktionen sind einzeln waehlbar. Keine automatische Bereinigung.
:: Downloads, Dokumente, Bilder, Videos und Desktop werden nicht gezielt bearbeitet.

:menu
cls
echo ==============================================
echo       Windows Cleanup v1.1
echo ==============================================
echo Computer: %COMPUTERNAME%
echo Benutzer : %USERNAME%
echo Datum    : %DATE% %TIME%
echo.
echo  1 - Benutzer-Temp bereinigen
echo  2 - Windows-Temp bereinigen [Admin]
echo  3 - Papierkorb leeren [unwiderruflich]
echo  4 - DNS-Cache leeren
echo  5 - Windows-Update-Downloadcache [Admin, erweitert]
echo  6 - NVIDIA-Shader-Caches bereinigen
echo  7 - Windows-Komponenten bereinigen [Admin, DISM]
echo  8 - Netzwerktest (8.8.8.8)
echo  0 - Beenden
echo.
choice /c 123456780 /n /m "Aktion waehlen: "
if errorlevel 9 goto ende
if errorlevel 8 goto netz
if errorlevel 7 goto komponenten
if errorlevel 6 goto shader
if errorlevel 5 goto update
if errorlevel 4 goto dns
if errorlevel 3 goto papierkorb
if errorlevel 2 goto wintemp
if errorlevel 1 goto usertemp

:admin
net session >nul 2>&1
if errorlevel 1 (
 echo [FEHLER] Fuer diese Aktion als Administrator starten.
 exit /b 1
)
exit /b 0

:usertemp
call :ordner "%TEMP%" "Benutzer-Temp"
goto weiter

:wintemp
call :admin
if errorlevel 1 goto weiter
call :ordner "%SystemRoot%\Temp" "Windows-Temp"
goto weiter

:ordner
set "ziel=%~1"
echo.
echo Bereinige %~2: "%ziel%"
if not defined ziel (echo [FEHLER] Pfad leer.& exit /b 1)
if not exist "%ziel%\" (echo [INFO] Ordner nicht vorhanden.& exit /b 0)
:: Nur Inhalte entfernen, niemals den Zielordner selbst.
:: Gesperrte Dateien koennen uebrig bleiben.
del /f /s /q "%ziel%\*" >nul 2>&1
for /d %%D in ("%ziel%\*") do rd /s /q "%%~fD" >nul 2>&1
echo [INFO] Bereinigung versucht. Gesperrte Dateien koennen verbleiben.
exit /b 0

:papierkorb
echo.
echo ACHTUNG: Dateien im Papierkorb werden dauerhaft entfernt.
choice /c JN /n /m "Wirklich leeren? (J/N): "
if errorlevel 2 goto weiter
powershell.exe -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction Stop" 
if errorlevel 1 (echo [FEHLER] Papierkorb konnte nicht vollstaendig geleert werden.) else (echo [OK] Papierkorb geleert.)
goto weiter

:dns
ipconfig /flushdns
if errorlevel 1 (echo [FEHLER] DNS-Cache nicht geleert.) else (echo [OK] DNS-Cache geleert.)
goto weiter

:update
call :admin
if errorlevel 1 goto weiter
echo.
echo ACHTUNG: Nur ausfuehren, wenn Windows Update gerade NICHT arbeitet.
echo Der Downloadcache wird geloescht; Updates muessen ggf. neu geladen werden.
choice /c JN /n /m "Fortfahren? (J/N): "
if errorlevel 2 goto weiter
sc query wuauserv | find /i "RUNNING" >nul
if not errorlevel 1 (net stop wuauserv & if errorlevel 1 (echo [FEHLER] Windows Update konnte nicht gestoppt werden.& goto weiter))
sc query bits | find /i "RUNNING" >nul
if not errorlevel 1 (net stop bits & if errorlevel 1 (echo [FEHLER] BITS konnte nicht gestoppt werden. Starte Windows Update ggf. neu.& net start wuauserv >nul 2>&1 & goto weiter))
set "cache=%SystemRoot%\SoftwareDistribution\Download"
if exist "%cache%\" (
  rd /s /q "%cache%" >nul 2>&1
  if exist "%cache%\" (echo [WARNUNG] Cache nicht vollstaendig geloescht.) else (echo [OK] Downloadcache entfernt.)
) else (echo [INFO] Kein Downloadcache vorhanden.)
:: Dienste auch nach unvollstaendiger Loeschung wieder starten.
net start wuauserv >nul 2>&1
if errorlevel 1 echo [WARNUNG] Windows Update Dienst bitte kontrollieren.
net start bits >nul 2>&1
if errorlevel 1 echo [INFO] BITS konnte nicht gestartet werden oder wird bedarfsweise gestartet.
goto weiter

:shader
echo.
echo NVIDIA Shader-Caches: Anwendungen/Spiele vorher schliessen.
choice /c JN /n /m "Caches bereinigen? (J/N): "
if errorlevel 2 goto weiter
if exist "%LocalAppData%\NVIDIA\DXCache\" rd /s /q "%LocalAppData%\NVIDIA\DXCache" >nul 2>&1
if exist "%LocalAppData%\NVIDIA\GLCache\" rd /s /q "%LocalAppData%\NVIDIA\GLCache" >nul 2>&1
echo [INFO] Bereinigung versucht; gesperrte Dateien koennen verbleiben.
goto weiter

:komponenten
call :admin
if errorlevel 1 goto weiter
echo.
echo DISM-Komponentenbereinigung kann mehrere Minuten dauern.
choice /c JN /n /m "Starten? (J/N): "
if errorlevel 2 goto weiter
dism /online /cleanup-image /startcomponentcleanup
if errorlevel 1 (echo [FEHLER] DISM meldet einen Fehler.) else (echo [OK] DISM abgeschlossen.)
goto weiter

:netz
ping 8.8.8.8 -n 1
if errorlevel 1 (echo [INFO] Ping fehlgeschlagen. Das beweist nicht zwingend fehlendes Internet.) else (echo [OK] Ping erfolgreich.)
goto weiter

:weiter
echo.
pause
goto menu

:ende
echo Auf Wiedersehen.
endlocal
exit /b 0

@echo off
rem Adapted from Captain Gecko's Start.bat (with permission).
setlocal DisableDelayedExpansion
cd /d "C:\serverfiles\PathOfTitans\Binaries\Win64"
if errorlevel 1 exit /b 1

rem GSA manages ServerMap in Game.ini. Retain optional legacy MAP_NAME input.
set "MAP_ARG="
if defined MAP_NAME set "MAP_ARG=%MAP_NAME%?pswd="
echo [BATCH] Starting Server Engine...

rem The game reads AG_AUTH_TOKEN from the inherited process environment.
PathOfTitansServer-Win64-Shipping.exe %MAP_ARG% ^
 -Port=%GAME_PORT% ^
 -BranchKey=%BRANCH% ^
 -log ^
 -stdout ^
 -NOSOUND ^
 -nullrhi ^
 -NoSteamClient ^
 -NoServiceCheckout ^
 -NoVerifyGC ^
 -ServerGUID=%GUID% ^
 -Database=%DATABASE% ^
 %EXTRA_ARGS%

set "SERVER_EXIT=%errorlevel%"
echo [BATCH] Execution finished. Exit Code: %SERVER_EXIT%
exit /b %SERVER_EXIT%

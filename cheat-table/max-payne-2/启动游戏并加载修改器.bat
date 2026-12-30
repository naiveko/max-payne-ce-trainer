@echo off
setlocal
set "GAME_DIR=G:\SteamLibrary\steamapps\common\Max Payne 2 The Fall of Max Payne"
set "GAME_EXE=%GAME_DIR%\maxpayne2.exe"
set "STEAM_APPID=12150"
set "STEAM=C:\Program Files (x86)\Steam\steam.exe"
set "CE=C:\Program Files (x86)\PORTABLE\Cheat Engine\cheatengine-x86_64.exe"
set "TABLE="
for %%F in ("%~dp0*.CT") do set "TABLE=%%~fF"
if not defined TABLE (
  echo [ERROR] No .CT table found next to this script.
  pause
  exit /b 1
)
if not exist "%CE%" (
  echo [ERROR] Cheat Engine not found: "%CE%"
  pause
  exit /b 1
)
if not exist "%GAME_EXE%" (
  echo [ERROR] Game not found: "%GAME_EXE%"
  pause
  exit /b 1
)
if not exist "%STEAM%" (
  echo [ERROR] Steam not found: "%STEAM%"
  pause
  exit /b 1
)
tasklist /FI "IMAGENAME eq maxpayne2.exe" 2>nul | find /I "maxpayne2.exe" >nul
if errorlevel 1 (
  echo Starting Max Payne 2 via Steam ...
  start "" "%STEAM%" -applaunch %STEAM_APPID% -developer
  timeout /t 20 /nobreak >nul
)
echo Load a save and wait until you are in a level; the trainer needs an active level.
echo Then in Cheat Engine pick the process maxpayne2.exe if it asks, and tick the entries you need.
echo The game is started with -developer, so the ingame console is available with the ~ key.
echo Loading Cheat Engine table: "%TABLE%"
start "" "%CE%" "%TABLE%"
endlocal

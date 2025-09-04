@echo off
setlocal enabledelayedexpansion
title ANNA LAUNCH CONSOLE
color 0a
cd /d %~dp0

:: ===== Пролог (ASCII) =====
cls
echo ===============================================
echo =            ACCESS CONSOLE: ANNA              =
echo =            INITIALIZING SYSTEM...            =
echo ===============================================
for /l %%i in (1,1,10) do (
  set "r=!random!!random!!random!!random!"
  echo !r:~0,64!
  timeout /t 0 >nul
)
echo -----------------------------------------------
echo [OK] CORE ONLINE
echo.
echo Just like in hacker movies, right?
echo.

:: ===== Проверка Node =====
where node >nul 2>&1 || (
  echo [ERROR] Node.js не найден. Установите Node 18 LTS и запустите снова.
  pause
  exit /b 1
)

:: ===== Поиск ближайшего свободного порта 3000..3099 =====
set "PORT=3000"
:find_port
for /f "delims=" %%A in ('netstat -ano ^| findstr /R /C:":%PORT% " ^| findstr LISTENING') do set "BUSY=1"
if defined BUSY (
  set "BUSY="
  set /a PORT+=1
  if %PORT% GTR 3099 (
    echo [ERROR] Не найден свободный порт в диапазоне 3000-3099.
    pause
    exit /b 1
  )
  goto find_port
)
echo [INFO] Using free port: %PORT%

:: ===== Установка зависимостей: ci -> install (fallback) =====
if exist package-lock.json (
  echo [STEP 1/3] npm ci
  call npm ci
  if errorlevel 1 (
    echo [WARN ] npm ci failed -> npm install
    call npm install || (echo [ERROR] deps failed & pause & exit /b 1)
  )
) else (
  echo [STEP 1/3] package-lock.json нет -> npm install
  call npm install || (echo [ERROR] deps failed & pause & exit /b 1)
)

:: ===== Ждём поднятия сервера и открываем браузер только когда готов =====
set "BROWSER=none"
set "PORT=%PORT%"
start "" powershell -NoProfile -WindowStyle Hidden -Command ^
 "$u='http://localhost:'+ $env:PORT; for($i=0;$i -lt 240;$i++){try{$r=Invoke-WebRequest -UseBasicParsing -TimeoutSec 1 $u; if($r.StatusCode -ge 200 -and $r.StatusCode -lt 500){Start-Process $u; break}}catch{}; Start-Sleep -Milliseconds 500}"

:: ===== Старт dev-сервера =====
echo [STEP 2/3] npm start (PORT=%PORT%)
call npm start
endlocal

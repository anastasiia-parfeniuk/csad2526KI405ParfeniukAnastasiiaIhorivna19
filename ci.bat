@echo off
setlocal

where npm >nul 2>nul
if errorlevel 1 (
  echo npm not found
  exit /b 1
)

if exist package-lock.json (
  call npm ci
) else (
  call npm install
)
if errorlevel 1 exit /b %errorlevel%

call npm run build
if errorlevel 1 exit /b %errorlevel%

call npm test
if errorlevel 1 exit /b %errorlevel%

exit /b 0

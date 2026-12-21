@echo off
cd /d "%~dp0"
if not exist package.json (
  echo Once zip dosyasini ayiklayin ^(sag tik - Tumunu ayikla^).
  pause
  exit /b 1
)
where npm >nul 2>nul
if errorlevel 1 (
  echo Node.js kurulu degil. https://nodejs.org adresinden LTS surumunu kurun.
  pause
  exit /b 1
)
if not exist node_modules\.bin\vite.cmd (
  echo Ilk kurulum yapiliyor, internet gerekli...
  call npm install
  if errorlevel 1 (
    echo Kurulum basarisiz oldu.
    pause
    exit /b 1
  )
)
echo Site aciliyor. Bu pencereyi kapatirsaniz site de kapanir.
call npm run dev -- --open
pause

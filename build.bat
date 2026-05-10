@echo off
setlocal

where lazbuild >nul 2>nul
if errorlevel 1 (
  echo lazbuild ne znaydeno u PATH. Vstanovite Lazarus abo dodajte lazbuild u PATH.
  exit /b 1
)

cd /d "%~dp0"
lazbuild "Antiskleroznik.lpi"
if errorlevel 1 exit /b 1

echo.
echo Gotovo. Ne zabudte: assets\content.txt mae buty poruch z programoyu.
endlocal


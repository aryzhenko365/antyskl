@echo off
setlocal

cd /d "%~dp0"

if not exist "Antiskleroznik.exe" (
  echo Ne nayden Antiskleroznik.exe ryadom s proektom.
  echo Snachala soberite proekt v Lazarus ili cherez lazbuild.
  exit /b 1
)

if not exist "dist\\Windows" mkdir "dist\\Windows"

copy /Y "Antiskleroznik.exe" "dist\\Windows\\Antiskleroznik.exe" >nul
echo OK: dist\Windows\Antiskleroznik.exe

endlocal


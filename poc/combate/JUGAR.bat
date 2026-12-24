@echo off
rem Abre la prueba de combate. Busca Godot en los dos sitios donde lo tenemos
cd /d "%~dp0"
set "GODOT=C:\Program Files\Godot\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" set "GODOT=C:\Godot\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" (
  echo No encuentro Godot. Abre esta carpeta desde el editor de Godot.
  pause
  exit /b 1
)
if not exist ".godot\imported" (
  echo Preparando los dibujos, solo la primera vez...
  "%GODOT%" --headless --path . --import
)
start "" "%GODOT%" --path .

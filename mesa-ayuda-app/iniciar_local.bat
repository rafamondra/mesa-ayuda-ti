@echo off
cd /d "%~dp0"
if exist "venv\Scripts\activate.bat" call "venv\Scripts\activate.bat"
echo Iniciando Mesa de Ayuda TI en http://127.0.0.1:5000 ...
python run.py
pause

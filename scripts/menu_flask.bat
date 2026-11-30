@echo off
chcp 65001 >nul
setlocal EnableExtensions

:menu
cls
echo ==================================================
echo      FLASK MVC - MENU DE DESENVOLVIMENTO LOCAL
echo ==================================================
echo.
echo  [1] Iniciar sistema (prepara ambiente e abre no navegador)
echo  [2] Preparar/reinstalar ambiente (venv, dependencias e .env)
echo  [3] Abrir sistema no navegador (http://127.0.0.1:5000)
echo  [4] Status do servidor e do banco de dados
echo  [5] Parar servidor Flask (mantem os dados do banco)
echo  [6] Resetar banco SQLite local (recria tabelas e seeds)
echo  [7] Sair
echo.
choice /c 1234567 /n /m "Escolha uma opcao [1-7]: "

if errorlevel 7 exit /b 0
if errorlevel 6 goto resetar_banco
if errorlevel 5 goto parar
if errorlevel 4 goto status
if errorlevel 3 goto abrir_navegador
if errorlevel 2 goto preparar
goto iniciar

:iniciar
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0iniciar-servidor.ps1"
if errorlevel 1 (
    echo.
    pause
    goto menu
)
start "" "http://127.0.0.1:5000/"
echo.
echo Sistema aberto no navegador padrao: http://127.0.0.1:5000/
echo.
pause
goto menu

:preparar
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0preparar-ambiente.ps1" -ForceInstall
echo.
pause
goto menu

:abrir_navegador
start "" "http://127.0.0.1:5000/"
echo Navegador aberto em http://127.0.0.1:5000/
pause
goto menu

:status
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0controle-servidor.ps1" -Action Status
echo.
pause
goto menu

:parar
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0controle-servidor.ps1" -Action Stop
echo.
pause
goto menu

:resetar_banco
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0controle-servidor.ps1" -Action ResetDb
echo.
pause
goto menu
